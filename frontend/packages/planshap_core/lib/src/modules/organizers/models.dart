import 'package:freezed_annotation/freezed_annotation.dart';

import '../scanning/models.dart' show OrganizerMemberRole;

part 'models.freezed.dart';
part 'models.g.dart';

/// core/enums.VerificationLevel (entier 1 à 4, cahier des charges §39).
@JsonEnum(valueField: 'value')
enum VerificationLevel {
  accountCreated(1, 'Compte créé', 'Profil créé. Complétez vos contacts pour être vérifié.'),
  contactVerified(2, 'Contacts vérifiés', 'Téléphone et e-mail vérifiés. Envoyez vos informations légales.'),
  identityVerified(
    3,
    'Identité vérifiée',
    'Votre identité est vérifiée (badge « Vérifié »). Dernière étape avant la vente payante.',
  ),
  sellingEnabled(4, 'Vente autorisée', 'Vous pouvez vendre des billets payants.'),
  unknown(0, 'Inconnu', '');

  const VerificationLevel(this.value, this.label, this.description);
  final int value;
  final String label;
  final String description;
}

/// core/enums.OrganizerStatus.
@JsonEnum(valueField: 'wire')
enum OrganizerStatus {
  active('active', 'Actif'),
  suspended('suspended', 'Suspendu'),
  unknown('unknown', 'Inconnu');

  const OrganizerStatus(this.wire, this.label);
  final String wire;
  final String label;
}

/// Valeur envoyée à l'API pour un rôle d'équipe (owner, manager, controller).
String organizerRoleWire(OrganizerMemberRole role) => role.name;

/// Indices d'affichage selon le rôle d'équipe (le backend reste juge).
/// null = administrateur PLAN SHAP (tous les droits).
extension OrganizerRoleRights on OrganizerMemberRole? {
  bool get isOwnerOrAdmin => this == null || this == OrganizerMemberRole.owner;

  /// Événements, billetterie, finance, modification du profil, ajout de contrôleurs.
  bool get canManage => this == null || this == OrganizerMemberRole.owner || this == OrganizerMemberRole.manager;
}

/// OrganizerBusinessOut : organisateur vu par un membre de son équipe.
@freezed
abstract class OrganizerBusiness with _$OrganizerBusiness {
  const OrganizerBusiness._();

  const factory OrganizerBusiness({
    required String id,
    required String slug,
    required String name,
    String? description,
    String? logoUrl,
    String? cityName,
    @Default(false) bool isVerified,
    String? cityId,
    String? phone,
    String? whatsapp,
    String? email,
    String? website,
    String? legalName,
    String? rccm,
    String? taxNumber,
    @JsonKey(unknownEnumValue: VerificationLevel.unknown)
    required VerificationLevel verificationLevel,
    String? verificationNote,
    DateTime? verifiedAt,
    @Default(false) bool canSellTickets,
    @JsonKey(unknownEnumValue: OrganizerStatus.unknown)
    required OrganizerStatus status,
    String? suspensionReason,
    @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)
    OrganizerMemberRole? myRole,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _OrganizerBusiness;

  factory OrganizerBusiness.fromJson(Map<String, dynamic> json) => _$OrganizerBusinessFromJson(json);

  /// Niveau 3 ou plus : une modification des infos légales le ramènera au niveau 2.
  bool get isIdentityVerified => verificationLevel.value >= VerificationLevel.identityVerified.value;
}

/// OrganizerMemberOut : membre de l'équipe.
@freezed
abstract class OrganizerMember with _$OrganizerMember {
  const factory OrganizerMember({
    required String userId,
    required String fullName,
    required String phone,
    String? email,
    String? avatarUrl,
    // Rôle inconnu : traité comme le moins privilégié
    @JsonKey(unknownEnumValue: OrganizerMemberRole.controller)
    required OrganizerMemberRole role,
    required DateTime createdAt,
  }) = _OrganizerMember;

  factory OrganizerMember.fromJson(Map<String, dynamic> json) => _$OrganizerMemberFromJson(json);
}

/// Corps de POST /business/organizers (OrganizerCreate) et PATCH /{id} (OrganizerUpdate).
/// Fiche complète envoyée ; champ vide → null (effacé en PATCH).
class OrganizerInput {
  const OrganizerInput({
    required this.name,
    this.description,
    this.logoUrl,
    this.cityId,
    this.phone,
    this.whatsapp,
    this.email,
    this.website,
    this.legalName,
    this.rccm,
    this.taxNumber,
  });

  factory OrganizerInput.fromBusiness(OrganizerBusiness organizer) => OrganizerInput(
    name: organizer.name,
    description: organizer.description,
    logoUrl: organizer.logoUrl,
    cityId: organizer.cityId,
    phone: organizer.phone,
    whatsapp: organizer.whatsapp,
    email: organizer.email,
    website: organizer.website,
    legalName: organizer.legalName,
    rccm: organizer.rccm,
    taxNumber: organizer.taxNumber,
  );

  final String name;
  final String? description;
  final String? logoUrl;
  final String? cityId;
  final String? phone;
  final String? whatsapp;
  final String? email;
  final String? website;
  final String? legalName;
  final String? rccm;
  final String? taxNumber;

  static String? _text(String? value) {
    final trimmed = value?.trim();
    return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }

  /// Les informations légales envoyées diffèrent-elles de celles enregistrées ?
  /// (sur un organisateur vérifié, le backend le ramène alors au niveau 2)
  bool changesLegalInformationOf(OrganizerBusiness organizer) =>
      _text(legalName) != _text(organizer.legalName) ||
      _text(rccm) != _text(organizer.rccm) ||
      _text(taxNumber) != _text(organizer.taxNumber);

  Map<String, Object?> toJson() => {
    'name': name.trim(),
    'description': _text(description),
    'logo_url': _text(logoUrl),
    'city_id': cityId,
    'phone': _text(phone),
    'whatsapp': _text(whatsapp),
    'email': _text(email),
    'website': _text(website),
    'legal_name': _text(legalName),
    'rccm': _text(rccm),
    'tax_number': _text(taxNumber),
  };
}