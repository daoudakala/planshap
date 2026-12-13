import 'package:freezed_annotation/freezed_annotation.dart';

import '../events/models.dart' show EventStatus;
import '../finance/models.dart';

part 'models.freezed.dart';
part 'models.g.dart';

/// Périodes proposées par les écrans de statistiques (le backend accepte 1 à 365 jours).
const statsPeriods = [7, 30, 90, 365];

/// Période par défaut.
const defaultStatsDays = 30;

/// DailyPoint : un jour de la période (heure d'Abidjan), jours vides inclus.
///
/// `day` vient d'une date sans heure (« 2026-12-11 ») : lire ses champs year / month / day,
/// jamais le convertir de fuseau.
@freezed
abstract class DailyPoint with _$DailyPoint {
  const factory DailyPoint({
    required DateTime day,
    @Default(0) int views,
    @Default(0) int visitors,
    @Default(0) int ticketsSold,

    /// Ventes brutes (FCFA).
    @Default(0) int revenue,
  }) = _DailyPoint;

  factory DailyPoint.fromJson(Map<String, dynamic> json) =>
      _$DailyPointFromJson(json);
}

/// TicketTypeSales : ventes d'une catégorie de billets (depuis le début).
@freezed
abstract class TicketTypeSales with _$TicketTypeSales {
  const factory TicketTypeSales({
    required String ticketTypeId,
    required String name,
    required int price,
    required int quantity,
    @Default(0) int sold,
    @Default(0) int revenue,

    /// % de la quantité de la catégorie.
    @Default(0) double fillRate,
  }) = _TicketTypeSales;

  factory TicketTypeSales.fromJson(Map<String, dynamic> json) =>
      _$TicketTypeSalesFromJson(json);
}

/// EventStatsOut : statistiques d'un événement.
@freezed
abstract class EventStats with _$EventStats {
  const factory EventStats({
    required String eventId,
    required String title,
    @JsonKey(unknownEnumValue: EventStatus.unknown) required EventStatus status,
    required int periodDays,

    // Sur la période
    @Default(0) int views,
    @Default(0) int visitors,
    @Default(0) int paidOrders,
    @Default(0) int ticketsSold,
    @Default(0) int revenue,

    /// Commandes payées / visiteurs, en % (null sans visiteur).
    double? conversionRate,

    // Depuis le début
    @Default(0) int totalTicketsSold,
    @Default(0) int totalRevenue,
    int? capacity,
    @Default(<TicketTypeSales>[]) List<TicketTypeSales> byTicketType,
    @Default(<DailyPoint>[]) List<DailyPoint> daily,
  }) = _EventStats;

  factory EventStats.fromJson(Map<String, dynamic> json) =>
      _$EventStatsFromJson(json);
}

/// SpaceStatsOut : statistiques d'un lieu.
@freezed
abstract class SpaceStats with _$SpaceStats {
  const factory SpaceStats({
    required String spaceId,
    required String name,
    required int periodDays,
    @Default(0) int views,
    @Default(0) int visitors,

    /// Total actuel.
    @Default(0) int favorites,
    @Default(0) double ratingAvg,
    @Default(0) int ratingCount,

    /// Sur la période.
    @Default(0) int newReviews,
    @Default(0) int announcementViews,
    @Default(<DailyPoint>[]) List<DailyPoint> daily,
  }) = _SpaceStats;

  factory SpaceStats.fromJson(Map<String, dynamic> json) =>
      _$SpaceStatsFromJson(json);
}

/// UpcomingEventStat : un des prochains événements du tableau de bord.
@freezed
abstract class UpcomingEventStat with _$UpcomingEventStat {
  const UpcomingEventStat._();

  const factory UpcomingEventStat({
    required String id,
    required String title,
    required DateTime startsAt,
    @JsonKey(unknownEnumValue: EventStatus.unknown) required EventStatus status,
    @Default(0) int ticketsSold,
    int? capacity,
  }) = _UpcomingEventStat;

  factory UpcomingEventStat.fromJson(Map<String, dynamic> json) =>
      _$UpcomingEventStatFromJson(json);

  /// Remplissage 0–1 (null sans jauge).
  double? get fillRatio {
    final total = capacity;
    if (total == null || total <= 0) return null;
    final ratio = ticketsSold / total;
    return ratio > 1 ? 1 : ratio;
  }
}

/// OrganizerDashboardOut : vue principale de l'organisateur.
@freezed
abstract class OrganizerDashboard with _$OrganizerDashboard {
  const factory OrganizerDashboard({
    required String organizerId,
    required int periodDays,
    @Default(0) int activeEvents,
    @Default(<UpcomingEventStat>[]) List<UpcomingEventStat> upcomingEvents,

    /// Depuis le début.
    @Default(0) int totalTicketsSold,

    // Sur la période
    @Default(0) int views,
    @Default(0) int visitors,
    @Default(0) int paidOrders,
    @Default(0) int ticketsSold,
    @Default(0) int revenue,
    double? conversionRate,
    required FinanceBalance balance,
    @Default(<DailyPoint>[]) List<DailyPoint> daily,
  }) = _OrganizerDashboard;

  factory OrganizerDashboard.fromJson(Map<String, dynamic> json) =>
      _$OrganizerDashboardFromJson(json);
}
