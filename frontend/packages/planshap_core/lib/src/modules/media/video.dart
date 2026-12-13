/// Vidéo de présentation d'un lieu, d'un événement ou d'une annonce (media/schemas.VideoFields) :
/// MP4 (H.264) seulement, 1 min 30 et 60 Mo au plus. URL et durée vont toujours ensemble.
class PresentationVideo {
  const PresentationVideo({required this.url, required this.durationSeconds});

  /// Champs `video_url` / `video_duration_seconds` d'une fiche ; null si l'un manque.
  static PresentationVideo? fromFields(String? url, int? durationSeconds) =>
      url == null || url.isEmpty || durationSeconds == null
      ? null
      : PresentationVideo(url: url, durationSeconds: durationSeconds);

  static const maxSeconds = 90;
  static const maxBytes = 60 * 1024 * 1024;
  static const contentType = 'video/mp4';
  static const extensions = ['mp4'];

  final String url;
  final int durationSeconds;

  /// « 1:24 ».
  String get durationLabel => formatVideoDuration(durationSeconds);

  /// Corps envoyé avec la fiche ; null = vidéo retirée.
  static Map<String, Object?> toFields(PresentationVideo? video) => {
    'video_url': video?.url,
    'video_duration_seconds': video?.durationSeconds,
  };

  @override
  bool operator ==(Object other) =>
      other is PresentationVideo && other.url == url && other.durationSeconds == durationSeconds;

  @override
  int get hashCode => Object.hash(url, durationSeconds);

  @override
  String toString() => 'PresentationVideo($url, ${durationSeconds}s)';
}

/// Durée lisible : 84 → « 1:24 », 9 → « 0:09 ».
String formatVideoDuration(int seconds) {
  final safe = seconds < 0 ? 0 : seconds;
  return '${safe ~/ 60}:${(safe % 60).toString().padLeft(2, '0')}';
}

/// Durée lue par le navigateur ou le lecteur (secondes, éventuellement décimales) → secondes entières
/// envoyées au backend ; null si la durée est inconnue ou au-delà de 1 min 30.
int? acceptedVideoSeconds(double seconds) {
  if (seconds.isNaN || seconds.isInfinite || seconds <= 0) return null;
  final rounded = seconds.round().clamp(1, 1 << 30);
  return rounded > PresentationVideo.maxSeconds ? null : rounded;
}
