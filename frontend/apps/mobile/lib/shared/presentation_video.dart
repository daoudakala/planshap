import 'package:flutter/material.dart';
import 'package:planshap_core/planshap_core.dart';
import 'package:planshap_ui/planshap_ui.dart';
import 'package:video_player/video_player.dart';

import 'detail_scaffold.dart';

/// Section « Vidéo » d'une fiche : affiche (couverture, affiche ou visuel), bouton lecture, durée.
/// Rien n'est téléchargé avant l'appui (données mobiles) ; lecture en plein écran.
class PresentationVideoSection extends StatelessWidget {
  const PresentationVideoSection({super.key, required this.video, this.posterUrl, this.title});

  final PresentationVideo video;

  /// Image affichée avant la lecture (couverture du lieu, affiche, visuel de l'annonce).
  final String? posterUrl;

  /// Titre affiché dans le lecteur.
  final String? title;

  void _open(BuildContext context) => Navigator.of(context, rootNavigator: true).push(
    MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (_) => VideoPlayerScreen(url: video.url, title: title),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final poster = posterUrl;
    return DetailSection(
      title: 'Vidéo',
      child: Semantics(
        button: true,
        label: 'Lire la vidéo, ${video.durationLabel}',
        child: GestureDetector(
          onTap: () => _open(context),
          child: AspectRatio(
            aspectRatio: 16 / 9,
            child: ClipRRect(
              borderRadius: AppRadius.mdAll,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (poster != null)
                    Image.network(
                      poster,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const ColoredBox(color: Colors.black87),
                    )
                  else
                    const ColoredBox(color: Colors.black87),
                  const ColoredBox(color: Colors.black38),
                  Center(
                    child: Container(
                      width: 64,
                      height: 64,
                      decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                      child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 40),
                    ),
                  ),
                  Positioned(
                    right: AppSpacing.sm,
                    bottom: AppSpacing.sm,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xxs),
                      decoration: BoxDecoration(color: Colors.black54, borderRadius: AppRadius.mdAll),
                      child: Text(video.durationLabel, style: text.labelMedium?.copyWith(color: Colors.white)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Lecteur plein écran : lecture / pause au toucher, barre de progression déplaçable, fermeture.
class VideoPlayerScreen extends StatefulWidget {
  const VideoPlayerScreen({super.key, required this.url, this.title});

  final String url;
  final String? title;

  @override
  State<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<VideoPlayerScreen> {
  VideoPlayerController? _controller;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.networkUrl(Uri.parse(widget.url));
    _start(_controller!);
  }

  Future<void> _start(VideoPlayerController controller) async {
    try {
      await controller.initialize();
      if (!mounted) return;
      controller.addListener(_onTick);
      await controller.play();
      if (mounted) setState(() {});
    } on Object {
      if (mounted) setState(() => _failed = true);
    }
  }

  /// Nouvel essai après une erreur (réseau coupé…).
  Future<void> _retry() async {
    final previous = _controller;
    final controller = VideoPlayerController.networkUrl(Uri.parse(widget.url));
    setState(() {
      _controller = controller;
      _failed = false;
    });
    previous?.removeListener(_onTick);
    await previous?.dispose();
    await _start(controller);
  }

  void _onTick() {
    final controller = _controller;
    if (controller == null || !mounted) return;
    if (controller.value.hasError && !_failed) setState(() => _failed = true);
    // Rafraîchit l'icône lecture / pause et le temps écoulé
    setState(() {});
  }

  void _toggle() {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;
    final value = controller.value;
    if (value.isPlaying) {
      controller.pause();
    } else {
      // Terminée : on repart du début
      if (value.position >= value.duration) controller.seekTo(Duration.zero);
      controller.play();
    }
  }

  @override
  void dispose() {
    _controller?.removeListener(_onTick);
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final controller = _controller;
    final value = controller?.value;
    final ready = value != null && value.isInitialized;

    final Widget body;
    if (_failed) {
      body = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline, color: Colors.white70, size: 40),
          const SizedBox(height: AppSpacing.sm),
          Text('Lecture impossible. Vérifiez votre connexion.', style: text.bodyMedium?.copyWith(color: Colors.white)),
          const SizedBox(height: AppSpacing.md),
          OutlinedButton(
            onPressed: _retry,
            style: OutlinedButton.styleFrom(foregroundColor: Colors.white),
            child: const Text('Réessayer'),
          ),
        ],
      );
    } else if (!ready) {
      body = const CircularProgressIndicator(color: Colors.white);
    } else {
      body = GestureDetector(
        onTap: _toggle,
        child: Stack(
          alignment: Alignment.center,
          children: [
            AspectRatio(aspectRatio: value.aspectRatio, child: VideoPlayer(controller!)),
            if (!value.isPlaying)
              Container(
                width: 72,
                height: 72,
                decoration: const BoxDecoration(color: Colors.black54, shape: BoxShape.circle),
                child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 48),
              ),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: widget.title == null ? null : Text(widget.title!, maxLines: 1, overflow: TextOverflow.ellipsis),
        leading: IconButton(
          tooltip: 'Fermer',
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(child: Center(child: body)),
            if (ready && !_failed)
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.md),
                child: Row(
                  children: [
                    IconButton(
                      tooltip: value.isPlaying ? 'Pause' : 'Lecture',
                      color: Colors.white,
                      icon: Icon(value.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded),
                      onPressed: _toggle,
                    ),
                    Expanded(
                      child: VideoProgressIndicator(
                        controller!,
                        allowScrubbing: true,
                        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                        colors: const VideoProgressColors(
                          playedColor: AppColors.primary,
                          bufferedColor: Colors.white38,
                          backgroundColor: Colors.white12,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      '${formatVideoDuration(value.position.inSeconds)} / ${formatVideoDuration(value.duration.inSeconds)}',
                      style: text.labelMedium?.copyWith(color: Colors.white),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
