import 'package:flutter_test/flutter_test.dart';
import 'package:planshap_core/planshap_core.dart';

/// OrganizerBusinessOut tel que renvoyé par GET /business/organizers/{id}.
Map<String, dynamic> organizerJson({int level = 4, String? role = 'owner', String status = 'active'}) => {
  'id': 'org-1',
  'slug': 'abidjan-live',
  'name': 'Abidjan Live',
  'description': 'Concerts et festivals.',
  'logo_url': null,
  'city_name': 'Abidjan',
  'is_verified': level >= 3,
  'city_id': 'city-1',
  'phone': '+2250700001111',
  'whatsapp': null,
  'email': 'contact@abidjanlive.ci',
  'website': null,
  'legal_name': 'Abidjan Live SARL',
  'rccm': 'CI-ABJ-2026-B-12345',
  'tax_number': null,
  'verification_level': level,
  'verification_note': null,
  'verified_at': level >= 3 ? '2026-12-01T10:00:00Z' : null,
  'can_sell_tickets': level == 4,
  'status': status,
  'suspension_reason': null,
  'my_role': role,
  'created_at': '2026-11-30T10:00:00Z',
  'updated_at': '2026-12-01T10:00:00Z',
};

void main() {
  group('OrganizerBusiness', () {
    test('lit l’organisateur, son niveau et mon rôle', () {
      final organizer = OrganizerBusiness.fromJson(organizerJson());
      expect(organizer.name, 'Abidjan Live');
      expect(organizer.verificationLevel, VerificationLevel.sellingEnabled);
      expect(organizer.canSellTickets, isTrue);
      expect(organizer.isIdentityVerified, isTrue);
      expect(organizer.status, OrganizerStatus.active);
      expect(organizer.myRole, OrganizerMemberRole.owner);
    });

    test('niveau, statut ou rôle inconnus : valeurs de repli', () {
      final organizer = OrganizerBusiness.fromJson(organizerJson(level: 9, role: 'janitor', status: 'frozen'));
      expect(organizer.verificationLevel, VerificationLevel.unknown);
      expect(organizer.status, OrganizerStatus.unknown);
      expect(organizer.myRole, isNull);
    });

    test('niveau 2 : pas encore vérifié', () {
      expect(OrganizerBusiness.fromJson(organizerJson(level: 2)).isIdentityVerified, isFalse);
    });
  });

  group('Droits d’affichage selon le rôle', () {
    test('propriétaire, gestionnaire, contrôleur, admin (null)', () {
      expect(OrganizerMemberRole.owner.canManage, isTrue);
      expect(OrganizerMemberRole.manager.canManage, isTrue);
      expect(OrganizerMemberRole.controller.canManage, isFalse);
      expect(OrganizerMemberRole.manager.isOwnerOrAdmin, isFalse);
      const OrganizerMemberRole? admin = null;
      expect(admin.canManage, isTrue);
      expect(admin.isOwnerOrAdmin, isTrue);
      expect(organizerRoleWire(OrganizerMemberRole.controller), 'controller');
    });
  });

  group('OrganizerMember', () {
    test('rôle inconnu traité comme contrôleur', () {
      final member = OrganizerMember.fromJson({
        'user_id': 'u1',
        'full_name': 'Awa Koné',
        'phone': '+2250700002222',
        'email': null,
        'avatar_url': null,
        'role': 'janitor',
        'created_at': '2026-12-01T10:00:00Z',
      });
      expect(member.role, OrganizerMemberRole.controller);
    });
  });

  group('OrganizerInput', () {
    final organizer = OrganizerBusiness.fromJson(organizerJson());

    test('aller-retour sans changement des infos légales', () {
      final input = OrganizerInput.fromBusiness(organizer);
      expect(input.changesLegalInformationOf(organizer), isFalse);
      final json = input.toJson();
      expect(json['legal_name'], 'Abidjan Live SARL');
      expect(json['city_id'], 'city-1');
      expect(json.containsKey('tax_number'), isTrue);
      expect(json['tax_number'], isNull);
    });

    test('espaces ignorés, vraie modification détectée', () {
      expect(
        const OrganizerInput(name: 'x', legalName: ' Abidjan Live SARL ', rccm: 'CI-ABJ-2026-B-12345')
            .changesLegalInformationOf(organizer),
        isFalse,
      );
      expect(
        const OrganizerInput(name: 'x', legalName: 'Abidjan Live SA', rccm: 'CI-ABJ-2026-B-12345')
            .changesLegalInformationOf(organizer),
        isTrue,
      );
      expect(
        const OrganizerInput(name: 'x', legalName: 'Abidjan Live SARL', rccm: 'CI-ABJ-2026-B-12345', taxNumber: 'NCC-1')
            .changesLegalInformationOf(organizer),
        isTrue,
      );
    });

    test('textes nettoyés, vides envoyés à null', () {
      final json = const OrganizerInput(name: '  Abidjan Live ', phone: ' ', email: ' contact@a.ci ').toJson();
      expect(json['name'], 'Abidjan Live');
      expect(json['phone'], isNull);
      expect(json['email'], 'contact@a.ci');
    });
  });
}