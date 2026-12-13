import 'package:freezed_annotation/freezed_annotation.dart';

import '../ticketing/models.dart';

part 'supervision_models.freezed.dart';
part 'supervision_models.g.dart';

/// PaymentAdminOut : transaction chez un prestataire (une commande peut en avoir plusieurs).
@freezed
abstract class PaymentAdmin with _$PaymentAdmin {
  const factory PaymentAdmin({
    required String id,
    required String orderId,
    required String orderReference,
    required String provider,
    String? externalReference,
    required int amount,
    int? feeAmount,
    @Default('XOF') String currency,
    String? method,
    @JsonKey(unknownEnumValue: PaymentStatus.unknown) required PaymentStatus status,
    String? failureReason,
    required DateTime createdAt,
    DateTime? completedAt,
  }) = _PaymentAdmin;

  factory PaymentAdmin.fromJson(Map<String, dynamic> json) => _$PaymentAdminFromJson(json);
}

/// AuditLogOut : une action d'administration ou financière sensible, réussie ou refusée.
@freezed
abstract class AuditLogEntry with _$AuditLogEntry {
  const AuditLogEntry._();

  const factory AuditLogEntry({
    required String id,
    String? actorId,
    @Default('') String actorName,
    @Default(<String>[]) List<String> actorRoles,

    /// « POST /admin/spaces/{space_id}/publish ».
    required String action,
    required String resource,
    String? targetId,
    @Default(<String, dynamic>{}) Map<String, dynamic> pathParams,
    Map<String, dynamic>? payload,

    /// success / failure.
    required String outcome,
    String? errorCode,
    String? ipAddress,
    String? userAgent,
    required DateTime createdAt,
  }) = _AuditLogEntry;

  factory AuditLogEntry.fromJson(Map<String, dynamic> json) => _$AuditLogEntryFromJson(json);

  bool get isSuccess => outcome == 'success';

  /// Méthode HTTP (« POST »), vide si l'action n'en porte pas.
  String get method {
    final space = action.indexOf(' ');
    return space < 0 ? '' : action.substring(0, space);
  }

  /// Chemin sans méthode ni préfixe d'API (« /admin/spaces/{space_id}/publish »).
  String get path {
    final space = action.indexOf(' ');
    final raw = space < 0 ? action : action.substring(space + 1);
    return raw.startsWith('/api/v1/') ? raw.substring(7) : raw;
  }
}