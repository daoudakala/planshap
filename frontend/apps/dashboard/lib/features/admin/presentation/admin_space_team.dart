import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_ui/planshap_ui.dart';

import '../../../shared/formatting.dart';
import 'admin_widgets.dart';

/// Équipe d'un lieu (fiche de contrôle) : propriétaires d'abord ; rôle modifiable, retrait,
/// ajout d'un compte Établissement. Toujours au moins un propriétaire (refus last_owner du backend).
class AdminSpaceTeam extends ConsumerWidget {
  const AdminSpaceTeam({super.key, required this.spaceId});

  final String spaceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(adminSpaceManagersProvider(spaceId));
    final managers = async.value;
    final text = Theme.of(context).textTheme;
    final muted = text.bodySmall?.copyWith(color: AppColors.textSecondary);

    Future<void> setRole(SpaceManagerItem manager, SpaceManagerRole role) => runAdminAction(
      context,
      ref,
      action: (r) => r.setSpaceManager(spaceId, manager.userId, role),
      success: '${manager.fullName} est maintenant ${role.label.toLowerCase()}.',
      spaceId: spaceId,
    );

    Future<void> remove(SpaceManagerItem manager) async {
      final ok = await confirmAdminAction(
        context,
        title: 'Retirer ${manager.fullName} ?',
        message: 'Ce compte ne pourra plus gérer ce lieu depuis l’espace Business.',
        confirmLabel: 'Retirer',
        destructive: true,
      );
      if (ok && context.mounted) {
        await runAdminAction(
          context,
          ref,
          action: (r) => r.removeSpaceManager(spaceId, manager.userId),
          success: '${manager.fullName} a été retiré de l’équipe.',
          spaceId: spaceId,
        );
      }
    }

    Widget body;
    if (managers != null) {
      body = managers.isEmpty
          ? Text(
              'Aucun gestionnaire : ce lieu n’est rattaché à aucun compte Établissement. '
              'Ajoutez son propriétaire pour qu’il puisse gérer sa fiche.',
              style: muted,
            )
          : Column(
              children: [
                for (final manager in managers)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                manager.userStatus == UserStatus.active
                                    ? manager.fullName
                                    : '${manager.fullName} (compte ${manager.userStatus.label.toLowerCase()})',
                                style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                              ),
                              Text(
                                [manager.phone, ?manager.email, 'depuis le ${formatDate(manager.createdAt)}'].join(' · '),
                                style: muted,
                              ),
                            ],
                          ),
                        ),
                        SizedBox(
                          width: 160,
                          child: DropdownButtonFormField<SpaceManagerRole>(
                            key: ValueKey('${manager.userId}|${manager.role}'),
                            initialValue: manager.role == SpaceManagerRole.unknown ? null : manager.role,
                            isDense: true,
                            decoration: const InputDecoration(labelText: 'Rôle'),
                            items: [
                              for (final role in [SpaceManagerRole.owner, SpaceManagerRole.editor])
                                DropdownMenuItem(value: role, child: Text(role.label)),
                            ],
                            onChanged: (role) {
                              if (role != null && role != manager.role) setRole(manager, role);
                            },
                          ),
                        ),
                        IconButton(
                          tooltip: 'Retirer de l’équipe',
                          icon: const Icon(Icons.person_remove_outlined),
                          onPressed: () => remove(manager),
                        ),
                      ],
                    ),
                  ),
              ],
            );
    } else if (async.hasError) {
      final error = async.error;
      body = ErrorState(
        message: error is ApiException ? error.userMessage : null,
        onRetry: () => ref.invalidate(adminSpaceManagersProvider(spaceId)),
      );
    } else {
      body = const Center(child: CircularProgressIndicator());
    }

    return AdminCard(
      title: 'Équipe du lieu',
      trailing: TextButton.icon(
        onPressed: () async {
          final added = await showDialog<bool>(context: context, builder: (_) => _AddManagerDialog(spaceId: spaceId));
          if (added == true && context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Gestionnaire ajouté.')));
          }
        },
        icon: const Icon(Icons.person_add_alt_1_outlined),
        label: const Text('Ajouter'),
      ),
      children: [
        Text(
          'Pour changer de propriétaire : ajoutez le nouveau, puis retirez l’ancien.',
          style: muted,
        ),
        body,
      ],
    );
  }
}

/// Recherche d'un compte Établissement actif (nom, téléphone ou e-mail), choix du rôle, ajout.
class _AddManagerDialog extends ConsumerStatefulWidget {
  const _AddManagerDialog({required this.spaceId});

  final String spaceId;

  @override
  ConsumerState<_AddManagerDialog> createState() => _AddManagerDialogState();
}

class _AddManagerDialogState extends ConsumerState<_AddManagerDialog> {
  final _search = TextEditingController();
  Future<Paginated<User>>? _results;
  User? _selected;
  SpaceManagerRole _role = SpaceManagerRole.owner;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _find() {
    final q = _search.text.trim();
    if (q.length < 2) {
      setState(() => _error = 'Au moins 2 caractères');
      return;
    }
    setState(() {
      _error = null;
      _selected = null;
      _results = ref.read(adminModerationRepositoryProvider).searchSpaceManagers(q);
    });
  }

  Future<void> _add() async {
    final user = _selected;
    if (user == null || _busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(adminModerationRepositoryProvider).setSpaceManager(widget.spaceId, user.id, _role);
      ref.invalidate(adminSpaceManagersProvider(widget.spaceId));
      if (mounted) Navigator.of(context).pop(true);
    } on ApiException catch (error) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = error.userMessage;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final muted = text.bodySmall?.copyWith(color: AppColors.textSecondary);

    return AlertDialog(
      title: const Text('Ajouter un gestionnaire'),
      content: SizedBox(
        width: 520,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.md,
          children: [
            Text(
              'Seuls les comptes Établissement peuvent gérer un lieu. Le compte se crée dans l’application mobile.',
              style: muted,
            ),
            TextField(
              controller: _search,
              autofocus: true,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _find(),
              decoration: InputDecoration(
                labelText: 'Nom, téléphone ou e-mail',
                suffixIcon: IconButton(tooltip: 'Rechercher', icon: const Icon(Icons.search), onPressed: _find),
              ),
            ),
            if (_results != null)
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 260),
                child: FutureBuilder<Paginated<User>>(
                  future: _results,
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      final error = snapshot.error;
                      return Text(error is ApiException ? error.userMessage : 'Recherche impossible.');
                    }
                    final page = snapshot.data;
                    if (page == null) return const Center(child: CircularProgressIndicator());
                    if (page.items.isEmpty) {
                      return Text('Aucun compte Établissement ne correspond.', style: muted);
                    }
                    return ListView(
                      shrinkWrap: true,
                      children: [
                        for (final user in page.items)
                          ListTile(
                            dense: true,
                            selected: _selected?.id == user.id,
                            leading: Icon(
                              _selected?.id == user.id ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                            ),
                            title: Text(user.fullName),
                            subtitle: Text([user.phone, ?user.email].join(' · ')),
                            onTap: () => setState(() => _selected = user),
                          ),
                      ],
                    );
                  },
                ),
              ),
            SegmentedButton<SpaceManagerRole>(
              segments: [
                for (final role in [SpaceManagerRole.owner, SpaceManagerRole.editor])
                  ButtonSegment(value: role, label: Text(role.label)),
              ],
              selected: {_role},
              onSelectionChanged: (value) => setState(() => _role = value.first),
            ),
            if (_error != null) Text(_error!, style: text.bodyMedium?.copyWith(color: AppColors.error)),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: _busy ? null : () => Navigator.of(context).pop(false), child: const Text('Annuler')),
        FilledButton(onPressed: _selected == null || _busy ? null : _add, child: const Text('Ajouter')),
      ],
    );
  }
}