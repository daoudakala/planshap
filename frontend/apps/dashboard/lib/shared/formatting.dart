import 'package:intl/intl.dart';

/// Mise en forme française des dates du dashboard.
///
/// Abidjan = UTC+0 toute l'année : on formate depuis l'UTC, jamais depuis le fuseau
/// de l'ordinateur (un gestionnaire en voyage voit l'heure locale de l'annonce).
/// Prérequis : initializeDateFormatting('fr') dans main().

DateTime _abidjan(DateTime value) => value.toUtc();

/// 20:00 → « 20 h » ; 20:30 → « 20 h 30 ».
String formatHour(DateTime value) {
  final date = _abidjan(value);
  return date.minute == 0 ? '${date.hour} h' : '${date.hour} h ${date.minute.toString().padLeft(2, '0')}';
}

/// « 14 déc. 2026 »
String formatDate(DateTime value) => DateFormat('d MMM y', 'fr').format(_abidjan(value));

/// « 14 déc. 2026 · 20 h »
String formatDateTime(DateTime value) => '${formatDate(value)} · ${formatHour(value)}';

/// Période d'une annonce :
/// - « 14 déc. 2026 · 18 h – 23 h » (même jour) ;
/// - « 14 déc. 2026 · 20 h → 15 déc. 2026 · 2 h » (sur plusieurs jours).
String formatPeriod(DateTime start, DateTime? end) {
  if (end == null) return formatDateTime(start);
  final from = _abidjan(start);
  final to = _abidjan(end);
  final sameDay = from.year == to.year && from.month == to.month && from.day == to.day;
  return sameDay ? '${formatDateTime(start)} – ${formatHour(end)}' : '${formatDateTime(start)} → ${formatDateTime(end)}';
}

/// « 12 500 FCFA » (montants entiers ; 0 → « 0 FCFA », « Gratuit » se décide à l'affichage).
String fcfa(int amount) => '${NumberFormat.decimalPattern('fr').format(amount)} FCFA';