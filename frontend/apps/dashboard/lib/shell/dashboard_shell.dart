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
  const NavItem({required this.label, required this.icon, required this.path});

  final String label;
  final IconData icon;
  final String path;

  bool isSelected(String location) => location == path || location.startsWith('$path/');
}

class NavSection {
  const NavSection({required this.title, required this.items});

  final String title;
  final List<NavItem> items;
}

/// Sections visibles selon les droits du compte (fonction pure, testée).
List<NavSection> navSectionsFor(DashboardAccess access) => [
  if (access.spaces)
    const NavSection(
      title: 'Établissement',
      items: [
        NavItem(label: 'Mes lieux', icon: Icons.storefront_outlined, path: Routes.spaces),
        NavItem(label: 'Annonces', icon: Icons.campaign_outlined, path: Routes.announcements),
      ],
    ),
  if (access.organizer)
    const NavSection(
      title: 'Organisateur',
      items: [NavItem(label: 'Mes organisateurs', icon: Icons.groups_outlined, path: Routes.organizers)],
    ),
];

/// Cadre de l'espace pro : barre latérale (ou rail, ou tiroir), en-tête, page.
class DashboardShell extends ConsumerWidget {
  const DashboardShell({super.key, required this.location, required this.child});

  final String location;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sections = navSectionsFor(ref.watch(sessionProvider.select(DashboardAccess.of)));
    final width = MediaQuery.sizeOf(context).width;
    final wide = width >= DashboardBreakpoints.wide;
    final medium = width >= DashboardBreakpoints.medium;

    void open(String path) {
      if (!medium) Navigator.of(context).maybePop(); // ferme le tiroir
      context.go(path);
    }

    final navigation = _Sidebar(sections: sections, location: location, extended: wide || !medium, onOpen: open);

    return Scaffold(
      drawer: medium
          ? null
          : Drawer(
              width: DashboardBreakpoints.sidebarWidth,
              child: SafeArea(child: navigation),
            ),
      body: Row(
        children: [
          if (medium)
            SizedBox(
              width: wide ? DashboardBreakpoints.sidebarWidth : DashboardBreakpoints.railWidth,
              child: navigation,
            ),
          if (medium) const VerticalDivider(width: 1, thickness: 1, color: AppColors.divider),
          Expanded(
            child: Column(
              children: [
                _TopBar(showMenu: !medium),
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
              _NavTile(
                item: item,
                selected: item.isSelected(location),
                extended: extended,
                onTap: () => onOpen(item.path),
              ),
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

/// En-tête : menu (petit écran) et compte. Le sélecteur d'organisateur arrive au lot 4.
class _TopBar extends ConsumerWidget {
  const _TopBar({required this.showMenu});

  final bool showMenu;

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
              const Spacer(),
              PopupMenuButton<String>(
                tooltip: 'Mon compte',
                position: PopupMenuPosition.under,
                onSelected: (value) {
                  if (value == 'logout') {
                    ref.read(sessionProvider.notifier).logout();
                  }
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
