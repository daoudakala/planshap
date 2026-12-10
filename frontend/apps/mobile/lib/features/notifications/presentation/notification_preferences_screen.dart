import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_ui/planshap_ui.dart';
import '../application/push_service.dart';

/// Préférences de notification (GET / PATCH /me/notifications/preferences).
/// Chaque interrupteur s'enregistre immédiatement ; en cas d'échec, il revient en arrière.
class NotificationPreferencesScreen extends ConsumerStatefulWidget {
  const NotificationPreferencesScreen({super.key});

  @override
  ConsumerState<NotificationPreferencesScreen> createState() => _NotificationPreferencesScreenState();
}

class _NotificationPreferencesScreenState extends ConsumerState<NotificationPreferencesScreen> {
  NotificationPreferences? _prefs;
  ApiException? _loadError;
  bool _saving = false;

  NotificationsRepository get _repository => ref.read(notificationsRepositoryProvider);

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loadError = null);
    try {
      final prefs = await _repository.preferences();
      if (mounted) setState(() => _prefs = prefs);
    } on ApiException catch (error) {
      if (mounted) setState(() => _loadError = error);
    }
  }

  Future<void> _update(NotificationPreferences optimistic, NotificationPreferencesChange change) async {
    final previous = _prefs;
    setState(() {
      _prefs = optimistic;
      _saving = true;
    });
    try {
      final saved = await _repository.updatePreferences(change);
      if (mounted) setState(() => _prefs = saved);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _prefs = previous);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.userMessage)));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final prefs = _prefs;
    final text = Theme.of(context).textTheme;

    final Widget body;
    if (prefs == null) {
      body = _loadError == null ? const LoadingState() : ErrorState(message: _loadError!.userMessage, onRetry: _load);
    } else {
      Widget toggle(
        String title,
        String? subtitle,
        bool value,
        NotificationPreferences Function(bool) apply,
        NotificationPreferencesChange Function(bool) change,
      ) => SwitchListTile(
        contentPadding: AppSpacing.screenPadding,
        title: Text(title),
        subtitle: subtitle == null ? null : Text(subtitle),
        value: value,
        onChanged: _saving ? null : (v) => _update(apply(v), change(v)),
      );

      Widget section(String title) => Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.screen, AppSpacing.xl, AppSpacing.screen, AppSpacing.xs),
        child: Text(
          title.toUpperCase(),
          style: text.labelSmall?.copyWith(color: AppColors.textTertiary, letterSpacing: 1),
        ),
      );

      body = ListView(
        padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
        children: [
          section('Général'),
          const PushPermissionTile(),
          toggle(
            'Notifications push',
            'Alertes sur ce téléphone. Les notifications restent visibles dans l\'application.',
            prefs.pushEnabled,
            (v) => prefs.copyWith(pushEnabled: v),
            (v) => NotificationPreferencesChange(pushEnabled: v),
          ),
          section('Découverte'),
          toggle(
            'Nouveaux événements',
            'Selon mes centres d\'intérêt',
            prefs.newEvents,
            (v) => prefs.copyWith(newEvents: v),
            (v) => NotificationPreferencesChange(newEvents: v),
          ),
          toggle(
            'Événements près de moi',
            null,
            prefs.nearbyEvents,
            (v) => prefs.copyWith(nearbyEvents: v),
            (v) => NotificationPreferencesChange(nearbyEvents: v),
          ),
          toggle(
            'Rappels la veille',
            'Événements pour lesquels j\'ai un billet ou un favori',
            prefs.eventReminders,
            (v) => prefs.copyWith(eventReminders: v),
            (v) => NotificationPreferencesChange(eventReminders: v),
          ),
          toggle(
            'Changements d\'un événement suivi',
            'Horaire, lieu…',
            prefs.eventUpdates,
            (v) => prefs.copyWith(eventUpdates: v),
            (v) => NotificationPreferencesChange(eventUpdates: v),
          ),
          toggle(
            'Promotions',
            'Annonces des lieux que je suis',
            prefs.promotions,
            (v) => prefs.copyWith(promotions: v),
            (v) => NotificationPreferencesChange(promotions: v),
          ),
          toggle(
            'Nouveaux lieux',
            'Selon mes centres d\'intérêt',
            prefs.newSpaces,
            (v) => prefs.copyWith(newSpaces: v),
            (v) => NotificationPreferencesChange(newSpaces: v),
          ),
          section('Toujours actives'),
          const SwitchListTile(
            contentPadding: AppSpacing.screenPadding,
            title: Text('Billets et paiements'),
            subtitle: Text('Billets émis, paiement refusé'),
            value: true,
            onChanged: null,
          ),
          const SwitchListTile(
            contentPadding: AppSpacing.screenPadding,
            title: Text('Annulations et remboursements'),
            value: true,
            onChanged: null,
          ),
          const SwitchListTile(
            contentPadding: AppSpacing.screenPadding,
            title: Text('Espace pro'),
            subtitle: Text('Validation de vos lieux et événements, retraits'),
            value: true,
            onChanged: null,
          ),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Préférences de notification')),
      body: body,
    );
  }
}
