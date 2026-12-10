import 'package:intl/intl.dart';

/// Mise en forme française des dates et distances.
///
/// Abidjan = UTC+0 toute l'année : on formate depuis l'UTC, jamais depuis le fuseau
/// du téléphone (un visiteur en voyage voit l'heure locale de l'événement).
/// Prérequis : initializeDateFormatting('fr') dans main().

DateTime _abidjan(DateTime value) => value.toUtc();

String _capitalize(String value) => value.isEmpty ? value : '${value[0].toUpperCase()}${value.substring(1)}';

/// « 1er » pour le premier jour du mois (usage français).
String _dayNumber(DateTime date) => date.day == 1 ? '1er' : '${date.day}';

String _month(DateTime date) => DateFormat('MMM', 'fr').format(date);

/// « 14 déc. »
String formatDayMonth(DateTime value) {
  final date = _abidjan(value);
  return '${_dayNumber(date)} ${_month(date)}';
}

/// « Sam. 14 déc. »
String formatDay(DateTime value) {
  final date = _abidjan(value);
  return '${_capitalize(DateFormat('EEE', 'fr').format(date))} ${_dayNumber(date)} ${_month(date)}';
}

/// 20:00 → « 20 h » ; 20:30 → « 20 h 30 ».
String formatHour(DateTime value) {
  final date = _abidjan(value);
  return date.minute == 0 ? '${date.hour} h' : '${date.hour} h ${date.minute.toString().padLeft(2, '0')}';
}

/// Carte d'événement :
/// - « Sam. 19 déc. · 20 h » (sans fin) ;
/// - « Sam. 19 déc. · 20 h – 2 h » (moins de 24 h, ex. soirée qui finit dans la nuit) ;
/// - « Du 18 au 20 déc. » (plusieurs jours).
String formatEventWhen(DateTime startsAt, DateTime? endsAt) {
  final start = _abidjan(startsAt);
  final day = formatDay(start);
  if (endsAt == null) return '$day · ${formatHour(start)}';

  final end = _abidjan(endsAt);
  if (end.difference(start).inHours < 24) {
    return '$day · ${formatHour(start)} – ${formatHour(end)}';
  }

  final sameMonth = start.year == end.year && start.month == end.month;
  final from = sameMonth ? _dayNumber(start) : formatDayMonth(start);
  return 'Du $from au ${formatDayMonth(end)}';
}

/// Pastille de date sur l'image : « 19 » / « déc. ».
String dayBadge(DateTime value) => '${_abidjan(value).day}';

String monthBadge(DateTime value) => _month(_abidjan(value));

/// Carte d'annonce : « Jusqu'au 31 déc. », ou « À partir du 8 déc. » si elle n'a pas commencé.
String? formatAnnouncementPeriod(DateTime startsAt, DateTime? endsAt, {DateTime? now}) {
  final current = (now ?? DateTime.now()).toUtc();
  if (_abidjan(startsAt).isAfter(current)) {
    return 'À partir du ${formatDayMonth(startsAt)}';
  }
  if (endsAt != null) return "Jusqu'au ${formatDayMonth(endsAt)}";
  return null;
}

/// « à 850 m », « à 2,3 km », « à 12 km » ; null si la distance est inconnue.
String? formatDistance(int? meters) {
  if (meters == null) return null;
  if (meters < 1000) {
    return 'à ${((meters / 10).round() * 10).clamp(10, 990)} m';
  }
  if (meters < 10000) {
    return 'à ${(meters / 1000).toStringAsFixed(1).replaceAll('.', ',')} km';
  }
  return 'à ${(meters / 1000).round()} km';
}
