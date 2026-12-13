import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_ui/planshap_ui.dart';

import '../../../router/access.dart';
import '../../../shared/formatting.dart';
import '../../../shared/system_screens.dart';
import '../../../shared/tab_link_bar.dart';

/// Onglets d'un événement existant (chacun a son adresse).
enum EventTab {
  details('Fiche', Icons.edit_note_outlined),
  tickets('Billets', Icons.confirmation_number_outlined),
  orders('Commandes', Icons.receipt_long_outlined),
  attendees('Participants', Icons.groups_outlined),
  stats('Statistiques', Icons.insights_outlined);

  const EventTab(this.label, this.icon);
  final String label;
  final IconData icon;

  String location(String organizerId, String eventId) => switch (this) {
    details => Routes.organizerEvent(organizerId, eventId),
    tickets => Routes.organizerEventTickets(organizerId, eventId),
    orders => Routes.organizerEventOrders(organizerId, eventId),
    attendees => Routes.organizerEventAttendees(organizerId, eventId),
    stats => Routes.organizerEventStats(organizerId, eventId),
  };
}

/// Chargement commun des pages d'un événement : un événement d'un autre organisateur,
/// inconnu ou interdit → « Événement introuvable ». La fiche relue reste affichée pendant le rechargement.
class EventLoader extends ConsumerWidget {
  const EventLoader({super.key, required this.organizerId, required this.eventId, required this.builder});

  final String organizerId;
  final String eventId;
  final Widget Function(BuildContext context, EventBusiness event) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(myEventProvider(eventId));
    final event = async.value;
    if (event != null && event.summary.organizer.id == organizerId) return builder(context, event);

    final error = async.error;
    if (event != null || async.hasError) {
      final missing = event != null || (error is ApiException && (error.isNotFound || error.isForbidden));
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const PageHeader(title: 'Événement'),
          Expanded(
            child: missing
                ? EmptyState(
                    icon: Icons.event_outlined,
                    title: 'Événement introuvable',
                    message: 'Cet événement n’existe pas ou n’appartient pas à cet organisateur.',
                    actionLabel: 'Événements',
                    onAction: () => context.go(Routes.organizerEvents(organizerId)),
                  )
                : ErrorState(
                    message: error is ApiException ? error.userMessage : null,
                    onRetry: () => ref.invalidate(myEventProvider(eventId)),
                  ),
          ),
        ],
      );
    }
    return const Center(child: CircularProgressIndicator());
  }
}

/// Barre d'onglets sous l'en-tête d'un événement.
class EventTabs extends StatelessWidget {
  const EventTabs({super.key, required this.organizerId, required this.eventId, required this.current});

  final String organizerId;
  final String eventId;
  final EventTab current;

  @override
  Widget build(BuildContext context) => TabLinkBar(
    tabs: [
      for (final tab in EventTab.values) (label: tab.label, icon: tab.icon, location: tab.location(organizerId, eventId)),
    ],
    current: current.index,
  );
}

/// Page d'un onglet de billetterie : en-tête de l'événement, onglets, contenu.
class EventTabPage extends StatelessWidget {
  const EventTabPage({
    super.key,
    required this.organizerId,
    required this.eventId,
    required this.tab,
    required this.builder,
    this.actions,
  });

  final String organizerId;
  final String eventId;
  final EventTab tab;
  final Widget Function(BuildContext context, EventBusiness event) builder;

  /// Actions de l'en-tête (ex. « Exporter en CSV »).
  final List<Widget> Function(BuildContext context, EventBusiness event)? actions;

  @override
  Widget build(BuildContext context) => EventLoader(
    organizerId: organizerId,
    eventId: eventId,
    builder: (context, event) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(
          title: event.title,
          subtitle: '${event.status.label} · ${formatPeriod(event.summary.startsAt, event.summary.endsAt)}',
          actions: [
            ...?actions?.call(context, event),
            TextButton.icon(
              onPressed: () => context.go(Routes.organizerEvents(organizerId)),
              icon: const Icon(Icons.arrow_back),
              label: const Text('Événements'),
            ),
          ],
        ),
        EventTabs(organizerId: organizerId, eventId: eventId, current: tab),
        Expanded(child: builder(context, event)),
      ],
    ),
  );
}