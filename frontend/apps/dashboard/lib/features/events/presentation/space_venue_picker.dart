import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_ui/planshap_ui.dart';

import '../../../router/access.dart';

/// Lieu PLAN SHAP choisi pour un événement (affichage seulement ; seul l'identifiant est envoyé).
typedef PickedSpace = ({String id, String name, String location});

/// Choix d'un lieu publié : mes lieux d'abord (compte Établissement), puis recherche par nom
/// parmi tous les lieux publiés (une salle louée n'est pas forcément gérée par l'organisateur).
Future<PickedSpace?> pickSpaceVenue(BuildContext context) =>
    showDialog<PickedSpace>(context: context, builder: (_) => const _SpaceVenueDialog());

class _SpaceVenueDialog extends ConsumerStatefulWidget {
  const _SpaceVenueDialog();

  @override
  ConsumerState<_SpaceVenueDialog> createState() => _SpaceVenueDialogState();
}

class _SpaceVenueDialogState extends ConsumerState<_SpaceVenueDialog> {
  final _query = TextEditingController();
  Timer? _debounce;
  String _text = '';
  Future<List<PickedSpace>>? _results;

  @override
  void dispose() {
    _debounce?.cancel();
    _query.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      final text = value.trim();
      if (!mounted || text == _text) return;
      setState(() {
        _text = text;
        _results = text.length < 2 ? null : _search(text);
      });
    });
  }

  Future<List<PickedSpace>> _search(String text) async {
    final page = await ref
        .read(spacesRepositoryProvider)
        .search(SearchFilters(q: text), page: const PageRequest(limit: 10));
    return [
      for (final space in page.items)
        (
          id: space.id,
          name: space.name,
          location: space.communeName == null ? space.cityName : '${space.communeName}, ${space.cityName}',
        ),
    ];
  }

  /// Mes lieux publiés (compte Établissement), proposés avant toute recherche.
  List<PickedSpace> _mine() {
    if (!ref.watch(sessionProvider.select(DashboardAccess.of)).spaces) return const [];
    final spaces = ref.watch(mySpacesProvider).value?.items ?? const <SpaceBusiness>[];
    return [
      for (final space in spaces)
        if (space.status == SpaceStatus.published)
          (
            id: space.id,
            name: space.name,
            location: space.detail.summary.communeName == null
                ? space.detail.summary.cityName
                : '${space.detail.summary.communeName}, ${space.detail.summary.cityName}',
          ),
    ];
  }

  Widget _list(List<PickedSpace> spaces, {required String empty}) {
    if (spaces.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Text(empty, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary)),
      );
    }
    return ListView(
      shrinkWrap: true,
      children: [
        for (final space in spaces)
          ListTile(
            leading: const Icon(Icons.storefront_outlined),
            title: Text(space.name),
            subtitle: Text(space.location),
            onTap: () => Navigator.of(context).pop(space),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final results = _results;
    final mine = _mine();
    final text = Theme.of(context).textTheme;

    return AlertDialog(
      title: const Text('Choisir un lieu PLAN SHAP'),
      content: SizedBox(
        width: 480,
        height: 420,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _query,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: 'Nom du lieu',
                hintText: 'ex. Palais de la Culture',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: _onChanged,
            ),
            const SizedBox(height: AppSpacing.md),
            Expanded(
              child: results == null
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (mine.isNotEmpty) ...[
                          Text('Mes lieux', style: text.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
                          Flexible(child: _list(mine, empty: '')),
                        ] else
                          _list(const [], empty: 'Tapez au moins 2 lettres pour chercher parmi les lieux publiés.'),
                      ],
                    )
                  : FutureBuilder<List<PickedSpace>>(
                      future: results,
                      builder: (context, snapshot) {
                        if (snapshot.hasError) {
                          final error = snapshot.error;
                          return _list(
                            const [],
                            empty: error is ApiException ? error.userMessage : 'Recherche impossible pour le moment.',
                          );
                        }
                        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                        return _list(
                          snapshot.data!,
                          empty: 'Aucun lieu publié ne correspond. Choisissez « Autre lieu » pour le saisir.',
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      actions: [TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Annuler'))],
    );
  }
}