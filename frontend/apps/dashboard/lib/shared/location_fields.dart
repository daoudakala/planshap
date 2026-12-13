import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_ui/planshap_ui.dart';

import 'form_layout.dart';

// ---------------------------------------------------------------------------
// Coordonnées GPS saisies à la main ou collées depuis Google Maps (fonctions pures, testées)
// ---------------------------------------------------------------------------

final _patterns = [
  // Lieu précis d'une fiche Google Maps : …!3d5.3364!4d-4.0267
  RegExp(r'!3d(-?\d+(?:\.\d+)?)!4d(-?\d+(?:\.\d+)?)'),
  // Centre de la carte : …/@5.3364,-4.0267,17z
  RegExp(r'@(-?\d+(?:\.\d+)?),\s*(-?\d+(?:\.\d+)?)'),
  // Paramètres : ?q=5.3364,-4.0267 · ?query= · ?ll= · ?destination=
  RegExp(r'[?&](?:q|query|ll|destination)=(-?\d+(?:\.\d+)?),\s*(-?\d+(?:\.\d+)?)'),
  // Texte seul : « 5.3364, -4.0267 »
  RegExp(r'^\s*(-?\d+(?:\.\d+)?)\s*[,;\s]\s*(-?\d+(?:\.\d+)?)\s*$'),
];

/// Coordonnées depuis un lien Google Maps ou « latitude, longitude » ; null si introuvables
/// ou hors limites. Les liens courts (maps.app.goo.gl) ne contiennent pas les coordonnées.
Coordinates? parseCoordinates(String input) {
  final text = Uri.decodeFull(input.trim());
  if (text.isEmpty) return null;
  for (final pattern in _patterns) {
    final match = pattern.firstMatch(text);
    if (match == null) continue;
    final latitude = double.tryParse(match.group(1)!);
    final longitude = double.tryParse(match.group(2)!);
    if (latitude == null || longitude == null) continue;
    if (latitude.abs() > 90 || longitude.abs() > 180) return null;
    return Coordinates(latitude: latitude, longitude: longitude);
  }
  return null;
}

/// Coordonnées depuis les deux champs ; null si l'un est vide ou invalide.
Coordinates? coordinatesFromFields(String latitude, String longitude) {
  final lat = double.tryParse(latitude.trim().replaceAll(',', '.'));
  final lng = double.tryParse(longitude.trim().replaceAll(',', '.'));
  if (lat == null || lng == null || lat.abs() > 90 || lng.abs() > 180) return null;
  return Coordinates(latitude: lat, longitude: lng);
}

// ---------------------------------------------------------------------------
// Ville → commune → quartier
// ---------------------------------------------------------------------------

/// Localisation choisie dans les listes liées.
typedef PlaceIds = ({String? cityId, String? communeId, String? neighborhoodId});

/// Ville, commune et quartier en listes liées : changer la ville vide la commune et le quartier,
/// changer la commune vide le quartier.
class PlaceDropdowns extends ConsumerWidget {
  const PlaceDropdowns({
    super.key,
    required this.value,
    required this.onChanged,
    this.errorFor,
    this.enabled = true,
  });

  final PlaceIds value;
  final ValueChanged<PlaceIds> onChanged;

  /// Erreur du backend pour un champ (city_id, commune_id, neighborhood_id).
  final String? Function(String field)? errorFor;
  final bool enabled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cityId = value.cityId;
    final communeId = value.communeId;
    return FieldRow(
      children: [
        AsyncDropdown<City>(
          label: 'Ville',
          value: cityId,
          items: ref.watch(citiesProvider),
          id: (c) => c.id,
          text: (c) => c.name,
          enabled: enabled,
          errorText: errorFor?.call('city_id'),
          validator: (selected) => selected == null ? 'Choisissez une ville' : null,
          onChanged: (selected) => onChanged((cityId: selected, communeId: null, neighborhoodId: null)),
        ),
        if (cityId != null)
          AsyncDropdown<Commune>(
            label: 'Commune',
            value: communeId,
            items: ref.watch(communesProvider(cityId)),
            id: (c) => c.id,
            text: (c) => c.name,
            noneLabel: 'Non précisée',
            enabled: enabled,
            errorText: errorFor?.call('commune_id'),
            onChanged: (selected) => onChanged((cityId: cityId, communeId: selected, neighborhoodId: null)),
          )
        else
          const SizedBox.shrink(),
        if (communeId != null)
          AsyncDropdown<Neighborhood>(
            label: 'Quartier',
            value: value.neighborhoodId,
            items: ref.watch(neighborhoodsProvider(communeId)),
            id: (n) => n.id,
            text: (n) => n.name,
            noneLabel: 'Non précisé',
            enabled: enabled,
            errorText: errorFor?.call('neighborhood_id'),
            onChanged: (selected) => onChanged((cityId: cityId, communeId: communeId, neighborhoodId: selected)),
          )
        else
          const SizedBox.shrink(),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Latitude / longitude + lien Google Maps
// ---------------------------------------------------------------------------

/// Champs GPS : latitude, longitude (les deux ou aucun), et « Ou collez un lien Google Maps ».
class GpsFields extends StatefulWidget {
  const GpsFields({
    super.key,
    required this.latitude,
    required this.longitude,
    this.title = 'Coordonnées GPS',
    this.errorFor,
    this.onEdited,
    this.enabled = true,
  });

  final TextEditingController latitude;
  final TextEditingController longitude;
  final String title;

  /// Erreur du backend pour un champ (latitude, longitude).
  final String? Function(String field)? errorFor;

  /// Saisie ou lien appliqué (pour effacer les erreurs du backend).
  final VoidCallback? onEdited;
  final bool enabled;

  @override
  State<GpsFields> createState() => _GpsFieldsState();
}

class _GpsFieldsState extends State<GpsFields> {
  final _mapsLink = TextEditingController();
  String? _mapsLinkError;

  @override
  void dispose() {
    _mapsLink.dispose();
    super.dispose();
  }

  void _applyMapsLink() {
    final coordinates = parseCoordinates(_mapsLink.text);
    setState(() {
      if (coordinates == null) {
        _mapsLinkError =
            'Coordonnées introuvables. Ouvrez le lieu dans Google Maps sur ordinateur et copiez '
            'l’adresse de la page (les liens courts « maps.app.goo.gl » ne contiennent pas les coordonnées).';
        return;
      }
      _mapsLinkError = null;
      widget.latitude.text = coordinates.latitude.toString();
      widget.longitude.text = coordinates.longitude.toString();
      _mapsLink.clear();
    });
    if (coordinates != null) widget.onEdited?.call();
  }

  String? _validator(String? _) {
    final lat = widget.latitude.text.trim();
    final lng = widget.longitude.text.trim();
    if (lat.isEmpty && lng.isEmpty) return null;
    return coordinatesFromFields(lat, lng) == null ? 'Latitude (−90 à 90) et longitude (−180 à 180) valides' : null;
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.md,
    children: [
      Text(widget.title, style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
      FieldRow(
        children: [
          TextFormField(
            controller: widget.latitude,
            enabled: widget.enabled,
            decoration: InputDecoration(
              labelText: 'Latitude',
              hintText: 'ex. 5.3364',
              errorText: widget.errorFor?.call('latitude'),
            ),
            validator: _validator,
            onChanged: (_) => widget.onEdited?.call(),
          ),
          TextFormField(
            controller: widget.longitude,
            enabled: widget.enabled,
            decoration: InputDecoration(
              labelText: 'Longitude',
              hintText: 'ex. -4.0267',
              errorText: widget.errorFor?.call('longitude'),
            ),
            validator: _validator,
            onChanged: (_) => widget.onEdited?.call(),
          ),
        ],
      ),
      if (widget.enabled)
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TextField(
                controller: _mapsLink,
                onSubmitted: (_) => _applyMapsLink(),
                decoration: InputDecoration(
                  labelText: 'Ou collez un lien Google Maps',
                  hintText: 'https://www.google.com/maps/place/…',
                  errorText: _mapsLinkError,
                  errorMaxLines: 3,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.sm),
              child: OutlinedButton(onPressed: _applyMapsLink, child: const Text('Utiliser')),
            ),
          ],
        ),
    ],
  );
}