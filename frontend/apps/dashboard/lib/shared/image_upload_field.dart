import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_ui/planshap_ui.dart';

import 'image_picker.dart';

/// Aperçu d'une image distante (repli : icône).
class ImagePreview extends StatelessWidget {
  const ImagePreview({super.key, required this.url, required this.aspectRatio, this.icon = Icons.image_outlined});

  final String? url;
  final double aspectRatio;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final placeholder = ColoredBox(
      color: AppColors.primarySoft,
      child: Center(
        child: Icon(icon, color: AppColors.primary, size: AppSizes.avatarMd),
      ),
    );
    return AspectRatio(
      aspectRatio: aspectRatio,
      child: ClipRRect(
        borderRadius: AppRadius.mdAll,
        child: url == null
            ? placeholder
            : Image.network(url!, fit: BoxFit.cover, errorBuilder: (_, _, _) => placeholder),
      ),
    );
  }
}

/// Image unique (couverture, logo) : choix, envoi vers le stockage, aperçu.
/// L'URL n'est enregistrée dans la fiche qu'au clic sur « Enregistrer ».
class ImageUploadField extends ConsumerStatefulWidget {
  const ImageUploadField({
    super.key,
    required this.label,
    required this.purpose,
    required this.url,
    required this.onChanged,
    this.helper,
    this.aspectRatio = 16 / 9,
    this.previewWidth = 360,
    this.errorText,
  });

  final String label;
  final MediaPurpose purpose;
  final String? url;
  final ValueChanged<String?> onChanged;
  final String? helper;
  final double aspectRatio;
  final double previewWidth;
  final String? errorText;

  @override
  ConsumerState<ImageUploadField> createState() => _ImageUploadFieldState();
}

class _ImageUploadFieldState extends ConsumerState<ImageUploadField> {
  double? _progress;
  String? _error;

  bool get _uploading => _progress != null;

  Future<void> _pick() async {
    setState(() => _error = null);
    try {
      final images = await pickImages();
      if (images.isEmpty || !mounted) return;
      final image = images.first;
      setState(() => _progress = 0);
      final uploaded = await ref
          .read(mediaRepositoryProvider)
          .upload(
            bytes: image.bytes,
            type: image.type,
            purpose: widget.purpose,
            onProgress: (sent, total) {
              if (mounted && total > 0) setState(() => _progress = sent / total);
            },
          );
      widget.onChanged(uploaded.publicUrl);
    } on ImagePickException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error.userMessage);
    } finally {
      if (mounted) setState(() => _progress = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final error = _error ?? widget.errorText;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.label, style: text.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
        if (widget.helper != null)
          Text(widget.helper!, style: text.bodySmall?.copyWith(color: AppColors.textSecondary)),
        const SizedBox(height: AppSpacing.sm),
        SizedBox(
          width: widget.previewWidth,
          child: ImagePreview(url: widget.url, aspectRatio: widget.aspectRatio),
        ),
        if (_uploading) ...[
          const SizedBox(height: AppSpacing.sm),
          SizedBox(
            width: widget.previewWidth,
            child: LinearProgressIndicator(value: _progress),
          ),
        ],
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.sm,
          children: [
            OutlinedButton.icon(
              onPressed: _uploading ? null : _pick,
              icon: const Icon(Icons.upload_outlined),
              label: Text(widget.url == null ? 'Choisir une image' : 'Remplacer'),
            ),
            if (widget.url != null)
              TextButton(onPressed: _uploading ? null : () => widget.onChanged(null), child: const Text('Retirer')),
          ],
        ),
        if (error != null) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(error, style: text.bodySmall?.copyWith(color: Theme.of(context).colorScheme.error)),
        ],
      ],
    );
  }
}
