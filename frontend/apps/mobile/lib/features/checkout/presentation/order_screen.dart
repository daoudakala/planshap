import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:planshap_ui/planshap_ui.dart';

import '../../../router/router.dart';
import '../../../shared/formatting.dart';
import '../application/order_checkout.dart';
import '../../notifications/application/push_service.dart';

/// Commande : récapitulatif, paiement, résultat (/orders/:id).
class OrderScreen extends ConsumerWidget {
  const OrderScreen({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = orderCheckoutProvider(orderId);
    final state = ref.watch(provider);
    final notifier = ref.read(provider.notifier);

    final order = state.order;
    ref.listen(provider.select((s) => s.phase), (previous, next) {
      if (next == CheckoutPhase.paid && previous != CheckoutPhase.paid) {
        askPushPermissionOnce(context, ref);
      }
    });

    final body = switch (state.phase) {
      CheckoutPhase.loading => const LoadingState(),
      CheckoutPhase.loadError => ErrorState(message: state.error?.userMessage, onRetry: notifier.load),
      CheckoutPhase.opening => const LoadingState(message: 'Ouverture de la page de paiement…'),
      CheckoutPhase.confirming => const LoadingState(message: 'Confirmation du paiement…'),
      CheckoutPhase.review => _Review(state: state, notifier: notifier),
      CheckoutPhase.paid => _Outcome(
        icon: Icons.check_circle_rounded,
        color: AppColors.success,
        title: "C'est réservé !",
        message: order == null
            ? 'Vos billets sont prêts.'
            : '${order.ticketCount} billet${order.ticketCount > 1 ? 's' : ''} pour « ${order.event.title} ». '
                  "Présentez le QR code à l'entrée.",
        primaryLabel: 'Voir mes billets',
        onPrimary: () => context.go(Routes.tickets),
        secondaryLabel: "Retour à l'événement",
        onSecondary: order == null ? null : () => context.go(Routes.event(order.event.slug)),
      ),
      CheckoutPhase.failed => _Outcome(
        icon: Icons.error_rounded,
        color: AppColors.error,
        title: "Le paiement n'a pas abouti",
        message: state.failureReason ?? 'Aucun montant ne vous a été prélevé. Les places ont été libérées.',
        primaryLabel: 'Choisir à nouveau',
        onPrimary: order == null ? null : () => context.pushReplacement(Routes.eventTickets(order.event.slug)),
      ),
      CheckoutPhase.expired => _Outcome(
        icon: Icons.timer_off_rounded,
        color: AppColors.warning,
        title: 'Réservation expirée',
        message: 'Le délai de paiement est dépassé et les places ont été libérées.',
        primaryLabel: 'Choisir à nouveau',
        onPrimary: order == null ? null : () => context.pushReplacement(Routes.eventTickets(order.event.slug)),
      ),
      CheckoutPhase.cancelled => _Outcome(
        icon: Icons.cancel_rounded,
        color: AppColors.textTertiary,
        title: 'Commande annulée',
        message: 'Les places ont été libérées.',
        primaryLabel: "Retour à l'événement",
        onPrimary: order == null ? null : () => context.go(Routes.event(order.event.slug)),
      ),
      CheckoutPhase.refundPending => _Outcome(
        icon: Icons.info_rounded,
        color: AppColors.info,
        title: 'Paiement reçu, plus de places',
        message:
            "Votre paiement est arrivé après la libération des places. Vous allez être remboursé, "
            "aucune action n'est nécessaire.",
        primaryLabel: "Retour à l'accueil",
        onPrimary: () => context.go(Routes.home),
      ),
    };

    return PopScope(
      canPop: !state.isBusy,
      child: Scaffold(
        appBar: AppBar(
          title: Text(order == null ? 'Commande' : 'Commande ${order.reference}'),
          automaticallyImplyLeading: !state.isBusy,
        ),
        body: body,
      ),
    );
  }
}

class _Review extends StatelessWidget {
  const _Review({required this.state, required this.notifier});

  final OrderCheckoutState state;
  final OrderCheckout notifier;

  @override
  Widget build(BuildContext context) {
    final order = state.order!;
    final text = Theme.of(context).textTheme;

    Future<void> confirmCancel() async {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Annuler la commande ?'),
          content: const Text('Les places réservées seront libérées.'),
          actions: [
            TextButton(onPressed: () => Navigator.of(dialogContext).pop(false), child: const Text('Garder')),
            FilledButton(onPressed: () => Navigator.of(dialogContext).pop(true), child: const Text('Annuler')),
          ],
        ),
      );
      if (confirmed == true) await notifier.cancel();
    }

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.screen, AppSpacing.lg, AppSpacing.screen, AppSpacing.xxl),
            children: [
              if (order.expiresAt case final expiresAt?) ...[
                _Countdown(expiresAt: expiresAt, onEnded: notifier.onCountdownEnded),
                const SizedBox(height: AppSpacing.lg),
              ],
              if (state.notConfirmedYet) ...[
                _Banner(
                  color: AppColors.infoSoft,
                  textColor: AppColors.info,
                  message:
                      "Nous n'avons pas encore la confirmation du paiement. Si vous avez payé, "
                      'touchez « Vérifier le paiement » dans quelques instants.',
                ),
                const SizedBox(height: AppSpacing.md),
              ],
              if (state.error case final error?) ...[
                _Banner(color: AppColors.errorSoft, textColor: AppColors.error, message: error.userMessage),
                const SizedBox(height: AppSpacing.md),
              ],
              ClipRRect(
                borderRadius: AppRadius.mdAll,
                child: SizedBox(
                  height: AppSizes.avatarLg * 2,
                  width: double.infinity,
                  child: AppNetworkImage(url: order.event.coverUrl),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(order.event.title, style: text.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
              Text(
                '${formatEventWhen(order.event.startsAt, order.event.endsAt)} · ${order.event.venueName}',
                style: text.bodyMedium?.copyWith(color: AppColors.textSecondary),
              ),
              const SizedBox(height: AppSpacing.lg),
              for (final item in order.items)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${item.quantity} × ${item.ticketTypeName}', style: text.bodyMedium),
                            if (item.attendeeNames case final names? when names.isNotEmpty)
                              Text(names.join(', '), style: text.bodySmall?.copyWith(color: AppColors.textSecondary)),
                          ],
                        ),
                      ),
                      Text(formatFcfa(item.lineTotal), style: text.bodyMedium),
                    ],
                  ),
                ),
              const Divider(color: AppColors.divider),
              Row(
                children: [
                  Expanded(child: Text('Total', style: text.titleMedium)),
                  Text(formatFcfa(order.subtotal), style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                ],
              ),
            ],
          ),
        ),
        DetailActionBar(
          actions: [
            OutlinedButton(onPressed: confirmCancel, child: const Text('Annuler')),
            FilledButton(
              onPressed: state.notConfirmedYet ? notifier.confirm : notifier.pay,
              child: Text(state.notConfirmedYet ? 'Vérifier le paiement' : 'Payer ${formatFcfa(order.subtotal)}'),
            ),
          ],
        ),
      ],
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({required this.color, required this.textColor, required this.message});

  final Color color;
  final Color textColor;
  final String message;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(AppSpacing.md),
    decoration: BoxDecoration(color: color, borderRadius: AppRadius.mdAll),
    child: Text(message, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: textColor)),
  );
}

/// « Places réservées encore 12:34 » ; prévient une seule fois à zéro.
class _Countdown extends StatefulWidget {
  const _Countdown({required this.expiresAt, required this.onEnded});

  final DateTime expiresAt;
  final Future<void> Function() onEnded;

  @override
  State<_Countdown> createState() => _CountdownState();
}

class _CountdownState extends State<_Countdown> {
  Timer? _timer;
  bool _ended = false;

  Duration get _left {
    final left = widget.expiresAt.difference(DateTime.now().toUtc());
    return left.isNegative ? Duration.zero : left;
  }

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {});
      if (_left == Duration.zero && !_ended) {
        _ended = true;
        _timer?.cancel();
        widget.onEnded();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final left = _left;
    final minutes = left.inMinutes.toString().padLeft(2, '0');
    final seconds = (left.inSeconds % 60).toString().padLeft(2, '0');
    final urgent = left.inMinutes < 2;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: urgent ? AppColors.errorSoft : AppColors.warningSoft,
        borderRadius: AppRadius.mdAll,
      ),
      child: Row(
        children: [
          Icon(Icons.timer_outlined, color: urgent ? AppColors.error : AppColors.warning),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              'Places réservées encore $minutes:$seconds',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class _Outcome extends StatelessWidget {
  const _Outcome({
    required this.icon,
    required this.color,
    required this.title,
    required this.message,
    required this.primaryLabel,
    this.onPrimary,
    this.secondaryLabel,
    this.onSecondary,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String message;
  final String primaryLabel;
  final VoidCallback? onPrimary;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: AppSizes.avatarLg, color: color),
            const SizedBox(height: AppSpacing.lg),
            Text(
              title,
              textAlign: TextAlign.center,
              style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              message,
              textAlign: TextAlign.center,
              style: text.bodyMedium?.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: AppSpacing.xl),
            SizedBox(
              width: double.infinity,
              child: FilledButton(onPressed: onPrimary, child: Text(primaryLabel)),
            ),
            if (secondaryLabel != null) TextButton(onPressed: onSecondary, child: Text(secondaryLabel!)),
          ],
        ),
      ),
    );
  }
}
