import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_ui/planshap_ui.dart';

import '../../../router/router.dart';
import '../../../shared/detail_scaffold.dart';
import '../../../shared/formatting.dart';
import '../application/review_actions.dart';

String _average(double value) => value.toStringAsFixed(1).replaceAll('.', ',');

// ---------------------------------------------------------------------------
// Affichage
// ---------------------------------------------------------------------------

class RatingStars extends StatelessWidget {
  const RatingStars({super.key, required this.value, this.size = AppSizes.iconSm});

  final num value;
  final double size;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (var i = 1; i <= 5; i++)
        Icon(
          value >= i ? Icons.star_rounded : (value >= i - 0.5 ? Icons.star_half_rounded : Icons.star_outline_rounded),
          size: size,
          color: AppColors.warning,
        ),
    ],
  );
}

/// Moyenne + barres 5 → 1.
class RatingSummaryView extends StatelessWidget {
  const RatingSummaryView({super.key, required this.summary});

  final RatingSummary summary;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Column(
          children: [
            Text(_average(summary.average), style: text.displaySmall?.copyWith(fontWeight: FontWeight.w700)),
            RatingStars(value: summary.average),
            const SizedBox(height: AppSpacing.xs),
            Text('${summary.count} avis', style: text.bodySmall?.copyWith(color: AppColors.textSecondary)),
          ],
        ),
        const SizedBox(width: AppSpacing.xl),
        Expanded(
          child: Column(
            children: [
              for (final bar in summary.bars)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
                  child: Row(
                    children: [
                      SizedBox(
                        width: AppSpacing.md,
                        child: Text('${bar.stars}', style: text.labelSmall),
                      ),
                      const Icon(Icons.star_rounded, size: AppSizes.iconSm, color: AppColors.warning),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: ClipRRect(
                          borderRadius: AppRadius.pillAll,
                          child: LinearProgressIndicator(
                            value: summary.shareOf(bar),
                            minHeight: AppSpacing.sm,
                            color: AppColors.primary,
                            backgroundColor: AppColors.surfaceMuted,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Un avis. Mon avis : Modifier / Supprimer. Avis d'un autre : Signaler.
class ReviewTile extends ConsumerWidget {
  const ReviewTile({
    super.key,
    required this.review,
    required this.spaceId,
    required this.slug,
    required this.spaceName,
  });

  final Review review;
  final String spaceId;
  final String slug;
  final String spaceName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final author = review.author;
    final avatarUrl = author.avatarUrl;

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: review.isMine ? AppColors.primarySoft : AppColors.surface,
        borderRadius: AppRadius.mdAll,
        border: Border.all(color: review.isMine ? AppColors.primarySoft : AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ClipOval(
                child: SizedBox.square(
                  dimension: AppSizes.avatarSm,
                  child: avatarUrl != null
                      ? AppNetworkImage(url: avatarUrl, fallbackIcon: Icons.person_outline)
                      : ColoredBox(
                          color: AppColors.surfaceMuted,
                          child: Center(child: Text(author.initials, style: text.labelSmall)),
                        ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      review.isMine ? 'Mon avis' : author.displayName,
                      style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    Row(
                      children: [
                        RatingStars(value: review.rating),
                        const SizedBox(width: AppSpacing.sm),
                        Text(
                          '${formatDayMonth(review.updatedAt)}${review.wasEdited ? ' · modifié' : ''}',
                          style: text.labelSmall?.copyWith(color: AppColors.textTertiary),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                tooltip: 'Options',
                icon: const Icon(Icons.more_vert, size: AppSizes.iconMd, color: AppColors.textSecondary),
                onSelected: (action) => switch (action) {
                  'edit' => openReviewEditor(
                    context,
                    ref,
                    spaceId: spaceId,
                    slug: slug,
                    spaceName: spaceName,
                    existing: review,
                  ),
                  'delete' => _confirmDelete(context, ref),
                  _ => openReportSheet(context, ref, review: review),
                },
                itemBuilder: (_) => review.isMine
                    ? const [
                        PopupMenuItem(value: 'edit', child: Text('Modifier')),
                        PopupMenuItem(value: 'delete', child: Text('Supprimer')),
                      ]
                    : const [PopupMenuItem(value: 'report', child: Text('Signaler'))],
              ),
            ],
          ),
          if (review.comment case final comment? when comment.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(comment, style: text.bodyMedium),
          ],
        ],
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Supprimer mon avis ?'),
        content: const Text('Votre note et votre commentaire seront retirés de ce lieu.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(false), child: const Text('Annuler')),
          FilledButton(onPressed: () => Navigator.of(dialogContext).pop(true), child: const Text('Supprimer')),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    try {
      await ref.read(reviewActionsProvider).delete(spaceId: spaceId, slug: slug);
      if (context.mounted) _snack(context, 'Votre avis a été supprimé.');
    } on ApiException catch (error) {
      if (context.mounted) _snack(context, error.userMessage);
    }
  }
}

void _snack(BuildContext context, String message) =>
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));

/// Section « Avis des visiteurs » de la fiche lieu. Discrète si le chargement échoue.
class SpaceReviewsSection extends ConsumerWidget {
  const SpaceReviewsSection({super.key, required this.spaceId, required this.slug, required this.spaceName});

  final String spaceId;
  final String slug;
  final String spaceName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(spaceReviewsProvider(spaceId)).value;
    if (data == null) return const SizedBox.shrink();

    final mine = data.myReview;
    final others = data.reviews;
    final text = Theme.of(context).textTheme;

    return DetailSection(
      title: 'Avis des visiteurs',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (data.summary.count > 0)
            RatingSummaryView(summary: data.summary)
          else
            Text(
              'Aucun avis pour le moment. Soyez le premier à partager votre expérience !',
              style: text.bodyMedium?.copyWith(color: AppColors.textSecondary),
            ),
          const SizedBox(height: AppSpacing.lg),
          if (mine != null) ReviewTile(review: mine, spaceId: spaceId, slug: slug, spaceName: spaceName),
          for (final review in others.items)
            ReviewTile(review: review, spaceId: spaceId, slug: slug, spaceName: spaceName),
          if (others.hasMore)
            TextButton(
              onPressed: () => context.push(Routes.spaceReviews(slug)),
              child: Text('Voir tous les avis (${others.total})'),
            ),
          const SizedBox(height: AppSpacing.sm),
          OutlinedButton.icon(
            onPressed: () =>
                openReviewEditor(context, ref, spaceId: spaceId, slug: slug, spaceName: spaceName, existing: mine),
            icon: Icon(mine == null ? Icons.rate_review_outlined : Icons.edit_outlined),
            label: Text(mine == null ? 'Donner mon avis' : 'Modifier mon avis'),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Compte requis
// ---------------------------------------------------------------------------

Future<bool> _requireAccount(BuildContext context, WidgetRef ref, String message) async {
  if (ref.read(sessionProvider) is SessionSignedIn) return true;
  final from = GoRouterState.of(context).uri.toString();
  await showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (sheetContext) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.screen, 0, AppSpacing.screen, AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Connexion requise',
              textAlign: TextAlign.center,
              style: Theme.of(sheetContext).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: AppSpacing.xl),
            FilledButton(
              onPressed: () {
                Navigator.of(sheetContext).pop();
                context.push(Uri(path: Routes.auth, queryParameters: {'from': from}).toString());
              },
              child: const Text('Se connecter'),
            ),
            TextButton(onPressed: () => Navigator.of(sheetContext).pop(), child: const Text('Plus tard')),
          ],
        ),
      ),
    ),
  );
  return false;
}

// ---------------------------------------------------------------------------
// Feuille « Mon avis »
// ---------------------------------------------------------------------------

Future<void> openReviewEditor(
  BuildContext context,
  WidgetRef ref, {
  required String spaceId,
  required String slug,
  required String spaceName,
  Review? existing,
}) async {
  if (!await _requireAccount(context, ref, 'Connectez-vous pour donner votre avis sur ce lieu.')) return;
  if (!context.mounted) return;
  final saved = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _ReviewEditorSheet(spaceId: spaceId, slug: slug, spaceName: spaceName, existing: existing),
  );
  if (saved == true && context.mounted) _snack(context, 'Merci pour votre avis !');
}

class _ReviewEditorSheet extends ConsumerStatefulWidget {
  const _ReviewEditorSheet({required this.spaceId, required this.slug, required this.spaceName, this.existing});

  final String spaceId;
  final String slug;
  final String spaceName;
  final Review? existing;

  @override
  ConsumerState<_ReviewEditorSheet> createState() => _ReviewEditorSheetState();
}

class _ReviewEditorSheetState extends ConsumerState<_ReviewEditorSheet> {
  late int _rating = widget.existing?.rating ?? 0;
  late final _comment = TextEditingController(text: widget.existing?.comment ?? '');
  bool _submitting = false;
  String? _error;

  static const _hints = ['', 'Décevant', 'Moyen', 'Bien', 'Très bien', 'Excellent'];

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      await ref
          .read(reviewActionsProvider)
          .save(spaceId: widget.spaceId, slug: widget.slug, rating: _rating, comment: _comment.text);
      if (mounted) Navigator.of(context).pop(true);
    } on ApiException catch (error) {
      if (mounted) {
        setState(() {
          _submitting = false;
          _error = error.userMessage;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.screen,
        0,
        AppSpacing.screen,
        AppSpacing.lg + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.existing == null ? 'Donner mon avis' : 'Modifier mon avis',
              style: text.titleLarge?.copyWith(fontWeight: FontWeight.w700),
            ),
            Text(widget.spaceName, style: text.bodyMedium?.copyWith(color: AppColors.textSecondary)),
            const SizedBox(height: AppSpacing.lg),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var star = 1; star <= 5; star++)
                  IconButton(
                    tooltip: '$star sur 5',
                    onPressed: _submitting ? null : () => setState(() => _rating = star),
                    icon: Icon(
                      star <= _rating ? Icons.star_rounded : Icons.star_outline_rounded,
                      size: AppSizes.avatarSm,
                      color: AppColors.warning,
                    ),
                  ),
              ],
            ),
            Text(
              _rating == 0 ? 'Touchez une étoile pour noter' : _hints[_rating],
              textAlign: TextAlign.center,
              style: text.bodySmall?.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: AppSpacing.lg),
            TextField(
              controller: _comment,
              enabled: !_submitting,
              maxLength: 1000,
              minLines: 3,
              maxLines: 6,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(hintText: 'Racontez votre expérience (facultatif)'),
            ),
            if (_error != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(_error!, style: text.bodySmall?.copyWith(color: AppColors.error)),
            ],
            const SizedBox(height: AppSpacing.md),
            FilledButton(
              onPressed: (_rating == 0 || _submitting) ? null : _submit,
              child: _submitting
                  ? const SizedBox.square(dimension: AppSizes.iconMd, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('Publier'),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Feuille « Signaler un avis »
// ---------------------------------------------------------------------------

Future<void> openReportSheet(BuildContext context, WidgetRef ref, {required Review review}) async {
  if (!await _requireAccount(context, ref, 'Connectez-vous pour signaler un avis.')) return;
  if (!context.mounted) return;
  final sent = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _ReportSheet(review: review),
  );
  if (sent == true && context.mounted) _snack(context, 'Merci, notre équipe va examiner cet avis.');
}

class _ReportSheet extends ConsumerStatefulWidget {
  const _ReportSheet({required this.review});

  final Review review;

  @override
  ConsumerState<_ReportSheet> createState() => _ReportSheetState();
}

class _ReportSheetState extends ConsumerState<_ReportSheet> {
  ReportReason? _reason;
  final _comment = TextEditingController();
  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final reason = _reason;
    if (reason == null) return;
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      await ref.read(reviewActionsProvider).report(reviewId: widget.review.id, reason: reason, comment: _comment.text);
      if (mounted) Navigator.of(context).pop(true);
    } on ApiException catch (error) {
      if (mounted) {
        setState(() {
          _submitting = false;
          _error = error.userMessage;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.screen,
        0,
        AppSpacing.screen,
        AppSpacing.lg + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Signaler cet avis', style: text.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: AppSpacing.sm),
            for (final reason in ReportReason.values)
              ListTile(
                contentPadding: EdgeInsets.zero,
                enabled: !_submitting,
                onTap: () => setState(() => _reason = reason),
                leading: Icon(
                  _reason == reason ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                  color: _reason == reason ? AppColors.primary : AppColors.textTertiary,
                ),
                title: Text(reason.label),
                subtitle: Text(reason.description),
              ),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              controller: _comment,
              enabled: !_submitting,
              maxLength: 500,
              minLines: 2,
              maxLines: 4,
              decoration: const InputDecoration(hintText: 'Précisions (facultatif)'),
            ),
            if (_error != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(_error!, style: text.bodySmall?.copyWith(color: AppColors.error)),
            ],
            const SizedBox(height: AppSpacing.md),
            FilledButton(
              onPressed: (_reason == null || _submitting) ? null : _submit,
              child: _submitting
                  ? const SizedBox.square(dimension: AppSizes.iconMd, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('Envoyer le signalement'),
            ),
          ],
        ),
      ),
    );
  }
}
