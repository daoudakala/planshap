import 'package:flutter/material.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_ui/planshap_ui.dart';

const weekdayLabels = ['Lundi', 'Mardi', 'Mercredi', 'Jeudi', 'Vendredi', 'Samedi', 'Dimanche'];

/// Jour courant à Abidjan (UTC), 0 = lundi — indépendant du fuseau du téléphone.
int abidjanWeekday(DateTime now) => now.toUtc().weekday - 1;

/// 540 → « 9h » ; 570 → « 9h30 » ; 0 → « 00h ».
String formatClock(int minutes) {
  final h = (minutes ~/ 60) % 24;
  final m = minutes % 60;
  final hours = h == 0 ? '00' : '$h';
  return m == 0 ? '${hours}h' : '${hours}h${m.toString().padLeft(2, '0')}';
}

String slotLabel(OpeningSlot slot) =>
    slot.isAllDay ? '24h/24' : '${formatClock(slot.opensMinutes)} – ${formatClock(slot.closesMinutes)}';

String dayHoursLabel(SpaceDetail space, int dayOfWeek) {
  final slots = space.slotsFor(dayOfWeek);
  return slots.isEmpty ? 'Fermé' : slots.map(slotLabel).join(' · ');
}

/// Horaires d'un lieu : résumé du backend + aujourd'hui, semaine dépliable.
class OpeningHoursSection extends StatelessWidget {
  const OpeningHoursSection({super.key, required this.space, this.now});

  final SpaceDetail space;

  /// Injectable pour les tests.
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final summary = space.openingSummary;
    if (space.openingHours.isEmpty) {
      return summary == null ? const SizedBox.shrink() : DetailInfoRow(icon: Icons.schedule, title: summary);
    }

    final today = abidjanWeekday(now ?? DateTime.now());
    final text = Theme.of(context).textTheme;
    final todayLabel = "Aujourd'hui : ${dayHoursLabel(space, today)}";

    return Theme(
      data: Theme.of(context).copyWith(dividerColor: AppColors.divider),
      child: ExpansionTile(
        tilePadding: EdgeInsets.zero,
        childrenPadding: const EdgeInsets.only(bottom: AppSpacing.sm),
        shape: const Border(),
        collapsedShape: const Border(),
        leading: const Icon(Icons.schedule, color: AppColors.primary),
        title: Text(summary ?? todayLabel, style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
        subtitle: summary == null
            ? null
            : Text(todayLabel, style: text.bodySmall?.copyWith(color: AppColors.textSecondary)),
        children: [
          for (var day = 0; day < 7; day++)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      weekdayLabels[day],
                      style: day == today
                          ? text.bodyMedium?.copyWith(fontWeight: FontWeight.w600, color: AppColors.primary)
                          : text.bodyMedium,
                    ),
                  ),
                  Text(
                    dayHoursLabel(space, day),
                    style: day == today
                        ? text.bodyMedium?.copyWith(fontWeight: FontWeight.w600, color: AppColors.primary)
                        : text.bodyMedium?.copyWith(color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
