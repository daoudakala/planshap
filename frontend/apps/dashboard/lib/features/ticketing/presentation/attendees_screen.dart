import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_ui/planshap_ui.dart';

import '../../../router/access.dart';
import '../../../shared/csv_export_button.dart';
import '../../../shared/formatting.dart';
import '../../../shared/paged_list.dart';
import '../../events/presentation/event_page.dart';
import '../application/ticketing_editor.dart';

/// /o/:orgId/events/:eventId/attendees : billets émis, filtre de statut et recherche (dans l'URL),
/// export CSV du filtre en cours.
class AttendeesScreen extends StatelessWidget {
  const AttendeesScreen({super.key, required this.organizerId, required this.query});

  final String organizerId;
  final EventTicketsQuery query;

  @override
  Widget build(BuildContext context) => EventTabPage(
    organizerId: organizerId,
    eventId: query.eventId,
    tab: EventTab.attendees,
    actions: (context, event) => [
      Consumer(
        builder: (context, ref, _) => CsvExportButton(
          fileName: attendeesFileName(event),
          unit: 'billet',
          build: () async {
            final tickets = await fetchAllTickets(ref.read(businessTicketingRepositoryProvider), query);
            return (content: attendeesCsv(tickets), rows: tickets.length);
          },
        ),
      ),
    ],
    builder: (context, _) => _Attendees(organizerId: organizerId, query: query),
  );
}

class _Attendees extends ConsumerStatefulWidget {
  const _Attendees({required this.organizerId, required this.query});

  final String organizerId;
  final EventTicketsQuery query;

  @override
  ConsumerState<_Attendees> createState() => _AttendeesState();
}

class _AttendeesState extends ConsumerState<_Attendees> {
  late final _search = TextEditingController(text: widget.query.q ?? '');
  Timer? _debounce;

  EventTicketsQuery get _query => widget.query;

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _go({TicketStatus? status, String? q, int page = 1}) => context.go(
    Routes.organizerEventAttendees(widget.organizerId, _query.eventId, status: status?.wire, q: q, page: page),
  );

  void _onSearch(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      if (mounted && value.trim() != (_query.q ?? '')) _go(status: _query.status, q: value);
    });
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _query.status != null || _query.q != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.xl, 0, AppSpacing.xl, AppSpacing.md),
          child: Align(
            alignment: Alignment.centerLeft,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: TextField(
                      controller: _search,
                      decoration: const InputDecoration(
                        labelText: 'Rechercher',
                        hintText: 'Code du billet, participant ou acheteur',
                        prefixIcon: Icon(Icons.search),
                      ),
                      onChanged: _onSearch,
                      onSubmitted: (value) {
                        _debounce?.cancel();
                        _go(status: _query.status, q: value);
                      },
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    flex: 2,
                    child: DropdownButtonFormField<TicketStatus?>(
                      key: ValueKey('status|${_query.status}'),
                      initialValue: _query.status,
                      decoration: const InputDecoration(labelText: 'Statut'),
                      items: [
                        const DropdownMenuItem(value: null, child: Text('Tous les statuts')),
                        for (final status in TicketStatus.values)
                          if (status != TicketStatus.unknown) DropdownMenuItem(value: status, child: Text(status.label)),
                      ],
                      onChanged: (value) => _go(status: value, q: _query.q),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const Divider(height: 1, color: AppColors.divider),
        Expanded(
          child: PagedList<TicketBusiness>(
            async: ref.watch(eventTicketsProvider(_query)),
            offset: _query.offset,
            pageSize: eventSalesPageSize,
            rowBuilder: (_, ticket) => _TicketRow(ticket: ticket),
            empty: EmptyState(
              icon: Icons.groups_outlined,
              title: filtered ? 'Aucun billet ne correspond' : 'Aucun billet émis pour l’instant',
              message: filtered
                  ? 'Modifiez la recherche ou le statut.'
                  : 'Les billets apparaissent dès qu’une commande est payée (ou réservée, si gratuite).',
              actionLabel: filtered ? 'Retirer les filtres' : null,
              onAction: filtered
                  ? () {
                      _search.clear();
                      _go();
                    }
                  : null,
            ),
            onPage: (number) => _go(status: _query.status, q: _query.q, page: number),
            onRetry: () => ref.invalidate(eventTicketsProvider(_query)),
          ),
        ),
      ],
    );
  }
}

class _TicketRow extends StatelessWidget {
  const _TicketRow({required this.ticket});

  final TicketBusiness ticket;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final muted = text.bodySmall?.copyWith(color: AppColors.textSecondary);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 900;
          return Row(
            children: [
              SizedBox(
                width: 170,
                child: SelectableText(
                  ticket.code,
                  style: text.bodyMedium?.copyWith(fontFamily: 'monospace', fontWeight: FontWeight.w600),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ticket.attendeeName ?? ticket.buyerName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    Text(
                      [
                        ticket.ticketTypeName,
                        if (ticket.attendeeName != null) 'acheté par ${ticket.buyerName}',
                        if (!wide) ticket.orderReference,
                      ].join(' · '),
                      style: muted,
                    ),
                  ],
                ),
              ),
              if (wide) SizedBox(width: 170, child: Text(ticket.orderReference, style: muted)),
              SizedBox(
                width: 210,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ticket.status == TicketStatus.valid
                        ? StatusBadge(label: ticket.status.label, tone: BadgeTone.brand, dense: true)
                        : StatusBadge(label: ticket.status.label, dense: true),
                    if (ticket.usedAt case final used?) Text('Entré le ${formatDateTime(used)}', style: muted),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}