import 'package:freezed_annotation/freezed_annotation.dart';

part 'models.freezed.dart';
part 'models.g.dart';

// ---------------------------------------------------------------------------
// Enums (core/enums.py)
// ---------------------------------------------------------------------------

/// core/enums.LedgerEntryType : mouvements du grand livre (point de vue de l'organisateur).
@JsonEnum(valueField: 'wire')
enum LedgerEntryType {
  sale('sale', 'Vente'),
  commission('commission', 'Commission PLAN SHAP'),
  paymentFee('payment_fee', 'Frais de paiement'),
  refund('refund', 'Remboursement'),
  commissionRefund('commission_refund', 'Commission rendue'),
  withdrawal('withdrawal', 'Retrait'),
  withdrawalReversal('withdrawal_reversal', 'Retrait restitué'),
  adjustment('adjustment', 'Ajustement'),
  unknown('unknown', 'Autre');

  const LedgerEntryType(this.wire, this.label);
  final String wire;
  final String label;
}

/// core/enums.WithdrawalStatus.
@JsonEnum(valueField: 'wire')
enum WithdrawalStatus {
  pending('pending', 'En attente', 'Demande reçue : l’équipe PLAN SHAP va la traiter.'),
  processing('processing', 'En traitement', 'Transfert en cours vers votre moyen de retrait.'),
  completed('completed', 'Effectué', 'Montant transféré.'),
  failed('failed', 'Échoué', 'Transfert impossible : le montant a été restitué sur votre solde.'),
  cancelled('cancelled', 'Annulé', 'Demande annulée : le montant a été restitué sur votre solde.'),
  unknown('unknown', 'Inconnu', '');

  const WithdrawalStatus(this.wire, this.label, this.description);
  final String wire;
  final String label;
  final String description;

  /// Annulation par le propriétaire (refus invalid_status sinon).
  bool get canCancel => this == pending;

  /// Montant encore bloqué sur le solde.
  bool get isOpen => this == pending || this == processing;
}

/// core/enums.PayoutMethodType.
@JsonEnum(valueField: 'wire')
enum PayoutMethodType {
  mobileMoney('mobile_money', 'Mobile Money'),
  bankTransfer('bank_transfer', 'Virement bancaire'),
  unknown('unknown', 'Autre');

  const PayoutMethodType(this.wire, this.label);
  final String wire;
  final String label;
}

/// core/enums.PayoutMethodStatus.
@JsonEnum(valueField: 'wire')
enum PayoutMethodStatus {
  pendingVerification('pending_verification', 'En attente de vérification'),
  verified('verified', 'Vérifié'),
  disabled('disabled', 'Désactivé'),
  unknown('unknown', 'Inconnu');

  const PayoutMethodStatus(this.wire, this.label);
  final String wire;
  final String label;
}

// ---------------------------------------------------------------------------
// Soldes et historique
// ---------------------------------------------------------------------------

/// BalanceOut : soldes calculés à partir du grand livre (montants FCFA).
@freezed
abstract class FinanceBalance with _$FinanceBalance {
  const factory FinanceBalance({
    @Default(0) int grossSales,

    /// Commission nette des commissions rendues.
    @Default(0) int commission,
    @Default(0) int paymentFees,
    @Default(0) int refunds,

    /// Corrections de l'équipe PLAN SHAP (±).
    @Default(0) int adjustments,

    /// Gains nets avant retraits.
    @Default(0) int netEarned,

    /// Événements à venir ou terminés depuis moins que le délai.
    @Default(0) int pending,
    @Default(0) int available,
    @Default(0) int withdrawn,
    @Default(0) int withdrawalsInProgress,
    @Default('XOF') String currency,
    @Default(0) int fundsHoldHours,
  }) = _FinanceBalance;

  factory FinanceBalance.fromJson(Map<String, dynamic> json) => _$FinanceBalanceFromJson(json);
}

/// EventFinanceOut : bilan d'un événement.
@freezed
abstract class EventFinance with _$EventFinance {
  const factory EventFinance({
    required String eventId,
    required String title,
    required DateTime startsAt,
    required DateTime endsAt,

    /// Billets payants vendus.
    @Default(0) int ticketsSold,
    @Default(0) int grossSales,
    @Default(0) int commission,
    @Default(0) int paymentFees,
    @Default(0) int refunds,
    @Default(0) int net,

    /// Fin de l'événement + délai de blocage.
    required DateTime fundsAvailableAt,
    @Default(false) bool isAvailable,
  }) = _EventFinance;

  factory EventFinance.fromJson(Map<String, dynamic> json) => _$EventFinanceFromJson(json);
}

/// LedgerEntryOut : une écriture du grand livre (montant signé).
@freezed
abstract class LedgerEntryItem with _$LedgerEntryItem {
  const LedgerEntryItem._();

  const factory LedgerEntryItem({
    required String id,
    @JsonKey(unknownEnumValue: LedgerEntryType.unknown) required LedgerEntryType type,
    required int amount,
    required String description,
    String? eventId,
    String? orderId,
    String? withdrawalId,
    required DateTime createdAt,
  }) = _LedgerEntryItem;

  factory LedgerEntryItem.fromJson(Map<String, dynamic> json) => _$LedgerEntryItemFromJson(json);

  bool get isCredit => amount > 0;
}

// ---------------------------------------------------------------------------
// Moyens de retrait
// ---------------------------------------------------------------------------

/// PayoutMethodOut : coordonnées toujours masquées.
@freezed
abstract class PayoutMethod with _$PayoutMethod {
  const PayoutMethod._();

  const factory PayoutMethod({
    required String id,
    @JsonKey(unknownEnumValue: PayoutMethodType.unknown) required PayoutMethodType type,
    required String providerName,
    required String accountHolder,

    /// ex. « +22507 •• •• 03 04 », « •••• 9012 ».
    required String maskedDetails,
    @JsonKey(unknownEnumValue: PayoutMethodStatus.unknown) required PayoutMethodStatus status,
    @Default(false) bool isDefault,
    DateTime? verifiedAt,
    required DateTime createdAt,
  }) = _PayoutMethod;

  factory PayoutMethod.fromJson(Map<String, dynamic> json) => _$PayoutMethodFromJson(json);

  /// Utilisable pour un retrait (sinon method_not_verified).
  bool get isUsable => status == PayoutMethodStatus.verified;

  /// « Wave · +22507 •• •• 03 04 »
  String get label => '$providerName · $maskedDetails';
}

/// Corps de POST …/payout-methods (PayoutMethodCreate).
class PayoutMethodInput {
  const PayoutMethodInput({
    required this.type,
    required this.providerName,
    required this.accountHolder,
    this.phone,
    this.accountNumber,
    this.isDefault = false,
  });

  final PayoutMethodType type;
  final String providerName;
  final String accountHolder;

  /// Mobile Money : numéro E.164 (+225…).
  final String? phone;

  /// Virement : RIB / IBAN.
  final String? accountNumber;
  final bool isDefault;

  Map<String, Object?> toJson() => {
    'type': type.wire,
    'provider_name': providerName.trim(),
    'account_holder': accountHolder.trim(),
    'phone': type == PayoutMethodType.mobileMoney ? phone?.trim() : null,
    'account_number': type == PayoutMethodType.bankTransfer ? accountNumber?.trim() : null,
    'is_default': isDefault,
  };
}

// ---------------------------------------------------------------------------
// Retraits
// ---------------------------------------------------------------------------

/// Copie masquée du moyen de retrait au moment de la demande (WithdrawalOut.payout_method).
@freezed
abstract class WithdrawalPayout with _$WithdrawalPayout {
  const WithdrawalPayout._();

  const factory WithdrawalPayout({
    String? type,
    String? providerName,
    String? accountHolder,
    String? maskedDetails,
  }) = _WithdrawalPayout;

  factory WithdrawalPayout.fromJson(Map<String, dynamic> json) => _$WithdrawalPayoutFromJson(json);

  String get label => [?providerName, ?maskedDetails].join(' · ');
}

/// WithdrawalOut : demande de retrait.
@freezed
abstract class Withdrawal with _$Withdrawal {
  const factory Withdrawal({
    required String id,

    /// RET-2026-XXXXXX
    required String reference,
    required int amount,
    @JsonKey(unknownEnumValue: WithdrawalStatus.unknown) required WithdrawalStatus status,
    @Default(WithdrawalPayout()) WithdrawalPayout payoutMethod,

    /// Référence du transfert (retrait effectué).
    String? externalReference,
    String? failureReason,
    String? note,
    required DateTime createdAt,
    DateTime? processingAt,
    DateTime? completedAt,
    DateTime? closedAt,
  }) = _Withdrawal;

  factory Withdrawal.fromJson(Map<String, dynamic> json) => _$WithdrawalFromJson(json);
}

/// Corps de POST …/withdrawals (WithdrawalCreate).
class WithdrawalInput {
  const WithdrawalInput({required this.amount, required this.payoutMethodId, this.note});

  final int amount;
  final String payoutMethodId;
  final String? note;

  Map<String, Object?> toJson() {
    final text = note?.trim();
    return {
      'amount': amount,
      'payout_method_id': payoutMethodId,
      'note': (text == null || text.isEmpty) ? null : text,
    };
  }
}