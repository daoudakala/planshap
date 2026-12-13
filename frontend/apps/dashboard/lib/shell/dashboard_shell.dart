import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_ui/planshap_ui.dart';

import '../router/access.dart';

/// Largeurs de mise en page (pixels logiques).
abstract final class DashboardBreakpoints {
  /// À partir de cette largeur : barre latérale dépliée (icône + libellé).
  static const wide = 1100.0;

  /// À partir de cette largeur : rail d'icônes ; en dessous : tiroir.
  static const medium = 700.0;

  static const sidebarWidth = 248.0;
  static const railWidth = 72.0;
}

/// Entrée de navigation.
class NavItem {
  const NavItem({required this.label, required this.icon, required this.path, this.exact = false});

  final String label;
  final IconData icon;
  final String path;

  /// Actif seulement sur ce chemin exact (tableau de bord d'un organisateur : ses sous-pages
  /// ont leurs propres entrées).
  final bool exact;

  bool isSelected(String location) => location == path || (!exact && location.startsWith('$path/'));
}

class NavSection {
  const NavSection({required this.title, required this.items});

  final String title;
  final List<NavItem> items;
}

/// Sections visibles selon les droits du compte et l'organisateur ouvert (fonction pure, testée).
///
/// `organizerId` : organisateur ouvert dans l'adresse ; `canManage` : rôle propriétaire ou
/// gestionnaire (false tant que le rôle n'est pas connu, ou pour un contrôleur).
List<NavSection> navSectionsFor(DashboardAccess access, {String? organizerId, bool canManage = false}) => [
  // Administration en tête (page d'arrivée d'un admin) ; complétée à chaque lot de l'espace Admin
  if (access.admin)
    const NavSection(
      title: 'Administration',
      items: [
        // Exact : les rubriques /admin/… auront leurs propres entrées
        NavItem(label: "Vue d'ensemble", icon: Icons.insights_outlined, path: Routes.admin, exact: true),
      ],
    ),
  if (access.admin)
    const NavSection(
      title: 'À valider',
      items: [
        NavItem(label: 'Événements', icon: Icons.event_available_outlined, path: Routes.adminEvents),
        NavItem(label: 'Lieux', icon: Icons.storefront_outlined, path: Routes.adminSpaces),
      ],
    ),
  if (access.admin)
    const NavSection(
      title: 'Partenaires',
      items: [
        NavItem(label: 'Organisateurs', icon: Icons.verified_outlined, path: Routes.adminOrganizers),
      ],
    ),
  if (access.admin)
    const NavSection(
      title: 'Finance',
      items: [
        NavItem(label: 'Retraits', icon: Icons.payments_outlined, path: Routes.adminWithdrawals),
        NavItem(label: 'Moyens de retrait', icon: Icons.account_balance_wallet_outlined, path: Routes.adminPayoutMethods),
        NavItem(label: 'Remboursements', icon: Icons.undo_outlined, path: Routes.adminRefunds),
        NavItem(label: 'Commissions', icon: Icons.percent, path: Routes.adminCommissions),
      ],
    ),
  if (access.admin)
    const NavSection(
      title: 'Modération',
      items: [
        NavItem(label: 'Signalements', icon: Icons.flag_outlined, path: Routes.adminReports),
        NavItem(label: 'Avis', icon: Icons.star_outline, path: Routes.adminReviews),
        NavItem(label: 'Annonces', icon: Icons.campaign_outlined, path: Routes.adminAnnouncements),
      ],
    ),
  if (access.admin)
    const NavSection(
      title: 'Supervision',
      items: [
        NavItem(label: 'Commandes', icon: Icons.receipt_long_outlined, path: Routes.adminOrders),
        NavItem(label: 'Paiements', icon: Icons.payments_outlined, path: Routes.adminPayments),
        NavItem(label: 'Journal', icon: Icons.history, path: Routes.adminAudit),
      ],
    ),
  if (access.admin)
    const NavSection(
      title: 'Référentiels',
      items: [
        NavItem(label: 'Géographie', icon: Icons.map_outlined, path: Routes.adminGeo),
        NavItem(label: 'Catalogue', icon: Icons.category_outlined, path: Routes.adminCatalog),
      ],
    ),
  if (access.admin)
    const NavSection(
      title: 'Comptes',
      items: [
        NavItem(label: 'Utilisateurs', icon: Icons.person_search_outlined, path: Routes.adminUsers),
      ],
    ),
  if (access.spaces)
    const NavSection(
      title: 'Établissement',
      items: [
        NavItem(label: 'Mes lieux', icon: Icons.storefront_outlined, path: Routes.spaces),
        NavItem(label: 'Annonces', icon: Icons.campaign_outlined, path: Routes.announcements),
      ],
    ),
  if (access.organizer && organizerId == null)
    const NavSection(
      title: 'Organisateur',
      items: [NavItem(label: 'Mes organisateurs', icon: Icons.groups_outlined, path: Routes.organizers)],
    ),
  if (access.organizer && organizerId != null)
    NavSection(
      title: 'Organisateur',
      items: [
        NavItem(
          label: 'Tableau de bord',
          icon: Icons.space_dashboard_outlined,
          path: Routes.organizer(organizerId),
          exact: true,
        ),
        if (canManage)
          NavItem(label: 'Événements', icon: Icons.event_outlined, path: Routes.organizerEvents(organizerId)),
        NavItem(label: 'Équipe', icon: Icons.group_outlined, path: Routes.organizerTeam(organizerId)),
        if (canManage)
          NavItem(
            label: 'Finance',
            icon: Icons.account_balance_wallet_outlined,
            path: Routes.organizerFinance(organizerId),
          ),
        NavItem(label: 'Profil', icon: Icons.badge_outlined, path: Routes.organizerProfile(organizerId)),
      ],
    ),
  // Compte Établissement sans organisateur : porte d'entrée vers l'organisation d'événements
  if (!access.organizer && access.spaces)
    const NavSection(
      title: 'Organisateur',
      items: [NavItem(label: 'Devenir organisateur', icon: Icons.add_business_outlined, path: Routes.organizerNew)],
    ),
];

/// Cadre de l'espace pro : barre latérale (ou rail, ou tiroir), en-tête, page.
class DashboardShell extends ConsumerWidget {
  const DashboardShell({super.key, required this.location, required this.child});

  final String location;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final organizerId = Routes.organizerIdFrom(location);
    final current = organizerId == null
        ? null
        : ref.watch(myOrganizersProvider).value?.where((o) => o.id == organizerId).firstOrNull;
    final sections = navSectionsFor(
      ref.watch(sessionProvider.select(DashboardAccess.of)),
      organizerId: organizerId,
      canManage: current != null && current.myRole.canManage,
    );
    // Visiteur qui crée son premier organisateur (/o/new) : pas encore de navigation
    final hasNav = sections.isNotEmpty;
    final width = MediaQuery.sizeOf(context).width;
    final wide = width >= DashboardBreakpoints.wide;
    final medium = width >= DashboardBreakpoints.medium || !hasNav;

    void open(String path) {
      if (!medium) Navigator.of(context).maybePop(); // ferme le tiroir
      context.go(path);
    }

    final navigation = _Sidebar(sections: sections, location: location, extended: wide || !medium, onOpen: open);

    return Scaffold(
      drawer: medium ? null : Drawer(width: DashboardBreakpoints.sidebarWidth, child: SafeArea(child: navigation)),
      body: Row(
        children: [
          if (medium && hasNav)
            SizedBox(
              width: wide ? DashboardBreakpoints.sidebarWidth : DashboardBreakpoints.railWidth,
              child: navigation,
            ),
          if (medium && hasNav) const VerticalDivider(width: 1, thickness: 1, color: AppColors.divider),
          Expanded(
            child: Column(
              children: [
                _TopBar(showMenu: !medium, location: location),
                const Divider(height: 1, thickness: 1, color: AppColors.divider),
                Expanded(child: child),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({required this.sections, required this.location, required this.extended, required this.onOpen});

  final List<NavSection> sections;
  final String location;
  final bool extended;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Material(
      color: Theme.of(context).colorScheme.surface,
      child: ListView(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg, horizontal: AppSpacing.sm),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
            child: extended
                ? Text(
                    'PLAN SHAP',
                    style: text.titleLarge?.copyWith(color: AppColors.primary, fontWeight: FontWeight.w800),
                  )
                : Text(
                    'PS',
                    textAlign: TextAlign.center,
                    style: text.titleLarge?.copyWith(color: AppColors.primary, fontWeight: FontWeight.w800),
                  ),
          ),
          if (extended)
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.sm, 0, AppSpacing.sm, 0),
              child: Text('Espace pro', style: text.labelMedium?.copyWith(color: AppColors.textSecondary)),
            ),
          for (final section in sections) ...[
            const SizedBox(height: AppSpacing.lg),
            if (extended)
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.sm, 0, AppSpacing.sm, AppSpacing.xs),
                child: Text(
                  section.title.toUpperCase(),
                  style: text.labelSmall?.copyWith(color: AppColors.textSecondary, letterSpacing: 0.8),
                ),
              )
            else
              const Divider(color: AppColors.divider),
            for (final item in section.items)
              _NavTile(item: item, selected: item.isSelected(location), extended: extended, onTap: () => onOpen(item.path)),
          ],
        ],
      ),
    );
  }
}

class _NavTile extends StatelessWidget {
  const _NavTile({required this.item, required this.selected, required this.extended, required this.onTap});

  final NavItem item;
  final bool selected;
  final bool extended;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.primary : AppColors.textSecondary;
    final tile = Material(
      color: selected ? AppColors.primarySoft : Colors.transparent,
      borderRadius: AppRadius.mdAll,
      child: InkWell(
        borderRadius: AppRadius.mdAll,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm + 2),
          child: Row(
            mainAxisAlignment: extended ? MainAxisAlignment.start : MainAxisAlignment.center,
            children: [
              Icon(item.icon, color: color, size: AppSizes.iconMd),
              if (extended) ...[
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    item.label,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: selected ? AppColors.primary : null,
                      fontWeight: selected ? FontWeight.w600 : null,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: extended ? tile : Tooltip(message: item.label, child: tile),
    );
  }
}

/// En-tête : menu (petit écran), organisateur ouvert (sélecteur) et compte.
class _TopBar extends ConsumerWidget {
  const _TopBar({required this.showMenu, required this.location});

  final bool showMenu;
  final String location;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider);
    final name = session is SessionSignedIn ? session.user.fullName : '';

    return Material(
      color: Theme.of(context).colorScheme.surface,
      child: SizedBox(
        height: 64,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Row(
            children: [
              if (showMenu)
                IconButton(
                  tooltip: 'Menu',
                  icon: const Icon(Icons.menu),
                  onPressed: () => Scaffold.of(context).openDrawer(),
                ),
              if (Routes.organizerIdFrom(location) case final organizerId?)
                Flexible(child: _OrganizerSwitcher(location: location, organizerId: organizerId)),
              const Spacer(),
              PopupMenuButton<String>(
                tooltip: 'Mon compte',
                position: PopupMenuPosition.under,
                onSelected: (value) {
                  if (value == 'logout') ref.read(sessionProvider.notifier).logout();
                },
                itemBuilder: (_) => [
                  PopupMenuItem<String>(enabled: false, child: Text(name)),
                  const PopupMenuDivider(),
                  const PopupMenuItem<String>(
                    value: 'logout',
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(Icons.logout),
                      title: Text('Se déconnecter'),
                    ),
                  ),
                ],
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.xs),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircleAvatar(
                        radius: 16,
                        backgroundColor: AppColors.primarySoft,
                        child: Text(
                          name.isEmpty ? '?' : name.characters.first.toUpperCase(),
                          style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700),
                        ),
                      ),
                      if (!showMenu) ...[
                        const SizedBox(width: AppSpacing.sm),
                        Text(name, style: Theme.of(context).textTheme.bodyMedium),
                      ],
                      const Icon(Icons.expand_more, color: AppColors.textSecondary),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


/// Organisateur ouvert ; changer d'organisateur garde la rubrique (Équipe, Événements…).
class _OrganizerSwitcher extends ConsumerWidget {
  const _OrganizerSwitcher({required this.location, required this.organizerId});

  final String location;
  final String organizerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final organizers = ref.watch(myOrganizersProvider).value ?? const <OrganizerBusiness>[];
    final current = organizers.where((o) => o.id == organizerId).firstOrNull;
    final text = Theme.of(context).textTheme;

    return PopupMenuButton<String>(
      tooltip: 'Changer d’organisateur',
      position: PopupMenuPosition.under,
      onSelected: context.go,
      itemBuilder: (_) => [
        for (final organizer in organizers)
          PopupMenuItem<String>(
            value: Routes.switchOrganizer(location, organizer.id),
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(organizer.id == organizerId ? Icons.check : Icons.groups_outlined),
              title: Text(organizer.name),
              subtitle: organizer.myRole == null ? null : Text(organizer.myRole!.label),
            ),
          ),
        const PopupMenuDivider(),
        const PopupMenuItem<String>(value: Routes.organizersList, child: Text('Tous mes organisateurs')),
        const PopupMenuItem<String>(value: Routes.organizerNew, child: Text('Créer un organisateur')),
      ],
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xs),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.groups_outlined, color: AppColors.primary),
            const SizedBox(width: AppSpacing.sm),
            Flexible(
              child: Text(
                current?.name ?? 'Organisateur',
                overflow: TextOverflow.ellipsis,
                style: text.titleSmall?.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
            const Icon(Icons.expand_more, color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }
}