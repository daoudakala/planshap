import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_ui/planshap_ui.dart';

import '../../../router/access.dart';
import '../../../shared/formatting.dart';
import '../../../shared/system_screens.dart';
import '../application/organizer_editor.dart';
import 'organizer_home_screen.dart';

/// /o/:orgId/team : membres de l'équipe. Ajout : propriétaire (tous rôles) ou gestionnaire
/// (contrôleurs) ; rôle et retrait : propriétaire ; chacun peut quitter l'équipe.
class TeamScreen extends StatelessWidget {
  const TeamScreen({super.key, required this.organizerId});

  final String organizerId;

  @override
  Widget build(BuildContext context) => OrganizerLoader(
    organizerId: organizerId,
    title: 'Équipe',
    builder: (context, organizer) => _Team(organizer: organizer),
  );
}

class _Team extends ConsumerWidget {
  const _Team({required this.organizer});

  final OrganizerBusiness organizer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(organizerMembersProvider(organizer.id));
    final members = async.value;
    final role = organizer.myRole;
    final myId = switch (ref.watch(sessionProvider)) {
      SessionSignedIn(:final user) => user.id,
      _ => null,
    };

    ref.listen(organizerEditorProvider.select((s) => s.message), (_, message) {
      if (message != null) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
    });

    Widget body;
    if (members != null) {
      body = ListView.separated(
        padding: const EdgeInsets.fromLTRB(AppSpacing.xl, 0, AppSpacing.xl, AppSpacing.xxl),
        itemCount: members.length,
        separatorBuilder: (_, _) => const Divider(height: 1),
        itemBuilder: (_, index) => _MemberTile(
          organizer: organizer,
          member: members[index],
          isMe: members[index].userId == myId,
        ),
      );
    } else if (async.hasError) {
      final error = async.error;
      body = ErrorState(
        message: error is ApiException ? error.userMessage : null,
        onRetry: () => ref.invalidate(organizerMembersProvider(organizer.id)),
      );
    } else {
      body = const Center(child: CircularProgressIndicator());
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(
          title: 'Équipe',
          subtitle: 'Propriétaires et gestionnaires gèrent les événements ; les contrôleurs scannent les billets.',
          actions: [
            if (role.canManage)
              FilledButton.icon(
                onPressed: () => showDialog<void>(
                  context: context,
                  builder: (_) => _AddMemberDialog(organizerId: organizer.id, ownerRights: role.isOwnerOrAdmin),
                ),
                icon: const Icon(Icons.person_add_alt_1_outlined),
                label: const Text('Ajouter un membre'),
              ),
          ],
        ),
        Expanded(
          child: Align(
            alignment: Alignment.topLeft,
            child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 900), child: body),
          ),
        ),
      ],
    );
  }
}

class _MemberTile extends ConsumerWidget {
  const _MemberTile({required this.organizer, required this.member, required this.isMe});

  final OrganizerBusiness organizer;
  final OrganizerMember member;
  final bool isMe;

  Future<bool> _confirm(BuildContext context, {required String title, required String message, required String action}) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Annuler')),
          FilledButton(onPressed: () => Navigator.of(context).pop(true), child: Text(action)),
        ],
      ),
    );
    return confirmed ?? false;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final owner = organizer.myRole.isOwnerOrAdmin;
    final busy = ref.watch(organizerEditorProvider.select((s) => s.busy));
    final controller = ref.read(organizerEditorProvider.notifier);

    Future<void> remove() async {
      final ok = await _confirm(
        context,
        title: isMe ? 'Quitter l’équipe ?' : 'Retirer ${member.fullName} ?',
        message: isMe
            ? 'Vous n’aurez plus accès à ${organizer.name}.'
            : '${member.fullName} n’aura plus accès à ${organizer.name}.',
        action: isMe ? 'Quitter' : 'Retirer',
      );
      if (!ok) return;
      final result = await controller.removeMember(organizer.id, member.userId);
      if (result != null && isMe && context.mounted) context.go(Routes.organizersList);
    }

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      leading: CircleAvatar(
        backgroundColor: AppColors.primarySoft,
        foregroundImage: member.avatarUrl == null ? null : NetworkImage(member.avatarUrl!),
        child: Text(
          member.fullName.isEmpty ? '?' : member.fullName.characters.first.toUpperCase(),
          style: const TextStyle(color: AppColors.primary),
        ),
      ),
      title: Text(
        isMe ? '${member.fullName} (vous)' : member.fullName,
        style: text.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        [member.phone, ?member.email, 'depuis le ${formatDate(member.createdAt)}'].join(' · '),
        style: text.bodySmall?.copyWith(color: AppColors.textSecondary),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (owner && !isMe)
            DropdownButton<OrganizerMemberRole>(
              value: member.role,
              underline: const SizedBox.shrink(),
              onChanged: busy
                  ? null
                  : (value) {
                      if (value != null && value != member.role) {
                        controller.changeRole(organizer.id, member.userId, value);
                      }
                    },
              items: [
                for (final value in OrganizerMemberRole.values)
                  DropdownMenuItem(value: value, child: Text(value.label)),
              ],
            )
          else
            member.role == OrganizerMemberRole.owner
                ? StatusBadge(label: member.role.label, tone: BadgeTone.brand, dense: true)
                : StatusBadge(label: member.role.label, dense: true),
          if (isMe || owner)
            IconButton(
              tooltip: isMe ? 'Quitter l’équipe' : 'Retirer',
              onPressed: busy ? null : remove,
              icon: Icon(isMe ? Icons.logout : Icons.person_remove_outlined),
            ),
        ],
      ),
    );
  }
}

class _AddMemberDialog extends ConsumerStatefulWidget {
  const _AddMemberDialog({required this.organizerId, required this.ownerRights});

  final String organizerId;

  /// Propriétaire : tous les rôles ; gestionnaire : contrôleurs uniquement.
  final bool ownerRights;

  @override
  ConsumerState<_AddMemberDialog> createState() => _AddMemberDialogState();
}

class _AddMemberDialogState extends ConsumerState<_AddMemberDialog> {
  final _identifier = TextEditingController();
  OrganizerMemberRole _role = OrganizerMemberRole.controller;
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _identifier.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    final identifier = _identifier.text.trim();
    if (identifier.length < 3) {
      setState(() => _error = 'Téléphone ou e-mail du compte PLAN SHAP');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(businessOrganizersRepositoryProvider).addMember(
        widget.organizerId,
        identifier: identifier,
        role: _role,
      );
      ref.invalidate(organizerMembersProvider(widget.organizerId));
      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Membre ajouté à l’équipe.')));
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error.userMessage);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final roles = widget.ownerRights ? OrganizerMemberRole.values : const [OrganizerMemberRole.controller];
    return AlertDialog(
      title: const Text('Ajouter un membre'),
      content: SizedBox(
        width: 420,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('La personne doit déjà avoir un compte PLAN SHAP (application mobile).'),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: _identifier,
              autofocus: true,
              decoration: InputDecoration(
                labelText: 'Téléphone ou e-mail',
                hintText: '+225 07… ou nom@exemple.com',
                errorText: _error,
              ),
              onSubmitted: (_) => _busy ? null : _add(),
            ),
            const SizedBox(height: AppSpacing.md),
            DropdownButtonFormField<OrganizerMemberRole>(
              initialValue: _role,
              decoration: const InputDecoration(labelText: 'Rôle'),
              items: [for (final value in roles) DropdownMenuItem(value: value, child: Text(value.label))],
              onChanged: (value) => setState(() => _role = value ?? _role),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: _busy ? null : () => Navigator.of(context).pop(), child: const Text('Annuler')),
        FilledButton(onPressed: _busy ? null : _add, child: Text(_busy ? 'Ajout…' : 'Ajouter')),
      ],
    );
  }
}