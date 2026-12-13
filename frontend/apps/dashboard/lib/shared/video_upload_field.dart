import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_ui/planshap_ui.dart';

import 'image_picker.dart';
import 'video_web.dart';

/// Vidéo de présentation (facultative) : choix d'un MP4, contrôle de la taille et de la durée
/// (lue par le navigateur), envoi vers le stockage. Enregistrée dans la fiche avec « Enregistrer ».
class VideoUploadField extends ConsumerStatefulWidget {
  const VideoUploadField({
    super.key,
    required this.purpose,
    required this.video,
    required this.onChanged,
    this.errorText,
  });

  final MediaPurpose purpose;
  final PresentationVideo? video;
  final ValueChanged<PresentationVideo?> onChanged;
  final String? errorText;

  @override
  ConsumerState<VideoUploadField> createState() => _VideoUploadFieldState();
}

class _VideoUploadFieldState extends ConsumerState<VideoUploadField> {
  String? _step;
  double? _progress;
  String? _error;

  bool get _busy => _step != null;

  Future<void> _pick() async {
    setState(() => _error = null);
    try {
      final picked = await pickVideo();
      if (picked == null || !mounted) return;

      setState(() => _step = 'Lecture de la vidéo…');
      final duration = await probeVideoDuration(picked.bytes);
      if (!mounted) return;
      if (duration == null) {
        setState(
          () => _error =
              '« ${picked.name} » n’est pas lisible par le navigateur : exportez-la en MP4 (H.264), '
              'par exemple avec HandBrake.',
        );
        return;
      }
      final seconds = acceptedVideoSeconds(duration);
      if (seconds == null) {
        setState(
          () => _error =
              'La vidéo dure ${formatVideoDuration(duration.round())} : 1 min 30 au maximum. Raccourcissez-la.',
        );
        return;
      }

      setState(() {
        _step = 'Envoi…';
        _progress = 0;
      });
      final uploaded = await ref
          .read(mediaRepositoryProvider)
          .uploadVideo(
            bytes: picked.bytes,
            purpose: widget.purpose,
            onProgress: (sent, total) {
              if (mounted && total > 0) setState(() => _progress = sent / total);
            },
          );
      widget.onChanged(PresentationVideo(url: uploaded.publicUrl, durationSeconds: seconds));
    } on ImagePickException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error.userMessage);
    } finally {
      if (mounted) {
        setState(() {
          _step = null;
          _progress = null;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final muted = text.bodySmall?.copyWith(color: AppColors.textSecondary);
    final error = _error ?? widget.errorText;
    final video = widget.video;
    final progress = _progress;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.sm,
      children: [
        Text('Vidéo de présentation (facultative)', style: text.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
        Text(
          'MP4 (H.264), 1 min 30 et 60 Mo au plus. Lue dans l’app à la demande, jamais automatiquement.',
          style: muted,
        ),
        Container(
          width: 360,
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.primarySoft,
            borderRadius: AppRadius.mdAll,
          ),
          child: Row(
            children: [
              Icon(
                video == null ? Icons.videocam_off_outlined : Icons.smart_display_outlined,
                color: AppColors.primary,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  video == null ? 'Aucune vidéo' : 'Vidéo · ${video.durationLabel}',
                  style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
              if (video != null)
                TextButton.icon(
                  onPressed: () => openInNewTab(video.url),
                  icon: const Icon(Icons.open_in_new, size: 18),
                  label: const Text('Voir'),
                ),
            ],
          ),
        ),
        if (_busy)
          SizedBox(
            width: 360,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.xs,
              children: [
                LinearProgressIndicator(value: progress),
                Text(progress == null ? _step! : '$_step ${(progress * 100).round()} %', style: muted),
              ],
            ),
          ),
        Wrap(
          spacing: AppSpacing.sm,
          children: [
            OutlinedButton.icon(
              onPressed: _busy ? null : _pick,
              icon: const Icon(Icons.upload_outlined),
              label: Text(video == null ? 'Choisir une vidéo' : 'Remplacer'),
            ),
            if (video != null)
              TextButton(onPressed: _busy ? null : () => widget.onChanged(null), child: const Text('Retirer')),
          ],
        ),
        if (error != null) Text(error, style: text.bodySmall?.copyWith(color: Theme.of(context).colorScheme.error)),
      ],
    );
  }
}

/// Lien « Vidéo · 1:24 » qui ouvre la vidéo de présentation dans un nouvel onglet (fiches de contrôle).
class VideoLink extends StatelessWidget {
  const VideoLink({super.key, required this.video});

  final PresentationVideo video;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerLeft,
    child: TextButton.icon(
      onPressed: () => openInNewTab(video.url),
      icon: const Icon(Icons.smart_display_outlined, size: 18),
      label: Text('Vidéo de présentation · ${video.durationLabel}'),
    ),
  );
}
