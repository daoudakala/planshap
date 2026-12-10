import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_ui/planshap_ui.dart';

import '../../../router/router.dart';
import '../../../shared/text.dart';
import '../application/location_service.dart';
import '../application/zone_controller.dart';

/// Message (et action) après un échec du GPS. Jamais bloquant : on propose une ville.
void showGpsFailure(BuildContext context, WidgetRef ref, GpsFailure failure) {
  final location = ref.read(locationServiceProvider);
  final (message, action) = switch (failure) {
    GpsFailure.serviceDisabled => (
      'La localisation de votre téléphone est désactivée.',
      SnackBarAction(label: 'Activer', onPressed: location.openLocationSettings),
    ),
    GpsFailure.deniedForever => (
      'La localisation est bloquée pour PLAN SHAP. Autorisez-la dans les réglages, ou choisissez une ville.',
      SnackBarAction(label: 'Réglages', onPressed: location.openAppSettings),
    ),
    GpsFailure.denied => ('Autorisation refusée. Choisissez plutôt une ville.', null),
    GpsFailure.unavailable => ('Position introuvable pour le moment. Choisissez une ville.', null),
  };
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message), action: action));
}

/// /zone : « Où êtes-vous ? », affiché une seule fois au premier lancement.
class ZoneOnboardingScreen extends ConsumerStatefulWidget {
  const ZoneOnboardingScreen({super.key});

  @override
  ConsumerState<ZoneOnboardingScreen> createState() => _ZoneOnboardingScreenState();
}

class _ZoneOnboardingScreenState extends ConsumerState<ZoneOnboardingScreen> {
  bool _locating = false;

  Future<void> _useGps() async {
    setState(() => _locating = true);
    final failure = await ref.read(zoneProvider.notifier).useGps();
    if (!mounted) return;
    setState(() => _locating = false);

    if (failure == null) {
      context.go(Routes.home);
      return;
    }
    showGpsFailure(context, ref, failure);
    if (failure == GpsFailure.denied || failure == GpsFailure.unavailable) {
      await context.push(Routes.zonePick);
    }
  }

  Future<void> _later() async {
    await ref.read(zoneProvider.notifier).skip();
    if (mounted) context.go(Routes.home);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Spacer(),
                Center(
                  child: Container(
                    width: 88,
                    height: 88,
                    decoration: const BoxDecoration(color: AppColors.primarySoft, shape: BoxShape.circle),
                    child: const Icon(Icons.near_me_rounded, size: 40, color: AppColors.primary),
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                Text('Où êtes-vous ?', textAlign: TextAlign.center, style: AppTypography.headline),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Nous vous montrons les lieux et événements autour de vous. '
                  'Vous pourrez changer de zone à tout moment.',
                  textAlign: TextAlign.center,
                  style: AppTypography.body.copyWith(color: AppColors.textSecondary),
                ),
                const Spacer(),
                FilledButton.icon(
                  onPressed: _locating ? null : _useGps,
                  icon: _locating
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.textTertiary),
                        )
                      : const Icon(Icons.my_location_rounded),
                  label: const Text('Utiliser ma position'),
                ),
                const SizedBox(height: AppSpacing.sm),
                OutlinedButton.icon(
                  onPressed: _locating ? null : () => context.push(Routes.zonePick),
                  icon: const Icon(Icons.location_city_outlined),
                  label: const Text('Choisir une ville'),
                ),
                const SizedBox(height: AppSpacing.md),
                TextButton(
                  onPressed: _locating ? null : _later,
                  style: TextButton.styleFrom(foregroundColor: AppColors.textSecondary),
                  child: const Text('Plus tard'),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

/// /zone/pick : sélecteur ville / commune (+ « Autour de moi »), recherche sans accents.
class ZonePickerScreen extends ConsumerStatefulWidget {
  const ZonePickerScreen({super.key});

  @override
  ConsumerState<ZonePickerScreen> createState() => _ZonePickerScreenState();
}

class _ZonePickerScreenState extends ConsumerState<ZonePickerScreen> {
  String _query = '';
  bool _locating = false;

  Future<void> _useGps() async {
    setState(() => _locating = true);
    final failure = await ref.read(zoneProvider.notifier).useGps();
    if (!mounted) return;
    setState(() => _locating = false);
    if (failure == null) {
      context.go(Routes.home);
    } else {
      showGpsFailure(context, ref, failure);
    }
  }

  Future<void> _choose(LocationOption option) async {
    await ref.read(zoneProvider.notifier).choosePlace(option);
    if (mounted) context.go(Routes.home);
  }

  @override
  Widget build(BuildContext context) {
    final options = ref.watch(locationOptionsProvider);
    final current = ref.watch(zoneProvider).zone;
    final query = foldAccents(_query);

    return Scaffold(
      appBar: AppBar(title: const Text('Choisir une zone')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.sm),
            child: SearchField(hintText: 'Ville ou commune', onChanged: (value) => setState(() => _query = value)),
          ),
          ListTile(
            leading: _locating
                ? const SizedBox.square(dimension: 24, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.my_location_rounded, color: AppColors.primary),
            title: const Text('Autour de moi'),
            subtitle: const Text('Utiliser la position du téléphone'),
            trailing: current.mode == ZoneMode.gps ? const Icon(Icons.check_rounded, color: AppColors.primary) : null,
            onTap: _locating ? null : _useGps,
          ),
          const Divider(),
          Expanded(
            child: options.when(
              loading: () => const LoadingState(),
              error: (error, _) => ErrorState(
                message: error is ApiException ? error.userMessage : null,
                onRetry: () => ref.invalidate(locationOptionsProvider),
              ),
              data: (items) {
                final filtered = query.isEmpty
                    ? items
                    : items.where((option) => foldAccents(option.label).contains(query)).toList();
                if (filtered.isEmpty) {
                  return const EmptyState(
                    icon: Icons.location_off_outlined,
                    title: 'Aucune zone trouvée',
                    message: 'Essayez une autre orthographe, ou choisissez une ville proche.',
                  );
                }
                return ListView.builder(
                  itemCount: filtered.length,
                  itemBuilder: (_, index) {
                    final option = filtered[index];
                    final selected = current.place?.id == option.id;
                    return ListTile(
                      leading: Icon(option.isCommune ? Icons.location_on_outlined : Icons.location_city_outlined),
                      title: Text(option.name),
                      subtitle: Text(option.isCommune ? option.label : 'Ville'),
                      trailing: selected ? const Icon(Icons.check_rounded, color: AppColors.primary) : null,
                      onTap: () => _choose(option),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
