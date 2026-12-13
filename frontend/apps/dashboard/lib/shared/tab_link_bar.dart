import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:planshap_ui/planshap_ui.dart';

/// Onglet dont la page a sa propre adresse.
typedef TabLink = ({String label, IconData icon, String location});

/// Barre d'onglets-liens sous un en-tête (événement, finance) : l'onglet ouvert est souligné.
class TabLinkBar extends StatelessWidget {
  const TabLinkBar({super.key, required this.tabs, required this.current});

  final List<TabLink> tabs;

  /// Index de l'onglet ouvert.
  final int current;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Row(
            children: [
              for (final (index, tab) in tabs.indexed)
                InkWell(
                  onTap: index == current ? null : () => context.go(tab.location),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          color: index == current ? AppColors.primary : Colors.transparent,
                          width: 2,
                        ),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          tab.icon,
                          size: 18,
                          color: index == current ? AppColors.primary : AppColors.textSecondary,
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Text(
                          tab.label,
                          style: text.labelLarge?.copyWith(
                            color: index == current ? AppColors.primary : AppColors.textSecondary,
                            fontWeight: index == current ? FontWeight.w700 : FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
        const Divider(height: 1, color: AppColors.divider),
        const SizedBox(height: AppSpacing.md),
      ],
    );
  }
}