import 'package:flutter/material.dart';
import 'package:planshap_ui/planshap_ui.dart';

import 'formatting.dart';

// ---------------------------------------------------------------------------
// Dates et heures d'Abidjan (UTC) saisies séparément (fonctions pures, testées)
// ---------------------------------------------------------------------------

/// Nouveau jour, même heure (UTC = heure d'Abidjan).
DateTime withDate(DateTime current, DateTime day) {
  final time = current.toUtc();
  return DateTime.utc(day.year, day.month, day.day, time.hour, time.minute);
}

/// Même jour, nouvelle heure.
DateTime withTime(DateTime current, int hour, int minute) {
  final date = current.toUtc();
  return DateTime.utc(date.year, date.month, date.day, hour, minute);
}

/// Date et heure d'Abidjan, choisies séparément (calendrier puis horloge 24 h).
class DateTimeField extends StatelessWidget {
  const DateTimeField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.errorText,
    this.enabled = true,
  });

  final String label;
  final DateTime value;
  final ValueChanged<DateTime> onChanged;
  final String? errorText;
  final bool enabled;

  Future<void> _pickDate(BuildContext context) async {
    final now = DateTime.now();
    final first = DateTime(now.year - 1);
    final last = DateTime(now.year + 2, 12, 31);
    final current = value.toUtc();
    var initial = DateTime(current.year, current.month, current.day);
    if (initial.isBefore(first)) initial = first;
    if (initial.isAfter(last)) initial = last;
    final picked = await showDatePicker(context: context, initialDate: initial, firstDate: first, lastDate: last);
    if (picked != null) onChanged(withDate(value, picked));
  }

  Future<void> _pickTime(BuildContext context) async {
    final current = value.toUtc();
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: current.hour, minute: current.minute),
      builder: (context, child) =>
          MediaQuery(data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true), child: child!),
    );
    if (picked != null) onChanged(withTime(value, picked.hour, picked.minute));
  }

  @override
  Widget build(BuildContext context) => InputDecorator(
    decoration: InputDecoration(labelText: label, errorText: errorText, enabled: enabled),
    child: Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.xs,
      children: [
        OutlinedButton.icon(
          onPressed: enabled ? () => _pickDate(context) : null,
          icon: const Icon(Icons.calendar_today_outlined, size: 18),
          label: Text(formatDate(value)),
        ),
        OutlinedButton.icon(
          onPressed: enabled ? () => _pickTime(context) : null,
          icon: const Icon(Icons.schedule, size: 18),
          label: Text(formatHour(value)),
        ),
      ],
    ),
  );
}