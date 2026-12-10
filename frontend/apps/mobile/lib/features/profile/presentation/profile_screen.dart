import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_ui/planshap_ui.dart';

import '../../../router/router.dart';
import '../../favorites/application/favorites_controller.dart';
import '../../location/application/zone_controller.dart';
import '../application/profile_actions.dart';

String _initials(String name) {
  final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
  if (parts.isEmpty) return '?';
  final first = parts.first[0];
  final last = parts.length > 1 ? parts.last[0] : '';
  return (first + last).toUpperCase();
}

/// Onglet Profil (compte requis : RequireAccount dans le router).
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider);
    if (session is! SessionSignedIn) return const LoadingState();

    final user = session.user;
    final me = session.me;
    final roles = session.roles;
    final zone = ref.watch(zoneProvider).zone;

    Future<void> refresh() async {
      ref
        ..invalidate(upcomingTicketCountProvider)
        ..invalidate(orderCountProvider)
        ..invalidate(favoritesSummaryProvider);
      await ref.read(sessionProvider.notifier).refreshMe();
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: RefreshIndicator(
        onRefresh: refresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
          children: [
            _Header(user: user, me: me),
            const _Counters(),
            const _SectionTitle('Mon compte'),
            _Item(
              icon: Icons.person_outline,
              title: 'Modifier mon profil',
              onTap: () => context.push(Routes.profileEdit),
            ),
            _Item(
              icon: Icons.interests_outlined,
              title: "Mes centres d'intérêt",
              subtitle: me == null || me.interestIds.isEmpty
                  ? 'Pour des suggestions qui vous ressemblent'
                  : '${me.interestIds.length} sélectionné${me.interestIds.length > 1 ? 's' : ''}',
              onTap: () => context.push(Routes.profileInterests),
            ),
            if (me?.hasPassword ?? true)
              _Item(
                icon: Icons.lock_outline,
                title: 'Changer le mot de passe',
                onTap: () => context.push(Routes.profilePassword),
              ),
            _Item(
              icon: Icons.receipt_long_outlined,
              title: 'Mes commandes',
              onTap: () => context.push(Routes.profileOrders),
            ),
            const _SectionTitle('Préférences'),
            _Item(
              icon: Icons.place_outlined,
              title: 'Ma zone',
              subtitle: zone.label,
              onTap: () => context.push('${Routes.zone}/pick'),
            ),
            if (roles.hasBusinessAccess || roles.isAdmin) ...[
              const _SectionTitle('Espace pro'),
              if (roles.isOrganizer || roles.isAdmin)
                _Item(
                  icon: Icons.qr_code_scanner,
                  title: 'Contrôler les billets',
                  subtitle: 'Scan à l\'entrée, même sans réseau',
                  onTap: () => context.push(Routes.scan),
                ),
              const _BusinessNotice(),
            ],
            const _SectionTitle('Session'),
            _Item(icon: Icons.logout, title: 'Se déconnecter', onTap: () => _confirmLogout(context, ref)),
            _Item(
              icon: Icons.devices_other_outlined,
              title: 'Se déconnecter de tous les appareils',
              onTap: () => _confirmLogout(context, ref, everywhere: true),
            ),
            _Item(
              icon: Icons.delete_outline,
              title: 'Supprimer mon compte',
              color: AppColors.error,
              onTap: () => _confirmDelete(context, ref),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmLogout(BuildContext context, WidgetRef ref, {bool everywhere = false}) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(everywhere ? 'Se déconnecter partout ?' : 'Se déconnecter ?'),
        content: Text(
          everywhere
              ? 'Toutes vos sessions seront fermées, sur ce téléphone comme sur vos autres appareils.'
              : 'Vos billets enregistrés sur ce téléphone seront effacés. Vous les retrouverez en vous reconnectant.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(false), child: const Text('Annuler')),
          FilledButton(onPressed: () => Navigator.of(dialogContext).pop(true), child: const Text('Se déconnecter')),
        ],
      ),
    );
    if (confirmed == true) await ref.read(profileActionsProvider).logout(everywhere: everywhere);
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(context: context, builder: (_) => const _DeleteAccountDialog());
    if (confirmed != true || !context.mounted) return;
    try {
      await ref.read(profileActionsProvider).deleteAccount();
    } on ApiException catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.userMessage)));
      }
    }
  }
}

class _Header extends ConsumerWidget {
  const _Header({required this.user, required this.me});

  final User user;
  final Me? me;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final avatarUrl = user.avatarUrl;
    final completion = me?.profileCompletion ?? 100;

    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.screen, AppSpacing.lg, AppSpacing.screen, AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ClipOval(
                child: SizedBox.square(
                  dimension: AppSizes.avatarLg,
                  child: avatarUrl != null
                      ? AppNetworkImage(url: avatarUrl, fallbackIcon: Icons.person_outline)
                      : ColoredBox(
                          color: AppColors.primarySoft,
                          child: Center(
                            child: Text(
                              _initials(user.fullName),
                              style: text.titleLarge?.copyWith(color: AppColors.primary, fontWeight: FontWeight.w700),
                            ),
                          ),
                        ),
                ),
              ),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(user.fullName, style: text.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
                    Text(user.phone, style: text.bodyMedium?.copyWith(color: AppColors.textSecondary)),
                    if (user.email case final email?)
                      Text(email, style: text.bodySmall?.copyWith(color: AppColors.textSecondary)),
                  ],
                ),
              ),
            ],
          ),
          if (completion < 100) ...[
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Profil complété à $completion %', style: text.bodySmall),
                      const SizedBox(height: AppSpacing.xs),
                      ClipRRect(
                        borderRadius: AppRadius.pillAll,
                        child: LinearProgressIndicator(
                          value: completion / 100,
                          minHeight: AppSpacing.sm,
                          color: AppColors.primary,
                          backgroundColor: AppColors.surfaceMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                TextButton(onPressed: () => context.push(Routes.profileEdit), child: const Text('Compléter')),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _Counters extends ConsumerWidget {
  const _Counters();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    String value(AsyncValue<int?> async) => async.value?.toString() ?? '–';
    final favorites = ref.watch(favoritesSummaryProvider).whenData((s) => s?.total);

    return Padding(
      padding: AppSpacing.screenPadding,
      child: Row(
        children: [
          _Counter(
            value: value(ref.watch(upcomingTicketCountProvider)),
            label: 'Billets à venir',
            onTap: () => context.go(Routes.tickets),
          ),
          const SizedBox(width: AppSpacing.sm),
          _Counter(value: value(favorites), label: 'Favoris', onTap: () => context.go(Routes.favorites)),
          const SizedBox(width: AppSpacing.sm),
          _Counter(
            value: value(ref.watch(orderCountProvider)),
            label: 'Commandes',
            onTap: () => context.push(Routes.profileOrders),
          ),
        ],
      ),
    );
  }
}

class _Counter extends StatelessWidget {
  const _Counter({required this.value, required this.label, required this.onTap});

  final String value;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Expanded(
      child: Material(
        color: AppColors.surface,
        borderRadius: AppRadius.mdAll,
        child: InkWell(
          borderRadius: AppRadius.mdAll,
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
            decoration: BoxDecoration(
              borderRadius: AppRadius.mdAll,
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                Text(value, style: text.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
                Text(label, style: text.labelSmall?.copyWith(color: AppColors.textSecondary)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(AppSpacing.screen, AppSpacing.xl, AppSpacing.screen, AppSpacing.xs),
    child: Text(
      title.toUpperCase(),
      style: Theme.of(context).textTheme.labelSmall?.copyWith(color: AppColors.textTertiary, letterSpacing: 1),
    ),
  );
}

class _Item extends StatelessWidget {
  const _Item({required this.icon, required this.title, this.subtitle, required this.onTap, this.color});

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: AppSpacing.screenPadding,
    leading: Icon(icon, color: color ?? AppColors.textSecondary),
    title: Text(title, style: color == null ? null : TextStyle(color: color)),
    subtitle: subtitle == null ? null : Text(subtitle!),
    trailing: color == null ? const Icon(Icons.chevron_right, color: AppColors.textTertiary) : null,
    onTap: onTap,
  );
}

class _BusinessNotice extends StatelessWidget {
  const _BusinessNotice();

  @override
  Widget build(BuildContext context) => Padding(
    padding: AppSpacing.screenPadding,
    child: Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: const BoxDecoration(color: AppColors.infoSoft, borderRadius: AppRadius.mdAll),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.storefront_outlined, color: AppColors.info),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              'Gérez vos lieux, annonces, événements et ventes depuis le tableau de bord PLAN SHAP sur le Web.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ],
      ),
    ),
  );
}

/// Confirmation forte : il faut taper SUPPRIMER.
class _DeleteAccountDialog extends StatefulWidget {
  const _DeleteAccountDialog();

  @override
  State<_DeleteAccountDialog> createState() => _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends State<_DeleteAccountDialog> {
  static const _word = 'SUPPRIMER';
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Supprimer mon compte ?'),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Vos informations personnelles seront effacées et votre compte anonymisé. '
          'Vos billets, favoris et avis ne seront plus accessibles. Cette action est définitive.',
        ),
        const SizedBox(height: AppSpacing.md),
        const Text('Tapez $_word pour confirmer.'),
        const SizedBox(height: AppSpacing.sm),
        TextField(
          controller: _controller,
          autofocus: true,
          textCapitalization: TextCapitalization.characters,
          onChanged: (_) => setState(() {}),
        ),
      ],
    ),
    actions: [
      TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Annuler')),
      FilledButton(
        style: FilledButton.styleFrom(backgroundColor: AppColors.error),
        onPressed: _controller.text.trim() == _word ? () => Navigator.of(context).pop(true) : null,
        child: const Text('Supprimer'),
      ),
    ],
  );
}
