import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_ui/planshap_ui.dart';

import '../../../shared/system_screens.dart';
import '../application/admin_referentials.dart';
import 'admin_referential_widgets.dart';

/// /admin/geo : régions → villes → communes → quartiers en colonnes (sélection dans l'adresse).
class AdminGeoScreen extends ConsumerWidget {
  const AdminGeoScreen({super.key, required this.selection});

  final GeoSelection selection;

  static const _wide = 1000.0;

  void _open(BuildContext context, GeoSelection next) => context.go(adminGeoLocation(next));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final regionId = selection.regionId;
    final cityId = selection.cityId;
    final communeId = selection.communeId;

    final regionsAsync = ref.watch(adminRegionsProvider);
    final citiesAsync = regionId == null ? null : ref.watch(adminCitiesProvider(regionId));
    final communesAsync = cityId == null ? null : ref.watch(adminCommunesProvider(cityId));
    final neighborhoodsAsync = communeId == null ? null : ref.watch(adminNeighborhoodsProvider(communeId));

    String? nameOf<T>(AsyncValue<List<T>>? async, String? id, String Function(T) idOf, String Function(T) name) {
      final item = async?.value?.where((e) => idOf(e) == id).firstOrNull;
      return item == null ? null : name(item);
    }

    final regionName = nameOf(regionsAsync, regionId, (RegionAdmin e) => e.id, (e) => e.name);
    final cityName = nameOf(citiesAsync, cityId, (CityAdmin e) => e.id, (e) => e.name);
    final communeName = nameOf(communesAsync, communeId, (CommuneAdmin e) => e.id, (e) => e.name);

    // --- Dialogues ---

    Future<void> editRegion(RegionAdmin? region) => showReferentialEditor(
      context,
      ref,
      title: region == null ? 'Nouvelle région' : 'Modifier la région',
      initial: ReferentialValues(name: region?.name ?? '', sortOrder: region?.sortOrder ?? 0),
      save: (v) {
        final input = RegionInput(name: v.name, sortOrder: v.sortOrder);
        final repository = ref.read(adminReferentialsRepositoryProvider);
        return region == null ? repository.createRegion(input) : repository.updateRegion(region.id, input);
      },
    );

    Future<void> editCity(CityAdmin? city, String regionId) => showReferentialEditor(
      context,
      ref,
      title: city == null ? 'Nouvelle ville' : 'Modifier la ville',
      note: city == null ? 'Une commune du même nom est créée avec la ville (ville sans découpage).' : null,
      gps: true,
      city: true,
      initial: ReferentialValues(
        name: city?.name ?? '',
        sortOrder: city?.sortOrder ?? 0,
        coordinates: city?.coordinates,
        description: city?.description,
        coverUrl: city?.coverImageUrl,
        isFeatured: city?.isFeatured ?? false,
      ),
      save: (v) {
        final input = CityInput(
          regionId: city?.regionId ?? regionId,
          name: v.name,
          sortOrder: v.sortOrder,
          coordinates: v.coordinates,
          description: v.description,
          coverUrl: v.coverUrl,
          isFeatured: v.isFeatured,
        );
        final repository = ref.read(adminReferentialsRepositoryProvider);
        return city == null ? repository.createCity(input) : repository.updateCity(city.id, input);
      },
    );

    Future<void> editCommune(CommuneAdmin? commune, String cityId) => showReferentialEditor(
      context,
      ref,
      title: commune == null ? 'Nouvelle commune' : 'Modifier la commune',
      gps: true,
      initial: ReferentialValues(
        name: commune?.name ?? '',
        sortOrder: commune?.sortOrder ?? 0,
        coordinates: commune?.coordinates,
      ),
      save: (v) {
        final input = PlaceInput(name: v.name, sortOrder: v.sortOrder, coordinates: v.coordinates);
        final repository = ref.read(adminReferentialsRepositoryProvider);
        return commune == null ? repository.createCommune(cityId, input) : repository.updateCommune(commune.id, input);
      },
    );

    Future<void> editNeighborhood(NeighborhoodAdmin? neighborhood, String communeId) => showReferentialEditor(
      context,
      ref,
      title: neighborhood == null ? 'Nouveau quartier' : 'Modifier le quartier',
      gps: true,
      initial: ReferentialValues(
        name: neighborhood?.name ?? '',
        sortOrder: neighborhood?.sortOrder ?? 0,
        coordinates: neighborhood?.coordinates,
      ),
      save: (v) {
        final input = PlaceInput(name: v.name, sortOrder: v.sortOrder, coordinates: v.coordinates);
        final repository = ref.read(adminReferentialsRepositoryProvider);
        return neighborhood == null
            ? repository.createNeighborhood(communeId, input)
            : repository.updateNeighborhood(neighborhood.id, input);
      },
    );

    Future<void> toggle(ReferentialKind kind, String id, String name, bool active) =>
        toggleReferentialActive(context, ref, kind: kind, id: id, name: name, active: active);

    // --- Colonnes ---

    final regions = ReferentialColumn<RegionAdmin>(
      title: 'Régions',
      async: regionsAsync,
      onAdd: () => editRegion(null),
      onRetry: () => ref.invalidate(adminRegionsProvider),
      emptyMessage: 'Aucune région. Commencez par en ajouter une.',
      tileBuilder: (region) => ReferentialTile(
        name: region.name,
        active: region.isActive,
        selected: region.id == regionId,
        onTap: () => _open(context, (regionId: region.id, cityId: null, communeId: null)),
        onEdit: () => editRegion(region),
        onToggleActive: () => toggle(ReferentialKind.region, region.id, region.name, region.isActive),
      ),
    );

    final cities = ReferentialColumn<CityAdmin>(
      title: 'Villes',
      async: citiesAsync,
      placeholder: 'Choisissez une région.',
      onAdd: regionId == null ? null : () => editCity(null, regionId),
      onRetry: () => ref.invalidate(adminCitiesProvider),
      emptyMessage: 'Aucune ville dans cette région.',
      tileBuilder: (city) => ReferentialTile(
        name: city.name,
        subtitle: city.coordinates == null ? 'Sans position GPS' : null,
        leading: _Cover(url: city.coverImageUrl),
        badges: [if (city.isFeatured) const StatusBadge(label: 'À la une', tone: BadgeTone.brand, dense: true)],
        active: city.isActive,
        selected: city.id == cityId,
        onTap: () => _open(context, (regionId: regionId, cityId: city.id, communeId: null)),
        onEdit: () => editCity(city, city.regionId),
        onToggleActive: () => toggle(ReferentialKind.city, city.id, city.name, city.isActive),
      ),
    );

    final communes = ReferentialColumn<CommuneAdmin>(
      title: 'Communes',
      async: communesAsync,
      placeholder: 'Choisissez une ville.',
      onAdd: cityId == null ? null : () => editCommune(null, cityId),
      onRetry: () => ref.invalidate(adminCommunesProvider),
      emptyMessage: 'Aucune commune dans cette ville.',
      tileBuilder: (commune) => ReferentialTile(
        name: commune.name,
        subtitle: commune.coordinates == null ? 'Sans position GPS' : null,
        active: commune.isActive,
        selected: commune.id == communeId,
        onTap: () => _open(context, (regionId: regionId, cityId: cityId, communeId: commune.id)),
        onEdit: () => editCommune(commune, commune.cityId),
        onToggleActive: () => toggle(ReferentialKind.commune, commune.id, commune.name, commune.isActive),
      ),
    );

    final neighborhoods = ReferentialColumn<NeighborhoodAdmin>(
      title: 'Quartiers',
      async: neighborhoodsAsync,
      placeholder: 'Choisissez une commune.',
      onAdd: communeId == null ? null : () => editNeighborhood(null, communeId),
      onRetry: () => ref.invalidate(adminNeighborhoodsProvider),
      emptyMessage: 'Aucun quartier dans cette commune.',
      tileBuilder: (neighborhood) => ReferentialTile(
        name: neighborhood.name,
        subtitle: neighborhood.coordinates == null ? 'Sans position GPS' : null,
        active: neighborhood.isActive,
        onEdit: () => editNeighborhood(neighborhood, neighborhood.communeId),
        onToggleActive: () =>
            toggle(ReferentialKind.neighborhood, neighborhood.id, neighborhood.name, neighborhood.isActive),
      ),
    );

    // Écran étroit : un seul niveau (le plus profond ouvert) et un fil d'Ariane
    final crumbs = <({String label, GeoSelection target})>[
      (label: 'Régions', target: (regionId: null, cityId: null, communeId: null)),
      if (regionId != null) (label: regionName ?? 'Région', target: (regionId: regionId, cityId: null, communeId: null)),
      if (cityId != null) (label: cityName ?? 'Ville', target: (regionId: regionId, cityId: cityId, communeId: null)),
      if (communeId != null) (label: communeName ?? 'Commune', target: selection),
    ];
    final deepest = communeId != null
        ? neighborhoods
        : cityId != null
        ? communes
        : regionId != null
        ? cities
        : regions;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const PageHeader(
          title: 'Géographie',
          subtitle: 'Régions, villes, communes et quartiers proposés dans l’app et les formulaires.',
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth >= _wide) {
                return Padding(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.xl, 0, AppSpacing.xl, AppSpacing.lg),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final (index, column) in [regions, cities, communes, neighborhoods].indexed) ...[
                        if (index > 0) const VerticalDivider(width: AppSpacing.lg, color: AppColors.divider),
                        Expanded(child: column),
                      ],
                    ],
                  ),
                );
              }
              return Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        for (final (index, crumb) in crumbs.indexed) ...[
                          if (index > 0) const Icon(Icons.chevron_right, size: 18, color: AppColors.textSecondary),
                          TextButton(
                            onPressed: index == crumbs.length - 1 ? null : () => _open(context, crumb.target),
                            child: Text(crumb.label),
                          ),
                        ],
                      ],
                    ),
                    Expanded(child: deepest),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

/// Miniature de couverture d'une ville (repli icône).
class _Cover extends StatelessWidget {
  const _Cover({required this.url});

  final String? url;

  @override
  Widget build(BuildContext context) {
    final image = url;
    return ClipRRect(
      borderRadius: AppRadius.mdAll,
      child: SizedBox(
        width: 48,
        height: 36,
        child: image == null
            ? const ColoredBox(
                color: AppColors.primarySoft,
                child: Icon(Icons.location_city_outlined, size: 20, color: AppColors.primary),
              )
            : Image.network(
                image,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const ColoredBox(
                  color: AppColors.primarySoft,
                  child: Icon(Icons.location_city_outlined, size: 20, color: AppColors.primary),
                ),
              ),
      ),
    );
  }
}