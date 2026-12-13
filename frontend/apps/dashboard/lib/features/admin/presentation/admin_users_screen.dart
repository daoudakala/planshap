import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_ui/planshap_ui.dart';

import '../../../router/access.dart';
import '../../../shared/formatting.dart';
import '../../../shared/paged_list.dart';
import '../../../shared/system_screens.dart';
import '../application/admin_moderation.dart';
import '../application/admin_supervision.dart';
import 'admin_widgets.dart';

// ---------------------------------------------------------------------------
// Liste
// ---------------------------------------------------------------------------

/// /admin/users : tous les comptes, filtrés par recherche, rôle et statut dans l'URL.
class AdminUsersScreen extends ConsumerWidget {
  const AdminUsersScreen({super.key, required this.query});

  final AdminUsersQuery query;

  void _go(BuildContext context, AdminUsersQuery next, {int page = 1}) =>
      context.go(adminUsersLocation(next, page: page));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filtered = query.q != null || query.role != null || query.status != null;
    final body = PagedList<UserAdmin>(
      async: ref.watch(adminUsersProvider(query)),
      offset: query.offset,
      pageSize: adminPageSize,
      rowBuilder: (_, user) => _UserRow(item: user),
      empty: EmptyState(
        icon: Icons.person_search_outlined,
        title: filtered ? 'Aucun compte ne correspond' : 'Aucun compte',
        message: filtered ? 'Changez de recherche, de rôle ou de statut.' : 'Les comptes créés apparaîtront ici.',
        actionLabel: filtered ? 'Retirer les filtres' : 'Actualiser',
        onAction: filtered
            ? () => _go(context, (q: null, role: null, status: null, offset: 0))
            : () => ref.invalidate(adminUsersProvider(query)),
      ),
      onPage: (number) => _go(context, query, page: number),
      onRetry: () => ref.invalidate(adminUsersProvider(query)),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const PageHeader(
          title: 'Utilisateurs',
          subtitle: 'Recherchez un compte, suspendez-le ou changez ses rôles.',
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.xl, 0, AppSpacing.xl, AppSpacing.md),
          child: Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.md,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(
                width: 320,
                child: AdminSearchField(
                  initial: query.q,
                  hint: 'Nom, e-mail ou téléphone',
                  onSearch: (value) => _go(context, (q: value, role: query.role, status: query.status, offset: 0)),
                ),
              ),
              SizedBox(
                width: 220,
                child: DropdownButtonFormField<UserRole?>(
                  key: ValueKey('role|${query.role}'),
                  initialValue: query.role,
                  decoration: const InputDecoration(labelText: 'Rôle'),
                  isExpanded: true,
                  items: [
                    const DropdownMenuItem(value: null, child: Text('Tous les rôles')),
                    for (final role in adminFilterRoles)
                      DropdownMenuItem(value: role, child: Text(adminRoleLabel(role))),
                  ],
                  onChanged: (value) => _go(context, (q: query.q, role: value, status: query.status, offset: 0)),
                ),
              ),
              SizedBox(
                width: 200,
                child: DropdownButtonFormField<UserStatus?>(
                  key: ValueKey('status|${query.status}'),
                  initialValue: query.status,
                  decoration: const InputDecoration(labelText: 'Statut'),
                  isExpanded: true,
                  items: const [
                    DropdownMenuItem(value: null, child: Text('Tous')),
                    DropdownMenuItem(value: UserStatus.active, child: Text('Actifs')),
                    DropdownMenuItem(value: UserStatus.suspended, child: Text('Suspendus')),
                    DropdownMenuItem(value: UserStatus.deactivated, child: Text('Supprimés')),
                  ],
                  onChanged: (value) => _go(context, (q: query.q, role: query.role, status: value, offset: 0)),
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

class _UserAvatar extends StatelessWidget {
  const _UserAvatar({required this.user, this.radius = 20});

  final User user;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final url = user.avatarUrl;
    final name = user.fullName.trim();
    return CircleAvatar(
      radius: radius,
      backgroundColor: AppColors.primarySoft,
      foregroundImage: url == null ? null : NetworkImage(url),
      child: Text(
        name.isEmpty ? '?' : name.characters.first.toUpperCase(),
        style: const TextStyle(color: AppColors.primary),
      ),
    );
  }
}

/// Pastilles des rôles d'un compte (le rôle « user » n'est pas affiché).
class _RoleBadges extends StatelessWidget {
  const _RoleBadges({required this.roles});

  final List<UserRole> roles;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: AppSpacing.xs,
    runSpacing: AppSpacing.xs,
    children: [
      for (final role in roles)
        if (role != UserRole.user)
          adminPrivilegedRoles.contains(role)
              ? StatusBadge(label: adminRoleLabel(role), tone: BadgeTone.brand, dense: true)
              : StatusBadge(label: adminRoleLabel(role), dense: true),
    ],
  );
}

class _UserRow extends StatelessWidget {
  const _UserRow({required this.item});

  final UserAdmin item;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final muted = text.bodySmall?.copyWith(color: AppColors.textSecondary);
    final user = item.user;
    final lastLogin = item.lastLoginAt;

    return InkWell(
      onTap: () => context.go(Routes.adminUser(item.id)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Row(
          children: [
            _UserAvatar(user: user),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Text(
                    user.fullName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  Text([user.phone, ?user.email].join(' · '), style: muted),
                  Text(
                    [
                      'Inscrit le ${formatDate(user.createdAt)}',
                      lastLogin == null ? 'jamais connecté' : 'dernière connexion le ${formatDate(lastLogin)}',
                    ].join(' · '),
                    style: muted,
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Flexible(child: _RoleBadges(roles: user.roles)),
            if (user.status != UserStatus.active) ...[
              const SizedBox(width: AppSpacing.sm),
              StatusBadge(label: user.status.label, dense: true),
            ],
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Fiche
// ---------------------------------------------------------------------------

/// /admin/users/:userId : identité, connexion ; décisions : statut, rôles.
class AdminUserScreen extends ConsumerStatefulWidget {
  const AdminUserScreen({super.key, required this.userId});

  final String userId;

  @override
  ConsumerState<AdminUserScreen> createState() => _AdminUserScreenState();
}

class _AdminUserScreenState extends ConsumerState<AdminUserScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) ref.read(adminModerationProvider.notifier).clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(adminUserProvider(widget.userId));
    final item = async.value;

    Widget header(String title, {String? subtitle}) => PageHeader(
      title: title,
      subtitle: subtitle,
      actions: [
        TextButton.icon(
          onPressed: () => context.go(auditOfTarget(widget.userId)),
          icon: const Icon(Icons.history),
          label: const Text('Historique'),
        ),
        TextButton.icon(
          onPressed: () => context.go(Routes.adminUsers),
          icon: const Icon(Icons.arrow_back),
          label: const Text('Utilisateurs'),
        ),
      ],
    );

    if (item == null) {
      final error = async.error;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          header('Compte'),
          Expanded(
            child: async.hasError
                ? (error is ApiException && error.statusCode == 404
                      ? const EmptyState(
                          icon: Icons.person_off_outlined,
                          title: 'Compte introuvable',
                          message: 'Le lien est peut-être incorrect.',
                        )
                      : ErrorState(
                          message: error is ApiException ? error.userMessage : null,
                          onRetry: () => ref.invalidate(adminUserProvider(widget.userId)),
                        ))
                : const Center(child: CircularProgressIndicator()),
          ),
        ],
      );
    }

    final user = item.user;
    final roles = [
      for (final role in user.roles)
        if (role != UserRole.user) adminRoleLabel(role),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        header(user.fullName, subtitle: [user.status.label, if (roles.isEmpty) 'Visiteur' else ...roles].join(' · ')),
        Expanded(
          child: AdminReviewLayout(
            preview: [_Identity(item: item)],
            actions: [
              _StatusCard(item: item),
              // Clé : les cases repartent des rôles relus après chaque enregistrement
              _RolesCard(key: ValueKey('${item.id}|${user.roles.join(',')}|${item.updatedAt}'), item: item),
            ],
          ),
        ),
      ],
    );
  }
}

class _Identity extends StatelessWidget {
  const _Identity({required this.item});

  final UserAdmin item;

  @override
  Widget build(BuildContext context) {
    final user = item.user;
    final phoneVerified = user.phoneVerifiedAt;
    final emailVerified = user.emailVerifiedAt;
    final lastLogin = item.lastLoginAt;
    final methods = [if (item.hasPassword) 'Mot de passe', if (item.googleLinked) 'Google'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        AdminCard(
          title: 'Identité',
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.lg,
              children: [
                _UserAvatar(user: user, radius: 36),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AdminInfoLine(label: 'Nom', value: user.fullName),
                      AdminInfoLine(
                        label: 'Téléphone',
                        value: phoneVerified == null
                            ? '${user.phone} (non vérifié)'
                            : '${user.phone} (vérifié le ${formatDate(phoneVerified)})',
                      ),
                      AdminInfoLine(
                        label: 'E-mail',
                        value: user.email == null
                            ? null
                            : emailVerified == null
                            ? '${user.email} (non vérifié)'
                            : '${user.email} (vérifié le ${formatDate(emailVerified)})',
                      ),
                      AdminInfoLine(label: 'Identifiant', value: user.id),
                    ],
                  ),
                ),
              ],
            ),
            Align(alignment: Alignment.centerLeft, child: _RoleBadges(roles: user.roles)),
          ],
        ),
        AdminCard(
          title: 'Connexion',
          children: [
            AdminInfoLine(label: 'Se connecte avec', value: methods.isEmpty ? null : methods.join(' et ')),
            AdminInfoLine(label: 'Inscrit le', value: formatDateTime(user.createdAt)),
            AdminInfoLine(
              label: 'Dernière connexion',
              value: lastLogin == null ? 'Jamais' : formatDateTime(lastLogin),
            ),
            AdminInfoLine(label: 'Modifié le', value: formatDateTime(item.updatedAt)),
            if (item.isAdministrator)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => context.go(auditOfActor(item.id)),
                  icon: const Icon(Icons.manage_search),
                  label: const Text('Ses actions dans le journal'),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// Suspension / réactivation.
class _StatusCard extends ConsumerWidget {
  const _StatusCard({required this.item});

  final UserAdmin item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final muted = text.bodySmall?.copyWith(color: AppColors.textSecondary);
    final busy = ref.watch(adminModerationProvider).busy;
    final session = ref.watch(sessionProvider);
    final access = DashboardAccess.of(session);
    final isMe = session is SessionSignedIn && session.user.id == item.id;
    final user = item.user;
    final suspended = user.status == UserStatus.suspended;

    Future<void> suspend() async {
      final reason = await askAdminReason(
        context,
        title: 'Suspendre ${user.fullName} ?',
        message:
            'Le compte est déconnecté tout de suite de tous ses appareils et ne peut plus se connecter. '
            'Vous pourrez le réactiver. Le motif se retrouve dans l’historique du compte.',
        fieldLabel: 'Motif (conservé dans le journal)',
        confirmLabel: 'Suspendre',
        destructive: true,
      );
      if (reason != null && context.mounted) {
        await runAdminAction(
          context,
          ref,
          action: (_) => ref.read(adminUsersRepositoryProvider).setStatus(item.id, UserStatus.suspended, reason: reason),
          success: 'Compte suspendu.',
          userId: item.id,
        );
      }
    }

    Future<void> reactivate() => runAdminAction(
      context,
      ref,
      action: (_) => ref.read(adminUsersRepositoryProvider).setStatus(item.id, UserStatus.active),
      success: 'Compte réactivé.',
      userId: item.id,
    );

    final String? blocked = switch (user.status) {
      UserStatus.deactivated => 'Compte supprimé par son titulaire : son statut ne peut plus changer.',
      _ when isMe => 'Vous ne pouvez pas modifier le statut de votre propre compte.',
      _ when item.isAdministrator && !access.superAdmin =>
        'Seul un super-administrateur peut suspendre un administrateur.',
      _ => null,
    };

    return AdminCard(
      title: 'Statut',
      children: [
        Text(user.status.label, style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
        if (blocked != null)
          Text(blocked, style: muted)
        else if (suspended)
          FilledButton.icon(
            onPressed: busy ? null : reactivate,
            icon: const Icon(Icons.replay),
            label: const Text('Réactiver'),
          )
        else if (user.status == UserStatus.active)
          TextButton.icon(
            onPressed: busy ? null : suspend,
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            icon: const Icon(Icons.block),
            label: const Text('Suspendre le compte'),
          ),
      ],
    );
  }
}

/// Rôles du compte : Business pour tout admin, administration pour le super-administrateur.
class _RolesCard extends ConsumerStatefulWidget {
  const _RolesCard({super.key, required this.item});

  final UserAdmin item;

  @override
  ConsumerState<_RolesCard> createState() => _RolesCardState();
}

class _RolesCardState extends ConsumerState<_RolesCard> {
  late final Set<UserRole> _checked = {
    for (final role in adminFilterRoles)
      if (widget.item.user.roles.contains(role)) role,
  };

  Future<void> _save(List<UserRole> next, String change) async {
    final current = widget.item.user.roles;
    final removesTeamRole = adminBusinessRoles.any((r) => current.contains(r) && !next.contains(r));
    final ok = await confirmAdminAction(
      context,
      title: 'Modifier les rôles ?',
      message: [
        change,
        if (removesTeamRole)
          'Ses équipes ne changent pas : retirer un rôle ne retire pas la personne des organisateurs '
              'ou des lieux dont elle fait partie.',
      ].join('\n\n'),
      confirmLabel: 'Enregistrer',
    );
    if (!ok || !mounted) return;
    await runAdminAction(
      context,
      ref,
      action: (_) => ref.read(adminUsersRepositoryProvider).setRoles(widget.item.id, next),
      success: 'Rôles enregistrés.',
      userId: widget.item.id,
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final muted = text.bodySmall?.copyWith(color: AppColors.textSecondary);
    final busy = ref.watch(adminModerationProvider).busy;
    final superAdmin = ref.watch(sessionProvider.select(DashboardAccess.of)).superAdmin;
    final user = widget.item.user;
    final deleted = user.status == UserStatus.deactivated;
    final next = adminRolesToSend(current: user.roles, checked: _checked, superAdmin: superAdmin);
    final change = adminRolesChange(user.roles, next);
    final heldPrivileged = adminPrivilegedRoles.where(user.roles.contains).map(adminRoleLabel).toList();

    Widget box(UserRole role, {String? subtitle}) => CheckboxListTile(
      dense: true,
      contentPadding: EdgeInsets.zero,
      controlAffinity: ListTileControlAffinity.leading,
      value: _checked.contains(role),
      title: Text(adminRoleLabel(role)),
      subtitle: subtitle == null ? null : Text(subtitle),
      onChanged: busy || deleted
          ? null
          : (value) => setState(() => value == true ? _checked.add(role) : _checked.remove(role)),
    );

    return AdminCard(
      title: 'Rôles',
      children: [
        const CheckboxListTile(
          dense: true,
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          value: true,
          onChanged: null,
          title: Text('Visiteur'),
          subtitle: Text('Toujours conservé'),
        ),
        box(UserRole.organizer, subtitle: 'Accès à l’espace Organisateur'),
        box(UserRole.spaceManager, subtitle: 'Accès à l’espace Établissement'),
        if (superAdmin) ...[
          box(UserRole.admin, subtitle: 'Accès à l’espace Admin'),
          box(UserRole.superAdmin, subtitle: 'Gère aussi les comptes d’administration'),
        ] else if (heldPrivileged.isNotEmpty)
          Text('${heldPrivileged.join(', ')} : modifiable par un super-administrateur.', style: muted),
        if (deleted) Text('Compte supprimé par son titulaire.', style: muted),
        if (change != null) Text(change, style: text.bodySmall?.copyWith(fontWeight: FontWeight.w600)),
        FilledButton(
          onPressed: busy || deleted || change == null ? null : () => _save(next, change),
          child: const Text('Enregistrer les rôles'),
        ),
      ],
    );
  }
}