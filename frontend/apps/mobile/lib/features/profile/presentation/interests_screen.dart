import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_ui/planshap_ui.dart';

/// « Mes centres d'intérêt » : catégories d'événements (PUT /me/interests, 30 au plus).
class InterestsScreen extends ConsumerStatefulWidget {
  const InterestsScreen({super.key});

  @override
  ConsumerState<InterestsScreen> createState() => _InterestsScreenState();
}

class _InterestsScreenState extends ConsumerState<InterestsScreen> {
  static const _max = 30;

  late Set<String> _selected;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    final session = ref.read(sessionProvider);
    _selected = {...?(session is SessionSignedIn ? session.me?.interestIds : null)};
  }

  void _toggle(String id) {
    setState(() {
      if (!_selected.remove(id) && _selected.length < _max) _selected.add(id);
    });
  }

  Future<void> _save() async {
    setState(() => _submitting = true);
    try {
      final me = await ref.read(usersRepositoryProvider).setInterests(_selected.toList());
      ref.read(sessionProvider.notifier).applyMe(me);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Centres d'intérêt enregistrés.")));
      context.pop();
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _submitting = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.userMessage)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(eventCategoriesProvider);
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text("Mes centres d'intérêt")),
      body: switch (categories) {
        AsyncValue(:final value?) => ListView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.screen, AppSpacing.lg, AppSpacing.screen, AppSpacing.xxl),
          children: [
            Text(
              'Choisissez ce qui vous plaît : nous vous suggérerons les événements correspondants '
              'et vous préviendrons des nouveautés près de chez vous.',
              style: text.bodyMedium?.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: AppSpacing.lg),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (final category in value)
                  FilterChip(
                    label: Text(category.name),
                    selected: _selected.contains(category.id),
                    onSelected: _submitting ? null : (_) => _toggle(category.id),
                  ),
              ],
            ),
            if (_selected.length >= _max) ...[
              const SizedBox(height: AppSpacing.md),
              Text('$_max centres d\'intérêt au maximum.', style: text.bodySmall?.copyWith(color: AppColors.warning)),
            ],
          ],
        ),
        AsyncValue(:final error?) => ErrorState(
          message: error is ApiException ? error.userMessage : null,
          onRetry: () => ref.invalidate(eventCategoriesProvider),
        ),
        _ => const LoadingState(),
      },
      bottomNavigationBar: DetailActionBar(
        leading: Text(
          '${_selected.length} sélectionné${_selected.length > 1 ? 's' : ''}',
          style: text.bodyMedium?.copyWith(color: AppColors.textSecondary),
        ),
        actions: [
          FilledButton(
            onPressed: _submitting ? null : _save,
            child: _submitting
                ? const SizedBox.square(dimension: AppSizes.iconMd, child: CircularProgressIndicator(strokeWidth: 2))
                : const Text('Enregistrer'),
          ),
        ],
      ),
    );
  }
}
