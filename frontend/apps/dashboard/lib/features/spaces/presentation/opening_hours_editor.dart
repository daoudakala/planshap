import 'package:flutter/material.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_ui/planshap_ui.dart';

import '../application/space_editor.dart';

const weekdayLabels = ['Lundi', 'Mardi', 'Mercredi', 'Jeudi', 'Vendredi', 'Samedi', 'Dimanche'];

/// 540 → « 09:00 ».
String _display(int minutes) =>
    '${((minutes ~/ 60) % 24).toString().padLeft(2, '0')}:${(minutes % 60).toString().padLeft(2, '0')}';

enum _DayAction { addSlot, allDay, closed, copyToAll }

/// Horaires d'ouverture : créneaux par jour, 24h/24, fermé, copie sur la semaine.
/// Une fermeture avant l'ouverture signifie « le lendemain » (soirée jusqu'à 2 h).
class OpeningHoursEditor extends StatelessWidget {
  const OpeningHoursEditor({super.key, required this.hours, required this.onChanged});

  final WeekHours hours;
  final ValueChanged<WeekHours> onChanged;

  Future<int?> _pickTime(BuildContext context, int minutes) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: (minutes ~/ 60) % 24, minute: minutes % 60),
      builder: (context, child) =>
          MediaQuery(data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true), child: child!),
    );
    return picked == null ? null : picked.hour * 60 + picked.minute;
  }

  void _onAction(int day, _DayAction action) => onChanged(switch (action) {
    _DayAction.addSlot => hours.addSlot(day),
    _DayAction.allDay => hours.allDay(day),
    _DayAction.closed => hours.close(day),
    _DayAction.copyToAll => hours.copyToAllDays(day),
  });

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      children: [
        for (var day = 0; day < 7; day++)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 110,
                  child: Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.sm),
                    child: Text(weekdayLabels[day], style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                  ),
                ),
                Expanded(
                  child: _DaySlots(day: day, hours: hours, onChanged: onChanged, pickTime: _pickTime),
                ),
                PopupMenuButton<_DayAction>(
                  tooltip: 'Options du ${weekdayLabels[day].toLowerCase()}',
                  onSelected: (action) => _onAction(day, action),
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: _DayAction.addSlot, child: Text('Ajouter un créneau')),
                    PopupMenuItem(value: _DayAction.allDay, child: Text('Ouvert 24h/24')),
                    PopupMenuItem(value: _DayAction.closed, child: Text('Fermé')),
                    PopupMenuDivider(),
                    PopupMenuItem(value: _DayAction.copyToAll, child: Text('Appliquer à toute la semaine')),
                  ],
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _DaySlots extends StatelessWidget {
  const _DaySlots({required this.day, required this.hours, required this.onChanged, required this.pickTime});

  final int day;
  final WeekHours hours;
  final ValueChanged<WeekHours> onChanged;
  final Future<int?> Function(BuildContext context, int minutes) pickTime;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final muted = text.bodyMedium?.copyWith(color: AppColors.textSecondary);

    if (hours.isClosed(day)) {
      return Padding(
        padding: const EdgeInsets.only(top: AppSpacing.sm),
        child: Text('Fermé', style: muted),
      );
    }
    if (hours.isAllDay(day)) {
      return Padding(
        padding: const EdgeInsets.only(top: AppSpacing.sm),
        child: Text('Ouvert 24h/24', style: text.bodyMedium),
      );
    }

    final slots = hours.day(day);
    return Wrap(
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.xs,
      children: [
        for (var i = 0; i < slots.length; i++)
          _SlotChip(
            slot: slots[i],
            onOpens: () async {
              final value = await pickTime(context, slots[i].opensMinutes);
              if (value != null) onChanged(hours.updateSlot(day, i, opens: value));
            },
            onCloses: () async {
              final value = await pickTime(context, slots[i].closesMinutes);
              if (value != null) onChanged(hours.updateSlot(day, i, closes: value));
            },
            onRemove: () => onChanged(hours.removeSlot(day, i)),
          ),
      ],
    );
  }
}

class _SlotChip extends StatelessWidget {
  const _SlotChip({required this.slot, required this.onOpens, required this.onCloses, required this.onRemove});

  final OpeningSlot slot;
  final VoidCallback onOpens;
  final VoidCallback onCloses;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.divider),
        borderRadius: AppRadius.mdAll,
      ),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextButton(onPressed: onOpens, child: Text(_display(slot.opensMinutes))),
          const Text('–'),
          TextButton(onPressed: onCloses, child: Text(_display(slot.closesMinutes))),
          if (slot.endsNextDay) Text('(lendemain)', style: text.bodySmall?.copyWith(color: AppColors.textSecondary)),
          IconButton(tooltip: 'Retirer ce créneau', icon: const Icon(Icons.close, size: 18), onPressed: onRemove),
        ],
      ),
    );
  }
}
