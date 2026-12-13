import 'package:freezed_annotation/freezed_annotation.dart';

import '../../json_helpers.dart';
// Sans `show` : le code généré utilise ces modèles et leurs enums
import '../finance/models.dart';
import '../reviews/models.dart';
import '../spaces/models.dart';
import '../users/models.dart';

part 'models.freezed.dart';
part 'models.g.dart';

/// RankedItem : une ligne d'un classement de la vue d'ensemble.
///
/// `value` / `secondary` selon le classement : catégories (vues, nombre de lieux), lieux (vues),
/// événements (commandes payées, chiffre d'affaires), recherches (nombre ; `id` absent).
@freezed
abstract class RankedItem with _$RankedItem {
  const factory RankedItem({
    String? id,
    required String label,
    @Default(0) int value,
    int? secondary,
  }) = _RankedItem;

  factory RankedItem.fromJson(Map<String, dynamic> json) => _$RankedItemFromJson(json);
}

/// AdminDailyPoint : un jour de la période (heure d'Abidjan), jours vides inclus.
///
/// `day` vient d'une date sans heure : lire ses champs year / month / day, jamais le convertir de fuseau.
@freezed
abstract class AdminDailyPoint with _$AdminDailyPoint {
  const factory AdminDailyPoint({
    required DateTime day,
    @Default(0) int signups,
    @Default(0) int ticketsSold,

    /// Ventes brutes (FCFA).
    @Default(0) int revenue,
  }) = _AdminDailyPoint;

  factory AdminDailyPoint.fromJson(Map<String, dynamic> json) => _$AdminDailyPointFromJson(json);
}

/// AdminOverviewOut : vue d'ensemble de la plateforme (/admin/stats/overview).
@freezed
abstract class AdminOverview with _$AdminOverview {
  const factory AdminOverview({
    required int periodDays,

    // Plateforme (totaux actuels, sauf nouveaux et actifs : sur la période)
    @Default(0) int usersTotal,
    @Default(0) int usersNew,
    @Default(0) int usersActive,
    @Default(0) int organizersTotal,

    /// Organisateurs actifs autorisés à vendre (niveau 4).
    @Default(0) int organizersSelling,
    @Default(0) int spacesPublished,
    @Default(0) int eventsUpcoming,
    @Default(0) int citiesCovered,

    // Argent, sur la période (grand livre)
    @Default(0) int ticketsSold,
    @Default(0) int grossSales,

    /// Commissions PLAN SHAP, nettes des commissions rendues aux remboursements.
    @Default(0) int commissions,
    @Default(0) int successfulPayments,

    /// Montant des retraits effectués sur la période (FCFA).
    @Default(0) int withdrawalsCompleted,

    /// Nombre de retraits en attente ou en traitement (à l'instant).
    @Default(0) int withdrawalsPending,

    @Default(<RankedItem>[]) List<RankedItem> topCategories,
    @Default(<RankedItem>[]) List<RankedItem> topSpaces,
    @Default(<RankedItem>[]) List<RankedItem> topEvents,
    @Default(<RankedItem>[]) List<RankedItem> popularSearches,
    @Default(<AdminDailyPoint>[]) List<AdminDailyPoint> daily,
  }) = _AdminOverview;

  factory AdminOverview.fromJson(Map<String, dynamic> json) => _$AdminOverviewFromJson(json);
}

/// Travail en attente de l'équipe : totaux des files admin (lus avec limit=1).
class AdminQueues {
  const AdminQueues({
    this.eventsToReview = 0,
    this.spacesToReview = 0,
    this.openReports = 0,
    this.payoutMethodsToVerify = 0,
    this.pendingWithdrawals = 0,
    this.refundsRequired = 0,
  });

  /// Événements en attente de validation.
  final int eventsToReview;

  /// Lieux en attente de validation.
  final int spacesToReview;

  /// Signalements d'avis ouverts.
  final int openReports;

  /// Moyens de retrait en attente de vérification.
  final int payoutMethodsToVerify;

  /// Retraits en attente (pas encore pris en charge).
  final int pendingWithdrawals;

  /// Paiements tardifs reçus sans place : acheteurs à rembourser.
  final int refundsRequired;

  int get total =>
      eventsToReview + spacesToReview + openReports + payoutMethodsToVerify + pendingWithdrawals + refundsRequired;

  @override
  bool operator ==(Object other) =>
      other is AdminQueues &&
      other.eventsToReview == eventsToReview &&
      other.spacesToReview == spacesToReview &&
      other.openReports == openReports &&
      other.payoutMethodsToVerify == payoutMethodsToVerify &&
      other.pendingWithdrawals == pendingWithdrawals &&
      other.refundsRequired == refundsRequired;

  @override
  int get hashCode => Object.hash(
    eventsToReview,
    spacesToReview,
    openReports,
    payoutMethodsToVerify,
    pendingWithdrawals,
    refundsRequired,
  );
}

/// SpaceManagerOut : membre de l'équipe d'un lieu (propriétaires d'abord, puis par ancienneté).
@freezed
abstract class SpaceManagerItem with _$SpaceManagerItem {
  const factory SpaceManagerItem({
    required String userId,
    required String fullName,
    required String phone,
    String? email,
    @JsonKey(unknownEnumValue: UserStatus.unknown) required UserStatus userStatus,
    @JsonKey(unknownEnumValue: SpaceManagerRole.unknown) required SpaceManagerRole role,
    required DateTime createdAt,
  }) = _SpaceManagerItem;

  factory SpaceManagerItem.fromJson(Map<String, dynamic> json) => _$SpaceManagerItemFromJson(json);
}

// ---------------------------------------------------------------------------
// Finance (administration)
// ---------------------------------------------------------------------------

/// Coordonnées complètes du bénéficiaire, copiées dans le retrait à la demande (réservées à l'admin).
@freezed
abstract class PayoutDetails with _$PayoutDetails {
  const PayoutDetails._();

  const factory PayoutDetails({
    String? type,
    String? providerName,
    String? accountHolder,
    String? phone,
    String? accountNumber,
    @JsonKey(name: 'masked') String? masked,
  }) = _PayoutDetails;

  factory PayoutDetails.fromJson(Map<String, dynamic> json) => _$PayoutDetailsFromJson(json);

  /// Numéro Mobile Money ou RIB / IBAN.
  String? get destination => phone ?? accountNumber;
}

/// WithdrawalAdminOut (hérite de WithdrawalOut → withdrawal).
@freezed
abstract class WithdrawalAdmin with _$WithdrawalAdmin {
  const WithdrawalAdmin._();

  const factory WithdrawalAdmin({
    @JsonKey(readValue: readSelf, includeToJson: false) required Withdrawal withdrawal,
    required String organizerId,
    @Default('') String organizerName,
    @Default(PayoutDetails()) PayoutDetails payoutDetails,
    @Default('') String requestedByName,
  }) = _WithdrawalAdmin;

  factory WithdrawalAdmin.fromJson(Map<String, dynamic> json) => _$WithdrawalAdminFromJson(json);

  String get id => withdrawal.id;
}

/// PayoutMethodAdminOut (hérite de PayoutMethodOut → method) : coordonnées complètes.
@freezed
abstract class PayoutMethodAdmin with _$PayoutMethodAdmin {
  const PayoutMethodAdmin._();

  const factory PayoutMethodAdmin({
    @JsonKey(readValue: readSelf, includeToJson: false) required PayoutMethod method,
    required String organizerId,
    @Default('') String organizerName,
    String? phone,
    String? accountNumber,
  }) = _PayoutMethodAdmin;

  factory PayoutMethodAdmin.fromJson(Map<String, dynamic> json) => _$PayoutMethodAdminFromJson(json);

  String get id => method.id;
  String? get destination => phone ?? accountNumber;
}

/// Portée d'une règle de commission (la plus spécifique s'applique : événement > organisateur > globale).
@JsonEnum(valueField: 'wire')
enum CommissionScope {
  global('global', 'Globale'),
  organizer('organizer', 'Organisateur'),
  event('event', 'Événement'),
  unknown('unknown', 'Inconnue');

  const CommissionScope(this.wire, this.label);
  final String wire;
  final String label;
}

/// CommissionRuleOut. `percent` : décimal transmis en texte (« 5.00 »).
@freezed
abstract class CommissionRule with _$CommissionRule {
  const CommissionRule._();

  const factory CommissionRule({
    required String id,
    @JsonKey(unknownEnumValue: CommissionScope.unknown) required CommissionScope scope,
    String? organizerId,
    String? eventId,
    @JsonKey(fromJson: _decimalText) required String percent,
    @Default(0) int fixedPerTicket,
    DateTime? validFrom,
    DateTime? validUntil,
    @Default(true) bool isActive,
    String? label,
    required DateTime createdAt,
    String? organizerName,
    String? eventTitle,
  }) = _CommissionRule;

  factory CommissionRule.fromJson(Map<String, dynamic> json) => _$CommissionRuleFromJson(json);

  /// « 5 % », « 7,5 % + 100 FCFA / billet » (sans le formatage du montant, fait par l'app).
  String get percentLabel {
    final value = double.tryParse(percent) ?? 0;
    final text = value == value.roundToDouble() ? value.toStringAsFixed(0) : value.toString();
    return '${text.replaceAll('.', ',')} %';
  }
}

String _decimalText(Object? value) => value?.toString() ?? '0';

/// Corps de POST /admin/finance/commission-rules (au plus une cible : organisateur OU événement).
class CommissionRuleInput {
  const CommissionRuleInput({
    required this.percent,
    this.fixedPerTicket = 0,
    this.organizerId,
    this.eventId,
    this.validFrom,
    this.validUntil,
    this.label,
  });

  /// 0 à 50 (virgule acceptée).
  final String percent;
  final int fixedPerTicket;
  final String? organizerId;
  final String? eventId;
  final DateTime? validFrom;
  final DateTime? validUntil;
  final String? label;

  Map<String, Object?> toJson() {
    final text = label?.trim();
    return {
      'percent': percent.trim().replaceAll(',', '.'),
      'fixed_per_ticket': fixedPerTicket,
      'organizer_id': organizerId,
      'event_id': eventId,
      'valid_from': validFrom?.toUtc().toIso8601String(),
      'valid_until': validUntil?.toUtc().toIso8601String(),
      'label': text == null || text.isEmpty ? null : text,
    };
  }
}

/// RefundOut.
@freezed
abstract class RefundResult with _$RefundResult {
  const factory RefundResult({
    required String orderId,
    required String orderReference,
    @Default(0) int refundedAmount,
    @Default(0) int ticketsRefunded,

    /// « MANUEL » pour un remboursement fait hors plateforme.
    String? providerReference,
  }) = _RefundResult;

  factory RefundResult.fromJson(Map<String, dynamic> json) => _$RefundResultFromJson(json);
}

/// EventRefundOut : `failures` = références des commandes à reprendre une par une.
@freezed
abstract class EventRefundResult with _$EventRefundResult {
  const factory EventRefundResult({
    required String eventId,
    @Default(0) int ordersRefunded,
    @Default(0) int totalRefunded,
    @Default(<String>[]) List<String> failures,
  }) = _EventRefundResult;

  factory EventRefundResult.fromJson(Map<String, dynamic> json) => _$EventRefundResultFromJson(json);
}

// ---------------------------------------------------------------------------
// Modération des avis
// ---------------------------------------------------------------------------

/// core/enums.ReviewStatus (avis masqué : exclu de la note du lieu).
@JsonEnum(valueField: 'wire')
enum ReviewModerationStatus {
  published('published', 'Publié'),
  hidden('hidden', 'Masqué'),
  unknown('unknown', 'Inconnu');

  const ReviewModerationStatus(this.wire, this.label);
  final String wire;
  final String label;
}

/// core/enums.ReportStatus.
@JsonEnum(valueField: 'wire')
enum ReportStatus {
  open('open', 'Ouvert'),
  resolved('resolved', 'Avis masqué'),
  dismissed('dismissed', 'Rejeté'),
  unknown('unknown', 'Inconnu');

  const ReportStatus(this.wire, this.label);
  final String wire;
  final String label;
}

/// Décision sur un signalement (ReportResolve.decision).
enum ReportDecision {
  /// Masque l'avis et clôt tous ses signalements ouverts.
  hideReview('hide_review'),

  /// Rejette ce signalement (l'avis reste ou redevient visible sous le seuil).
  dismiss('dismiss');

  const ReportDecision(this.wire);
  final String wire;
}

/// ReviewAdminOut (hérite de ReviewOut → review).
@freezed
abstract class ReviewAdmin with _$ReviewAdmin {
  const ReviewAdmin._();

  const factory ReviewAdmin({
    @JsonKey(readValue: readSelf, includeToJson: false) required Review review,
    required String spaceId,
    @Default('') String spaceName,
    String? spaceSlug,
    @JsonKey(unknownEnumValue: ReviewModerationStatus.unknown) required ReviewModerationStatus status,
    @Default(0) int openReportCount,
    String? hiddenReason,
    DateTime? hiddenAt,
  }) = _ReviewAdmin;

  factory ReviewAdmin.fromJson(Map<String, dynamic> json) => _$ReviewAdminFromJson(json);

  String get id => review.id;
}

/// ReportAdminOut : un signalement et l'avis visé.
@freezed
abstract class ReviewReportAdmin with _$ReviewReportAdmin {
  const ReviewReportAdmin._();

  const factory ReviewReportAdmin({
    required String id,

    /// Valeur brute (spam, offensive, fake, other) : voir `reportReason`.
    required String reason,
    String? comment,
    @JsonKey(unknownEnumValue: ReportStatus.unknown) required ReportStatus status,
    String? reporterId,
    required DateTime createdAt,
    DateTime? resolvedAt,
    required ReviewAdmin review,
  }) = _ReviewReportAdmin;

  factory ReviewReportAdmin.fromJson(Map<String, dynamic> json) => _$ReviewReportAdminFromJson(json);

  /// Motif connu, sinon null (motif ajouté côté serveur après cette version).
  ReportReason? get reportReason => ReportReason.values.where((r) => r.wire == reason).firstOrNull;
}

// ---------------------------------------------------------------------------
// Comptes (administration)
// ---------------------------------------------------------------------------

/// UserAdminOut (hérite de UserOut → user) : vue admin d'un compte.
@freezed
abstract class UserAdmin with _$UserAdmin {
  const UserAdmin._();

  const factory UserAdmin({
    @JsonKey(readValue: readSelf, includeToJson: false) required User user,
    DateTime? lastLoginAt,
    required DateTime updatedAt,
    @Default(false) bool hasPassword,
    @Default(false) bool googleLinked,
  }) = _UserAdmin;

  factory UserAdmin.fromJson(Map<String, dynamic> json) => _$UserAdminFromJson(json);

  String get id => user.id;

  /// Compte d'administration (admin ou super-administrateur).
  bool get isAdministrator => user.roles.isAdmin;
}