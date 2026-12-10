import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_ui/planshap_ui.dart';

import '../../../shared/formatting.dart';
import '../application/scan_controller.dart';

/// Écran de contrôle d'un événement (/scan/:eventId).
class ScannerScreen extends ConsumerStatefulWidget {
  const ScannerScreen({super.key, required this.eventId, this.title});

  final String eventId;
  final String? title;

  @override
  ConsumerState<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends ConsumerState<ScannerScreen> {
  final _camera = MobileScannerController(formats: const [BarcodeFormat.qrCode]);
  bool _torchOn = false;

  @override
  void dispose() {
    _camera.dispose();
    super.dispose();
  }

  Future<void> _onDetect(BarcodeCapture capture) async {
    final raw = capture.barcodes.isEmpty ? null : capture.barcodes.first.rawValue;
    if (raw == null) return;
    final display = await ref.read(scanControllerProvider(widget.eventId).notifier).scan(raw);
    if (display == null) return;
    switch (display.result) {
      case ScanResult.granted:
        await HapticFeedback.lightImpact();
      case ScanResult.alreadyUsed:
        await HapticFeedback.mediumImpact();
        await Future<void>.delayed(const Duration(milliseconds: 120));
        await HapticFeedback.mediumImpact();
      default:
        await HapticFeedback.heavyImpact();
    }
  }

  Future<void> _toggleTorch() async {
    await _camera.toggleTorch();
    if (mounted) setState(() => _torchOn = !_torchOn);
  }

  @override
  Widget build(BuildContext context) {
    final provider = scanControllerProvider(widget.eventId);
    final state = ref.watch(provider);
    final notifier = ref.read(provider.notifier);
    final text = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.textPrimary,
      appBar: AppBar(
        backgroundColor: AppColors.textPrimary,
        foregroundColor: AppColors.textOnDark,
        title: Text(widget.title ?? 'Contrôle'),
      ),
      body: Column(
        children: [
          _StatusBar(state: state),
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                MobileScanner(controller: _camera, onDetect: _onDetect),
                Center(
                  child: Container(
                    width: 240,
                    height: 240,
                    decoration: BoxDecoration(
                      borderRadius: AppRadius.xlAll,
                      border: Border.all(color: AppColors.textOnDark, width: 3),
                    ),
                  ),
                ),
                if (state.processing) const Center(child: CircularProgressIndicator(color: AppColors.textOnDark)),
                if (state.notice case final notice?)
                  Positioned(
                    top: AppSpacing.md,
                    left: AppSpacing.md,
                    right: AppSpacing.md,
                    child: Container(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: const BoxDecoration(color: AppColors.warningSoft, borderRadius: AppRadius.mdAll),
                      child: Text(notice, style: text.bodySmall),
                    ),
                  ),
                if (state.last case final last?)
                  Positioned(
                    left: AppSpacing.md,
                    right: AppSpacing.md,
                    bottom: AppSpacing.md,
                    child: _ResultCard(last),
                  ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _Action(icon: _torchOn ? Icons.flash_on : Icons.flash_off, label: 'Lampe', onTap: _toggleTorch),
                  _Action(
                    icon: Icons.door_front_door_outlined,
                    label: state.gate ?? 'Porte',
                    onTap: () => _editGate(context, state.gate, notifier.setGate),
                  ),
                  _Action(
                    icon: Icons.download_outlined,
                    label: state.downloading ? 'Mise à jour…' : 'Liste',
                    onTap: state.downloading ? null : notifier.downloadManifest,
                  ),
                  _Action(
                    icon: Icons.sync,
                    label: state.pending > 0 ? 'Sync (${state.pending})' : 'Sync',
                    onTap: () => _openSync(context),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _editGate(BuildContext context, String? current, void Function(String?) onSave) async {
    final controller = TextEditingController(text: current ?? '');
    final value = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Porte ou entrée'),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLength: 50,
          decoration: const InputDecoration(hintText: 'Ex. Porte A, Entrée VIP'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(''), child: const Text('Aucune')),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(controller.text),
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (value != null) onSave(value);
  }

  Future<void> _openSync(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (_) => _SyncSheet(eventId: widget.eventId),
  );
}

class _StatusBar extends StatelessWidget {
  const _StatusBar({required this.state});

  final ScanSessionState state;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final (label, color) = switch (state) {
      ScanSessionState(syncing: true) => ('Synchronisation…', AppColors.info),
      ScanSessionState(online: true, pending: 0) => ('En ligne', AppColors.success),
      ScanSessionState(online: true) => ('En ligne · ${state.pending} à synchroniser', AppColors.warning),
      ScanSessionState(pending: 0) => ('Hors ligne', AppColors.warning),
      _ => ('Hors ligne · ${state.pending} à synchroniser', AppColors.warning),
    };

    return Container(
      color: AppColors.textPrimary,
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.sm),
      child: Row(
        children: [
          Icon(Icons.circle, size: AppSpacing.sm, color: color),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Text(label, style: text.labelMedium?.copyWith(color: AppColors.textOnDark)),
          ),
          Text(
            state.ready ? 'Entrés ${state.entered} / ${state.ticketCount}' : 'Liste non téléchargée',
            style: text.labelMedium?.copyWith(color: AppColors.textOnDark, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard(this.display);

  final ScanDisplay display;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final (color, icon) = switch (display.result) {
      ScanResult.granted => (AppColors.success, Icons.check_circle_rounded),
      ScanResult.alreadyUsed => (AppColors.warning, Icons.error_rounded),
      _ => (AppColors.error, Icons.cancel_rounded),
    };
    final firstUsedAt = display.firstUsedAt;
    final holder = display.attendeeName;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(color: color, borderRadius: AppRadius.xlAll, boxShadow: AppShadows.raised),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: AppSizes.avatarLg, color: AppColors.textOnDark),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: DefaultTextStyle.merge(
              style: const TextStyle(color: AppColors.textOnDark),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    display.message,
                    style: text.titleLarge?.copyWith(color: AppColors.textOnDark, fontWeight: FontWeight.w700),
                  ),
                  if (display.ticketTypeName != null || holder != null)
                    Text(
                      [?display.ticketTypeName, ?holder].join(' · '),
                      style: text.bodyLarge?.copyWith(color: AppColors.textOnDark),
                    ),
                  if (display.code case final code?)
                    Text(code, style: text.bodySmall?.copyWith(color: AppColors.textOnDark)),
                  if (display.result == ScanResult.alreadyUsed && firstUsedAt != null)
                    Text(
                      'Premier passage à ${formatHour(firstUsedAt)}'
                      '${display.firstUsedBy == null ? '' : ' par ${display.firstUsedBy}'}',
                      style: text.bodySmall?.copyWith(color: AppColors.textOnDark),
                    ),
                  if (display.offline)
                    Padding(
                      padding: const EdgeInsets.only(top: AppSpacing.xs),
                      child: Text(
                        'Décidé hors ligne · confirmé à la synchronisation',
                        style: text.labelSmall?.copyWith(color: AppColors.textOnDark),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Action extends StatelessWidget {
  const _Action({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: AppRadius.mdAll,
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: onTap == null ? AppColors.textTertiary : AppColors.textOnDark),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(color: AppColors.textOnDark),
          ),
        ],
      ),
    ),
  );
}

class _SyncSheet extends ConsumerWidget {
  const _SyncSheet({required this.eventId});

  final String eventId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = scanControllerProvider(eventId);
    final state = ref.watch(provider);
    final notifier = ref.read(provider.notifier);
    final text = Theme.of(context).textTheme;
    final manifestAt = state.manifestAt;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.screen, 0, AppSpacing.screen, AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Synchronisation', style: text.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: AppSpacing.sm),
            Text(
              state.pending == 0
                  ? 'Tous les scans sont synchronisés.'
                  : '${state.pending} scan${state.pending > 1 ? 's' : ''} en attente d\'envoi.',
              style: text.bodyMedium,
            ),
            Text(
              manifestAt == null
                  ? "Liste des billets : non téléchargée."
                  : 'Liste des billets : ${state.ticketCount} billets, mise à jour le '
                        '${formatDayMonth(manifestAt)} à ${formatHour(manifestAt)}.',
              style: text.bodySmall?.copyWith(color: AppColors.textSecondary),
            ),
            if (state.notice case final notice?) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(notice, style: text.bodySmall?.copyWith(color: AppColors.warning)),
            ],
            const SizedBox(height: AppSpacing.md),
            FilledButton.icon(
              onPressed: state.syncing || state.pending == 0 ? null : notifier.sync,
              icon: const Icon(Icons.sync),
              label: Text(state.syncing ? 'Synchronisation…' : 'Synchroniser maintenant'),
            ),
            OutlinedButton.icon(
              onPressed: state.downloading ? null : notifier.downloadManifest,
              icon: const Icon(Icons.download_outlined),
              label: Text(state.downloading ? 'Téléchargement…' : 'Mettre à jour la liste des billets'),
            ),
            if (state.conflicts.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.lg),
              Text(
                'Conflits (${state.conflicts.length})',
                style: text.titleMedium?.copyWith(fontWeight: FontWeight.w600, color: AppColors.error),
              ),
              Text(
                'Billets acceptés hors ligne alors qu\'ils avaient déjà été utilisés ailleurs.',
                style: text.bodySmall?.copyWith(color: AppColors.textSecondary),
              ),
              const SizedBox(height: AppSpacing.sm),
              ConstrainedBox(
                constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.3),
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    for (final conflict in state.conflicts)
                      ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.warning_amber_rounded, color: AppColors.error),
                        title: Text(conflict.message),
                        subtitle: Text(conflict.result.label),
                      ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
