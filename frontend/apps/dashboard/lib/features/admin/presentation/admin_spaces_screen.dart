import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_ui/planshap_ui.dart';

import '../../../router/access.dart';
import '../../../shared/form_layout.dart';
import '../../../shared/formatting.dart';
import '../../../shared/image_upload_field.dart';
import '../../../shared/paged_list.dart';
import '../../../shared/system_screens.dart';
import '../../../shared/video_upload_field.dart';
import '../../spaces/presentation/spaces_screen.dart' show SpaceStatusBadge;
import '../application/admin_moderation.dart';
import '../application/admin_supervision.dart';
import 'admin_space_team.dart';
import 'admin_widgets.dart';

// ---------------------------------------------------------------------------
// File des lieux
// ---------------------------------------------------------------------------

/// /admin/spaces : file de validation (par défaut) ou tous les lieux, filtrés dans l'URL.
class AdminSpacesScreen extends ConsumerWidget {
  const AdminSpacesScreen({super.key, required this.query});

  final AdminSpacesQuery query;

  void _go(BuildContext context, AdminSpacesQuery next, {int page = 1}) =>
      context.go(adminSpacesLocation(next, page: page));

  AdminSpacesQuery _with({
    Object? status = _keep,
    Object? q = _keep,
    Object? cityId = _keep,
    Object? categoryId = _keep,
  }) => (
    status: status == _keep ? query.status : status as SpaceStatus?,
    q: q == _keep ? query.q : q as String?,
    cityId: cityId == _keep ? query.cityId : cityId as String?,
    categoryId: categoryId == _keep ? query.categoryId : categoryId as String?,
    offset: 0,
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pending =
        query.status == SpaceStatus.pendingReview && query.q == null && query.cityId == null && query.categoryId == null;
    final body = PagedList<SpaceBusiness>(
      async: ref.watch(adminSpacesProvider(query)),
      offset: query.offset,
      pageSize: adminPageSize,
      rowBuilder: (_, space) => _AdminSpaceRow(space: space),
      empty: EmptyState(
        icon: pending ? Icons.task_alt : Icons.storefront_outlined,
        title: pending ? 'Aucun lieu à valider' : 'Aucun lieu ne correspond',
        message: pending
            ? 'Les fiches soumises par les établissements apparaîtront ici.'
            : 'Changez de statut, de recherche ou de filtre.',
        actionLabel: pending ? 'Voir tous les lieux' : 'Revenir à la file à valider',
        onAction: () => _go(
          context,
          pending
              ? (status: null, q: null, cityId: null, categoryId: null, offset: 0)
              : (status: SpaceStatus.pendingReview, q: null, cityId: null, categoryId: null, offset: 0),
        ),
      ),
      onPage: (number) => _go(context, query, page: number),
      onRetry: () => ref.invalidate(adminSpacesProvider(query)),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const PageHeader(
          title: 'Lieux',
          subtitle: 'Vérifiez chaque fiche avant sa publication ; gérez l’équipe d’un lieu.',
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.xl, 0, AppSpacing.xl, AppSpacing.md),
          child: Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.md,
            children: [
              SizedBox(
                width: 220,
                child: DropdownButtonFormField<SpaceStatus?>(
                  key: ValueKey('status|${query.status}'),
                  initialValue: query.status,
                  decoration: const InputDecoration(labelText: 'Statut'),
                  items: [
                    const DropdownMenuItem(value: SpaceStatus.pendingReview, child: Text('À valider')),
                    const DropdownMenuItem(value: null, child: Text('Tous les statuts')),
                    for (final status in SpaceStatus.values)
                      if (status != SpaceStatus.pendingReview && status != SpaceStatus.unknown)
                        DropdownMenuItem(value: status, child: Text(status.label)),
                  ],
                  onChanged: (value) => _go(context, _with(status: value)),
                ),
              ),
              SizedBox(
                width: 280,
                child: AdminSearchField(
                  initial: query.q,
                  hint: 'Nom du lieu',
                  onSearch: (value) => _go(context, _with(q: value)),
                ),
              ),
              SizedBox(
                width: 220,
                child: AsyncDropdown<City>(
                  label: 'Ville',
                  value: query.cityId,
                  items: ref.watch(citiesProvider),
                  id: (c) => c.id,
                  text: (c) => c.name,
                  noneLabel: 'Toutes les villes',
                  onChanged: (value) => _go(context, _with(cityId: value)),
                ),
              ),
              SizedBox(
                width: 220,
                child: AsyncDropdown<CatalogCategory>(
                  label: 'Catégorie',
                  value: query.categoryId,
                  items: ref.watch(spaceCategoriesProvider),
                  id: (c) => c.id,
                  text: (c) => c.name,
                  noneLabel: 'Toutes les catégories',
                  onChanged: (value) => _go(context, _with(categoryId: value)),
                ),
              ),
            ],
          ),
        ),
        const Divider(height: 1, color: AppColors.divider),
        Expanded(child: body),
      ],
    );
  }
}

/// Marqueur « valeur inchangée » de `_with`.
const _keep = Object();

class _AdminSpaceRow extends StatelessWidget {
  const _AdminSpaceRow({required this.space});

  final SpaceBusiness space;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final summary = space.summary;
    final muted = text.bodySmall?.copyWith(color: AppColors.textSecondary);
    final place = [summary.communeName, summary.cityName].whereType<String>().join(', ');
    final submitted = space.submittedAt;

    return InkWell(
      onTap: () => context.go(Routes.adminSpace(space.id)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Row(
          children: [
            SizedBox(width: 88, child: ImagePreview(url: summary.coverUrl, aspectRatio: 4 / 3, icon: Icons.storefront)),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    summary.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  Text('${summary.category.name} · $place', style: muted),
                  Text(
                    submitted != null
                        ? 'Soumis le ${formatDateTime(submitted)}'
                        : 'Modifié le ${formatDateTime(space.updatedAt)}',
                    style: muted,
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            SpaceStatusBadge(status: space.status),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Fiche de contrôle
// ---------------------------------------------------------------------------

/// /admin/spaces/:spaceId : aperçu en lecture seule, décisions et équipe du lieu.
class AdminSpaceScreen extends ConsumerStatefulWidget {
  const AdminSpaceScreen({super.key, required this.spaceId});

  final String spaceId;

  @override
  ConsumerState<AdminSpaceScreen> createState() => _AdminSpaceScreenState();
}

class _AdminSpaceScreenState extends ConsumerState<AdminSpaceScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) ref.read(adminModerationProvider.notifier).clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(adminSpaceProvider(widget.spaceId));
    final space = async.value;

    Widget header(String title, {String? subtitle}) => PageHeader(
      title: title,
      subtitle: subtitle,
      actions: [
        TextButton.icon(
          onPressed: () => context.go(auditOfTarget(widget.spaceId)),
          icon: const Icon(Icons.history),
          label: const Text('Historique'),
        ),
        TextButton.icon(
          onPressed: () => context.go(Routes.adminSpaces),
          icon: const Icon(Icons.arrow_back),
          label: const Text('File des lieux'),
        ),
      ],
    );

    if (space == null) {
      final error = async.error;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          header('Lieu'),
          Expanded(
            child: async.hasError
                ? (error is ApiException && error.statusCode == 404
                      ? const EmptyState(
                          icon: Icons.storefront_outlined,
                          title: 'Lieu introuvable',
                          message: 'Le lien est peut-être incorrect.',
                        )
                      : ErrorState(
                          message: error is ApiException ? error.userMessage : null,
                          onRetry: () => ref.invalidate(adminSpaceProvider(widget.spaceId)),
                        ))
                : const Center(child: CircularProgressIndicator()),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        header(space.name, subtitle: '${space.status.label} · ${space.summary.category.name}'),
        Expanded(
          child: AdminReviewLayout(
            preview: [..._preview(space), AdminSpaceTeam(spaceId: space.id)],
            actions: [_actions(space)],
          ),
        ),
      ],
    );
  }

  List<Widget> _preview(SpaceBusiness space) {
    final summary = space.summary;
    final detail = space.detail;
    final text = Theme.of(context).textTheme;
    final coords = detail.coordinates;
    final place = [detail.neighborhoodName, summary.communeName, summary.cityName].whereType<String>().join(', ');

    return [
      AdminCard(
        title: 'Fiche',
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.lg,
            children: [
              SizedBox(
                width: 240,
                child: ImagePreview(url: summary.coverUrl, aspectRatio: 4 / 3, icon: Icons.storefront),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AdminInfoLine(label: 'Catégorie', value: summary.category.name),
                    AdminInfoLine(label: 'Type', value: summary.typeName),
                    AdminInfoLine(label: 'Prix indicatif', value: summary.priceIndicative == null ? null : fcfa(summary.priceIndicative!)),
                    AdminInfoLine(label: 'Horaires', value: detail.openingSummary),
                    AdminInfoLine(label: 'Services', value: detail.services.map((s) => s.name).join(', ')),
                    AdminInfoLine(label: 'Photos', value: '${detail.gallery.length} dans la galerie'),
                    AdminInfoLine(label: 'Vues', value: '${space.viewCount}'),
                  ],
                ),
              ),
            ],
          ),
          Text('Description', style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
          SelectableText(detail.description ?? '—', style: text.bodyMedium),
        ],
      ),
      AdminCard(
        title: 'Localisation et contact',
        children: [
          AdminInfoLine(label: 'Adresse', value: detail.address),
          AdminInfoLine(label: 'Quartier, ville', value: place),
          AdminInfoLine(
            label: 'GPS',
            value: coords == null ? null : '${coords.latitude.toStringAsFixed(5)}, ${coords.longitude.toStringAsFixed(5)}',
          ),
          AdminInfoLine(label: 'Téléphone', value: detail.phone),
          AdminInfoLine(label: 'WhatsApp', value: detail.whatsapp),
          AdminInfoLine(label: 'Site web', value: detail.website),
        ],
      ),
      AdminCard(
        title: 'Historique',
        children: [
          AdminInfoLine(label: 'Créé le', value: formatDateTime(space.createdAt)),
          AdminInfoLine(label: 'Soumis le', value: _date(space.submittedAt)),
          AdminInfoLine(label: 'Publié le', value: _date(space.publishedAt)),
          AdminInfoLine(label: 'Modifié le', value: formatDateTime(space.updatedAt)),
          if (detail.video case final video?) VideoLink(video: video),
          AdminInfoLine(label: 'Lien public', value: detail.shareUrl),
        ],
      ),
    ];
  }

  String? _date(DateTime? value) => value == null ? null : formatDateTime(value);

  Widget _actions(SpaceBusiness space) {
    final status = space.status;
    final busy = ref.watch(adminModerationProvider).busy;
    final featured = space.featuredUntil;
    final isFeatured = featured != null && featured.isAfter(DateTime.now());

    Future<void> act(Future<Object?> Function(AdminModerationRepository r) action, String success) =>
        runAdminAction(context, ref, action: action, success: success, spaceId: space.id);

    Future<void> reject() async {
      final reason = await askAdminReason(
        context,
        title: 'Refuser la fiche ?',
        message: 'L’établissement verra ce motif, corrigera sa fiche puis la soumettra de nouveau.',
        fieldLabel: 'Motif du refus',
        confirmLabel: 'Refuser',
      );
      if (reason != null && mounted) await act((r) => r.rejectSpace(space.id, reason), 'Fiche refusée.');
    }

    Future<void> suspend() async {
      final ok = await confirmAdminAction(
        context,
        title: 'Suspendre le lieu ?',
        message: 'Il disparaît de l’application. Vous pourrez le republier.',
        confirmLabel: 'Suspendre',
        destructive: true,
      );
      if (ok && mounted) await act((r) => r.suspendSpace(space.id), 'Lieu suspendu.');
    }

    Future<void> archive() async {
      final ok = await confirmAdminAction(
        context,
        title: 'Archiver le lieu ?',
        message: 'C’est définitif : la fiche ne pourra plus être modifiée ni publiée.',
        confirmLabel: 'Archiver',
        destructive: true,
      );
      if (ok && mounted) await act((r) => r.archiveSpace(space.id), 'Lieu archivé.');
    }

    Future<void> feature() async {
      final until = await askFeaturedUntil(context, current: featured);
      if (until != null && mounted) {
        await act((r) => r.setSpaceFeatured(space.id, until), 'À la une jusqu’au ${formatDate(until)}.');
      }
    }

    final canPublish = status != SpaceStatus.published && status != SpaceStatus.archived && status != SpaceStatus.unknown;
    final buttons = <Widget>[
      if (canPublish)
        FilledButton.icon(
          onPressed: busy ? null : () => act((r) => r.publishSpace(space.id), 'Lieu publié.'),
          icon: Icon(status == SpaceStatus.suspended ? Icons.replay : Icons.check),
          label: Text(status == SpaceStatus.suspended ? 'Republier' : 'Publier'),
        ),
      if (status == SpaceStatus.pendingReview)
        OutlinedButton.icon(onPressed: busy ? null : reject, icon: const Icon(Icons.close), label: const Text('Refuser')),
      if (status == SpaceStatus.published) ...[
        OutlinedButton.icon(
          onPressed: busy ? null : feature,
          icon: const Icon(Icons.star_outline),
          label: Text(isFeatured ? 'Prolonger la une' : 'Mettre à la une'),
        ),
        if (isFeatured)
          TextButton(
            onPressed: busy ? null : () => act((r) => r.setSpaceFeatured(space.id, null), 'Retiré de la une.'),
            child: const Text('Retirer de la une'),
          ),
        OutlinedButton.icon(
          onPressed: busy ? null : suspend,
          icon: const Icon(Icons.pause_circle_outline),
          label: const Text('Suspendre'),
        ),
      ],
      if (status != SpaceStatus.archived && status != SpaceStatus.unknown)
        TextButton.icon(
          onPressed: busy ? null : archive,
          style: TextButton.styleFrom(foregroundColor: AppColors.error),
          icon: const Icon(Icons.archive_outlined),
          label: const Text('Archiver'),
        ),
    ];

    return AdminActionsCard(
      statusLabel: status == SpaceStatus.pendingReview ? 'En attente de votre validation' : status.label,
      explanation: switch (status) {
        SpaceStatus.pendingReview => 'Vérifiez la couverture, la description, le GPS et le contact, puis décidez.',
        SpaceStatus.draft => 'Brouillon pas encore soumis. Vous pouvez le publier directement s’il est complet.',
        SpaceStatus.published => 'Visible dans l’application.',
        SpaceStatus.suspended => 'Masqué de l’application. Republiez-le une fois le problème réglé.',
        SpaceStatus.rejected => 'En attente des corrections de l’établissement.',
        SpaceStatus.archived => 'Archivé : plus aucune action possible.',
        _ => '',
      },
      lines: [
        if (space.rejectionReason case final reason? when status == SpaceStatus.rejected) 'Motif du refus : $reason',
        if (isFeatured) 'À la une jusqu’au ${formatDate(featured)}',
      ],
      buttons: buttons,
    );
  }
}