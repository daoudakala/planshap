import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:planshap_core/planshap_core.dart';

import '../../../shared/payment_launcher.dart';
import '../../tickets/application/my_tickets.dart';
import '../../profile/application/profile_actions.dart';
import '../../profile/presentation/my_orders_screen.dart';

enum CheckoutPhase {
  /// Chargement initial de la commande.
  loading,

  /// Commande illisible (réseau, 404…).
  loadError,

  /// Récapitulatif, en attente de paiement.
  review,

  /// Ouverture de la page de paiement.
  opening,

  /// Interrogation du statut après la page de paiement.
  confirming,
  paid,
  failed,
  expired,
  cancelled,

  /// Paiement reçu trop tard, plus de places : remboursement à venir.
  refundPending,
}

class OrderCheckoutState {
  const OrderCheckoutState({
    this.phase = CheckoutPhase.loading,
    this.order,
    this.error,
    this.failureReason,
    this.notConfirmedYet = false,
  });

  final CheckoutPhase phase;
  final TicketOrder? order;
  final ApiException? error;
  final String? failureReason;

  /// L'interrogation s'est arrêtée sans réponse définitive.
  final bool notConfirmedYet;

  bool get isBusy => phase == CheckoutPhase.opening || phase == CheckoutPhase.confirming;

  OrderCheckoutState copyWith({
    CheckoutPhase? phase,
    TicketOrder? order,
    ApiException? error,
    bool clearError = false,
    String? failureReason,
    bool? notConfirmedYet,
  }) => OrderCheckoutState(
    phase: phase ?? this.phase,
    order: order ?? this.order,
    error: clearError ? null : (error ?? this.error),
    failureReason: failureReason ?? this.failureReason,
    notConfirmedYet: notConfirmedYet ?? this.notConfirmedYet,
  );
}

CheckoutPhase _phaseFor(OrderStatus status) => switch (status) {
  OrderStatus.paid => CheckoutPhase.paid,
  OrderStatus.pending => CheckoutPhase.review,
  OrderStatus.expired => CheckoutPhase.expired,
  OrderStatus.failed => CheckoutPhase.failed,
  OrderStatus.cancelled || OrderStatus.refunded => CheckoutPhase.cancelled,
  OrderStatus.unknown => CheckoutPhase.review,
};

class OrderCheckout extends Notifier<OrderCheckoutState> {
  OrderCheckout(this.orderId);

  final String orderId;

  static const _pollInterval = Duration(seconds: 3);
  static const _maxPolls = 20;

  TicketingRepository get _repository => ref.read(ticketingRepositoryProvider);

  @override
  OrderCheckoutState build() {
    Future.microtask(load);
    return const OrderCheckoutState();
  }

  Future<void> load() async {
    state = state.copyWith(phase: state.order == null ? CheckoutPhase.loading : state.phase, clearError: true);
    try {
      final order = await _repository.order(orderId);
      if (!ref.mounted) return;
      state = state.copyWith(order: order, phase: _phaseFor(order.status));
      if (order.isPaid) _onPaid(order);
    } on ApiException catch (error) {
      if (!ref.mounted) return;
      state = state.copyWith(phase: state.order == null ? CheckoutPhase.loadError : state.phase, error: error);
    }
  }

  /// « Payer » : page du prestataire puis interrogation du statut.
  Future<void> pay() async {
    if (state.isBusy || state.phase != CheckoutPhase.review) return;
    state = state.copyWith(phase: CheckoutPhase.opening, clearError: true, notConfirmedYet: false);
    final PaymentInit init;
    try {
      init = await _repository.pay(orderId);
    } on ApiException catch (error) {
      if (!ref.mounted) return;
      state = state.copyWith(phase: CheckoutPhase.review, error: error);
      // La commande a pu expirer entre-temps : on relit son statut.
      unawaited(load());
      return;
    }
    await ref.read(paymentLauncherProvider).open(init.checkoutUrl);
    if (ref.mounted) await confirm();
  }

  /// Interroge GET …/payment jusqu'à un statut définitif (ou abandon après ~1 min).
  Future<void> confirm() async {
    state = state.copyWith(phase: CheckoutPhase.confirming, clearError: true, notConfirmedYet: false);
    for (var attempt = 0; attempt < _maxPolls; attempt++) {
      if (attempt > 0) await Future<void>.delayed(_pollInterval);
      if (!ref.mounted) return;
      try {
        final payment = await _repository.paymentStatus(orderId);
        if (!ref.mounted) return;
        if (payment.refundRequired) {
          state = state.copyWith(phase: CheckoutPhase.refundPending);
          return;
        }
        if (payment.orderStatus.isFinal) {
          state = state.copyWith(failureReason: payment.failureReason);
          await load();
          return;
        }
      } on ApiException {
        // Réseau instable : on continue d'interroger.
      }
    }
    if (ref.mounted) state = state.copyWith(phase: CheckoutPhase.review, notConfirmedYet: true);
  }

  Future<void> cancel() async {
    if (state.isBusy) return;
    try {
      final order = await _repository.cancelOrder(orderId);
      if (!ref.mounted) return;
      state = state.copyWith(order: order, phase: _phaseFor(order.status), clearError: true);
      ref.invalidate(ticketTypesProvider(order.event.id));
      ref
        ..invalidate(myOrdersProvider)
        ..invalidate(orderCountProvider)
        ..invalidate(upcomingTicketCountProvider);
    } on ApiException catch (error) {
      if (ref.mounted) state = state.copyWith(error: error);
    }
  }

  /// Compte à rebours écoulé : le serveur confirme l'expiration.
  Future<void> onCountdownEnded() => load();

  void _onPaid(TicketOrder order) {
    // Places vendues : disponibilité de l'événement à relire ; nouveaux billets dans Mes billets.
    ref
      ..invalidate(ticketTypesProvider(order.event.id))
      ..invalidate(myTicketsProvider(TicketScope.upcoming));
  }
}

final orderCheckoutProvider = NotifierProvider.autoDispose.family<OrderCheckout, OrderCheckoutState, String>(
  OrderCheckout.new,
);
