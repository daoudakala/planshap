import 'package:flutter_test/flutter_test.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_dashboard/features/ticketing/application/ticketing_editor.dart';
import 'package:planshap_dashboard/router/access.dart';

TicketBusiness ticket({String? attendee = 'Awa Koné', String buyer = 'Koffi; Yao', DateTime? usedAt}) => TicketBusiness(
  id: 't-1',
  code: 'PSH-2026-X7A93K',
  status: usedAt == null ? TicketStatus.valid : TicketStatus.used,
  ticketTypeName: 'VIP "Or"',
  price: 5000,
  attendeeName: attendee,
  buyerName: buyer,
  orderReference: 'CMD-2026-ABC123',
  usedAt: usedAt,
  createdAt: DateTime.utc(2026, 12, 11, 12, 5),
);

void main() {
  group('Filtres dans l\'URL', () {
    test('commandes : statut et page', () {
      final query = ordersQueryFromUri('evt-1', Uri.parse('/o/org/events/evt-1/orders?status=paid&page=2'));
      expect(query.eventId, 'evt-1');
      expect(query.status, OrderStatus.paid);
      expect(query.offset, eventSalesPageSize);
      expect(ordersQueryFromUri('evt-1', Uri.parse('/x?status=unknown')).status, isNull);
    });

    test('participants : statut, recherche nettoyée, page', () {
      final query = ticketsQueryFromUri('evt-1', Uri.parse('/x?status=used&q=%20Awa%20&page=3'));
      expect(query.status, TicketStatus.used);
      expect(query.q, 'Awa');
      expect(query.offset, 2 * eventSalesPageSize);
      expect(ticketsQueryFromUri('evt-1', Uri.parse('/x?q=%20%20')).q, isNull);
    });

    test('aller-retour des adresses', () {
      expect(Routes.organizerEventTickets('o', 'e'), '/o/o/events/e/tickets');
      expect(Routes.organizerEventOrders('o', 'e'), '/o/o/events/e/orders');
      expect(Routes.organizerEventOrders('o', 'e', status: 'paid', page: 2), '/o/o/events/e/orders?status=paid&page=2');
      final location = Routes.organizerEventAttendees('o', 'e', status: 'valid', q: ' Awa ');
      expect(location, '/o/o/events/e/attendees?status=valid&q=Awa');
      final query = ticketsQueryFromUri('e', Uri.parse(location));
      expect(query.status, TicketStatus.valid);
      expect(query.q, 'Awa');
    });
  });

  group('Export CSV', () {
    test('en-tête, séparateur ; et échappement', () {
      final lines = attendeesCsv([ticket()]).split('\r\n');
      expect(lines.first, startsWith('Code;Participant;Catégorie;Prix (FCFA);Acheteur'));
      expect(
        lines[1],
        'PSH-2026-X7A93K;Awa Koné;"VIP ""Or""";5000;"Koffi; Yao";CMD-2026-ABC123;Valide;11/12/2026 12:05;',
      );
    });

    test('billet utilisé : date d\'entrée ; sans participant : cellule vide', () {
      final line = attendeesCsv([
        ticket(attendee: null, buyer: 'Yao', usedAt: DateTime.utc(2026, 12, 20, 21, 10)),
      ]).split('\r\n')[1];
      expect(line, 'PSH-2026-X7A93K;;"VIP ""Or""";5000;Yao;CMD-2026-ABC123;Utilisé;11/12/2026 12:05;20/12/2026 21:10');
    });

    test('commandes : décomposition et détail des lignes', () {
      final order = TicketOrderBusiness(
        order: TicketOrder(
          id: 'ord-1',
          reference: 'CMD-2026-ABC123',
          status: OrderStatus.paid,
          event: TicketOrderEvent(
            id: 'evt-1',
            slug: 'nuit',
            title: 'Nuit',
            startsAt: DateTime.utc(2026, 12, 20, 20),
            endsAt: DateTime.utc(2026, 12, 21, 1),
            venueName: 'Espace Ficgayo',
          ),
          items: const [
            TicketOrderItem(ticketTypeId: 'a', ticketTypeName: 'VIP', quantity: 2, unitPrice: 5000, lineTotal: 10000),
            TicketOrderItem(
              ticketTypeId: 'b',
              ticketTypeName: 'Standard',
              quantity: 1,
              unitPrice: 2000,
              lineTotal: 2000,
            ),
          ],
          subtotal: 12000,
          paidAt: DateTime.utc(2026, 12, 11, 12, 6),
          createdAt: DateTime.utc(2026, 12, 11, 12, 5),
        ),
        buyerName: 'Awa Koné',
        buyerPhone: '+2250700001111',
        commissionAmount: 600,
        paymentFeeAmount: 240,
        netAmount: 11160,
      );
      final lines = ordersCsv([order]).split('\r\n');
      expect(lines.first, startsWith('Référence;Acheteur;Téléphone;E-mail;Billets;Détail;Total (FCFA)'));
      expect(
        lines[1],
        'CMD-2026-ABC123;Awa Koné;+2250700001111;;3;2 \u00D7 VIP, 1 \u00D7 Standard;12000;600;240;11160;Payée;'
        '11/12/2026 12:05;11/12/2026 12:06',
      );
    });

    test('liste vide : en-tête seul', () {
      expect(attendeesCsv(const []).split('\r\n'), hasLength(1));
    });
  });
}
