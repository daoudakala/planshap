import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_ui/planshap_ui.dart';

import '../../../router/access.dart';
import '../../../shared/system_screens.dart';
import '../../../shared/tab_link_bar.dart';

/// Onglets de la finance d'un organisateur (chacun a son adresse).
enum FinanceTab {
  overview('Vue d’ensemble', Icons.account_balance_wallet_outlined),
  ledger('Historique', Icons.receipt_long_outlined),
  withdrawals('Retraits', Icons.payments_outlined),
  payoutMethods('Moyens de retrait', Icons.credit_card_outlined);

  const FinanceTab(this.label, this.icon);
  final String label;
  final IconData icon;

  String location(String organizerId) => switch (this) {
    overview => Routes.organizerFinance(organizerId),
    ledger => Routes.organizerFinanceLedger(organizerId),
    withdrawals => Routes.organizerFinanceWithdrawals(organizerId),
    payoutMethods => Routes.organizerFinancePayoutMethods(organizerId),
  };
}

/// Propriétaire (ou admin) : seul à ajouter des moyens de retrait et à demander des retraits.
bool isFinanceOwner(WidgetRef ref, String organizerId) =>
    ref.watch(myOrganizerProvider(organizerId)).value?.myRole.isOwnerOrAdmin ?? false;

/// Page d'un onglet de la finance : en-tête, onglets, contenu.
class FinanceTabPage extends ConsumerWidget {
  const FinanceTabPage({
    super.key,
    required this.organizerId,
    required this.tab,
    required this.child,
    this.actions = const [],
  });

  final String organizerId;
  final FinanceTab tab;
  final Widget child;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final owner = isFinanceOwner(ref, organizerId);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(
          title: 'Finance',
          subtitle: owner
              ? 'Ventes, commission, fonds disponibles et retraits.'
              : 'Consultation : retraits et moyens de retrait sont gérés par le propriétaire.',
          actions: actions,
        ),
        TabLinkBar(
          tabs: [for (final t in FinanceTab.values) (label: t.label, icon: t.icon, location: t.location(organizerId))],
          current: tab.index,
        ),
        Expanded(child: child),
      ],
    );
  }
}

/// Affichage commun d'un chargement Riverpod (erreur avec « Réessayer », sinon indicateur).
Widget asyncBody<T>(AsyncValue<T> async, Widget Function(T value) builder, {required VoidCallback onRetry}) {
  final value = async.value;
  if (value != null) return builder(value);
  if (async.hasError) {
    final error = async.error;
    return ErrorState(message: error is ApiException ? error.userMessage : null, onRetry: onRetry);
  }
  return const Center(child: CircularProgressIndicator());
}