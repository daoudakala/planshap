import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_ui/planshap_ui.dart';

import '../../../shared/image_picker.dart';
import '../../../shared/image_upload_field.dart';

/// Galerie d'un lieu enregistré : ajout (plusieurs fichiers), ordre, suppression.
/// Chaque action est enregistrée immédiatement (routes /media du lieu).
class SpaceGallerySection extends ConsumerStatefulWidget {
  const SpaceGallerySection({super.key, required this.spaceId, required this.initial});

  /// Limite affichée (le backend refuse au-delà : gallery_full).
  static const maxPhotos = 20;

  final String spaceId;
  final List<SpaceMedia> initial;

  @override
  ConsumerState<SpaceGallerySection> createState() => _SpaceGallerySectionState();
}

class _SpaceGallerySectionState extends ConsumerState<SpaceGallerySection> {
  late List<SpaceMedia> _items = _sorted(widget.initial);
  bool _busy = false;
  String? _status;
  String? _error;

  static List<SpaceMedia> _sorted(List<SpaceMedia> items) =>
      [...items]..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

  BusinessSpacesRepository get _repository => ref.read(businessSpacesRepositoryProvider);

  Future<void> _run(Future<List<SpaceMedia>?> Function() action) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final result = await action();
      if (result != null && mounted) setState(() => _items = _sorted(result));
      ref.invalidate(mySpaceProvider(widget.spaceId));
      ref.invalidate(mySpacesProvider);
    } on ImagePickException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error.userMessage);
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
          _status = null;
        });
      }
    }
  }

  Future<void> _add() => _run(() async {
    final images = await pickImages(multiple: true);
    final room = SpaceGallerySection.maxPhotos - _items.length;
    final selected = images.take(room).toList();
    List<SpaceMedia>? result;
    for (var i = 0; i < selected.length; i++) {
      if (mounted) setState(() => _status = 'Envoi ${i + 1} / ${selected.length}…');
      final uploaded = await ref
          .read(mediaRepositoryProvider)
          .upload(bytes: selected[i].bytes, type: selected[i].type, purpose: MediaPurpose.spaceGallery);
      result = await _repository.addMedia(widget.spaceId, url: uploaded.publicUrl);
      if (mounted) setState(() => _items = _sorted(result!));
    }
    if (images.length > room && mounted) {
      _error = '${images.length - room} photo(s) ignorée(s) : ${SpaceGallerySection.maxPhotos} au maximum.';
    }
    return result;
  });

  Future<void> _move(int index, int delta) {
    final ids = [for (final media in _items) media.id];
    final moved = ids.removeAt(index);
    ids.insert(index + delta, moved);
    return _run(() => _repository.reorderMedia(widget.spaceId, ids));
  }

  Future<void> _delete(SpaceMedia media) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Supprimer cette photo ?'),
        content: const Text('Elle sera retirée de la fiche publique.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(false), child: const Text('Annuler')),
          FilledButton(onPressed: () => Navigator.of(dialogContext).pop(true), child: const Text('Supprimer')),
        ],
      ),
    );
    if (confirmed != true) return;
    await _run(() => _repository.deleteMedia(widget.spaceId, media.id));
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final full = _items.length >= SpaceGallerySection.maxPhotos;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Galerie (${_items.length} / ${SpaceGallerySection.maxPhotos})',
                style: text.titleSmall?.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
            OutlinedButton.icon(
              onPressed: _busy || full ? null : _add,
              icon: const Icon(Icons.add_photo_alternate_outlined),
              label: const Text('Ajouter des photos'),
            ),
          ],
        ),
        Text(
          'Enregistrées aussitôt. Utilisez les flèches pour choisir l’ordre d’affichage.',
          style: text.bodySmall?.copyWith(color: AppColors.textSecondary),
        ),
        if (_busy) ...[
          const SizedBox(height: AppSpacing.sm),
          const LinearProgressIndicator(),
          if (_status != null) Text(_status!, style: text.bodySmall),
        ],
        if (_error != null) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(_error!, style: text.bodySmall?.copyWith(color: Theme.of(context).colorScheme.error)),
        ],
        const SizedBox(height: AppSpacing.md),
        if (_items.isEmpty)
          Text('Aucune photo pour l’instant.', style: text.bodyMedium?.copyWith(color: AppColors.textSecondary))
        else
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.md,
            children: [
              for (var i = 0; i < _items.length; i++)
                SizedBox(
                  width: 180,
                  child: Column(
                    children: [
                      ImagePreview(url: _items[i].url, aspectRatio: 4 / 3),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          IconButton(
                            tooltip: 'Avancer',
                            icon: const Icon(Icons.arrow_back),
                            onPressed: _busy || i == 0 ? null : () => _move(i, -1),
                          ),
                          IconButton(
                            tooltip: 'Supprimer',
                            icon: const Icon(Icons.delete_outline),
                            onPressed: _busy ? null : () => _delete(_items[i]),
                          ),
                          IconButton(
                            tooltip: 'Reculer',
                            icon: const Icon(Icons.arrow_forward),
                            onPressed: _busy || i == _items.length - 1 ? null : () => _move(i, 1),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
            ],
          ),
      ],
    );
  }
}
