import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../location/application/zone_controller.dart';

// ---------------------------------------------------------------------------
// Cache sur l'appareil (par utilisateur, effacé à la déconnexion)
// ---------------------------------------------------------------------------

class Cached<T> {
  const Cached(this.value, this.savedAt);

  final T value;
  final DateTime savedAt;
}

class TicketCache {
  TicketCache(this._prefs);

  final SharedPreferences _prefs;

  static const _prefix = 'planshap.tickets.';

  String _listKey(String userId) => '$_prefix$userId.upcoming';
  String _ticketKey(String userId, String ticketId) => '$_prefix$userId.ticket.$ticketId';

  Future<void> saveUpcoming(String userId, List<Ticket> tickets) => _prefs.setString(
    _listKey(userId),
    jsonEncode({
      'saved_at': DateTime.now().toUtc().toIso8601String(),
      'items': [for (final t in tickets) t.toJson()],
    }),
  );

  Cached<List<Ticket>>? readUpcoming(String userId) {
    final raw = _prefs.getString(_listKey(userId));
    if (raw == null) return null;
    try {
      final json = jsonDecode(raw) as Map<String, dynamic>;
      return Cached([
        for (final item in json['items'] as List) Ticket.fromJson(Map<String, dynamic>.from(item as Map)),
      ], DateTime.parse(json['saved_at'] as String));
    } on Object {
      return null; // copie illisible (format changé) : ignorée
    }
  }

  Future<void> saveTicket(String userId, Ticket ticket) => _prefs.setString(
    _ticketKey(userId, ticket.id),
    jsonEncode({'saved_at': DateTime.now().toUtc().toIso8601String(), 'ticket': ticket.toJson()}),
  );

  /// Fiche enregistrée, sinon le billet tel qu'il figure dans la liste enregistrée.
  Cached<Ticket>? readTicket(String userId, String ticketId) {
    final raw = _prefs.getString(_ticketKey(userId, ticketId));
    if (raw != null) {
      try {
        final json = jsonDecode(raw) as Map<String, dynamic>;
        return Cached(
          Ticket.fromJson(Map<String, dynamic>.from(json['ticket'] as Map)),
          DateTime.parse(json['saved_at'] as String),
        );
      } on Object {
        // on tente la liste
      }
    }
    final list = readUpcoming(userId);
    if (list == null) return null;
    for (final ticket in list.value) {
      if (ticket.id == ticketId) return Cached(ticket, list.savedAt);
    }
    return null;
  }

  Future<void> clearAll() async {
    for (final key in _prefs.getKeys().where((k) => k.startsWith(_prefix)).toList()) {
      await _prefs.remove(key);
    }
  }
}

final ticketCacheProvider = Provider<TicketCache>((ref) => TicketCache(ref.watch(sharedPreferencesProvider)));

String? _userId(Ref ref) {
  final session = ref.read(sessionProvider);
  return session is SessionSignedIn ? session.user.id : null;
}

/// Date de la copie affichée quand le serveur est injoignable (null = données fraîches).
class TicketsOffline extends Notifier<DateTime?> {
  @override
  DateTime? build() => null;

  void set(DateTime? savedAt) => state = savedAt;
}

final ticketsOfflineProvider = NotifierProvider<TicketsOffline, DateTime?>(TicketsOffline.new);

// ---------------------------------------------------------------------------
// Listes « À venir » / « Passés »
// ---------------------------------------------------------------------------

class MyTickets extends PagedNotifier<Ticket> {
  MyTickets(this.scope);

  final TicketScope scope;

  @override
  PagedState<Ticket> build() {
    final signedIn = ref.watch(sessionProvider.select((s) => s is SessionSignedIn));
    if (!signedIn) {
      // Déconnexion : aucune trace des billets ne reste sur l'appareil.
      unawaited(ref.read(ticketCacheProvider).clearAll());
    }
    return super.build();
  }

  @override
  Future<Paginated<Ticket>> fetch(PageRequest request, CancelToken cancelToken) async {
    final userId = _userId(ref);
    final cache = ref.read(ticketCacheProvider);
    final keepCopy = scope == TicketScope.upcoming && request.offset == 0 && userId != null;
    try {
      final page = await ref
          .read(ticketingRepositoryProvider)
          .myTickets(scope: scope, page: request, cancelToken: cancelToken);
      if (keepCopy) {
        unawaited(cache.saveUpcoming(userId, page.items));
        ref.read(ticketsOfflineProvider.notifier).set(null);
      }
      return page;
    } on ApiException {
      final cached = keepCopy ? cache.readUpcoming(userId) : null;
      if (cached == null) rethrow;
      ref.read(ticketsOfflineProvider.notifier).set(cached.savedAt);
      return Paginated(
        items: cached.value,
        total: cached.value.length,
        limit: cached.value.length,
        offset: 0,
        hasMore: false,
      );
    }
  }
}

final myTicketsProvider = NotifierProvider.family<MyTickets, PagedState<Ticket>, TicketScope>(MyTickets.new);

// ---------------------------------------------------------------------------
// Fiche billet
// ---------------------------------------------------------------------------

class TicketView {
  const TicketView(this.ticket, {this.offlineSince});

  final Ticket ticket;

  /// Non null : copie enregistrée affichée faute de réseau.
  final DateTime? offlineSince;
}

final ticketDetailProvider = FutureProvider.autoDispose.family<TicketView, String>((ref, ticketId) async {
  final userId = _userId(ref);
  final cache = ref.read(ticketCacheProvider);
  final cancelToken = CancelToken();
  ref.onDispose(cancelToken.cancel);
  try {
    final ticket = await ref.read(ticketingRepositoryProvider).ticket(ticketId, cancelToken: cancelToken);
    if (userId != null) unawaited(cache.saveTicket(userId, ticket));
    return TicketView(ticket);
  } on ApiException catch (error) {
    if (error.statusCode == 404) rethrow;
    final cached = userId == null ? null : cache.readTicket(userId, ticketId);
    if (cached == null) rethrow;
    return TicketView(cached.value, offlineSince: cached.savedAt);
  }
});
