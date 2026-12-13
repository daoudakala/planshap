import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../errors/api_exception.dart';
import '../../network/api_client.dart';
import '../../providers.dart';
import 'models.dart';
import 'video.dart';

/// Envoi d'images et de vidéos : ticket (POST /media/uploads) → PUT direct vers le stockage → confirmation.
///
/// Le PUT part d'un client HTTP séparé : l'URL présignée est absolue (MinIO, R2) et ne doit
/// recevoir ni le jeton d'authentification ni les en-têtes de l'API.
class MediaRepository {
  MediaRepository(this._api, {Dio? uploadDio})
    : _uploadDio =
          uploadDio ??
          Dio(
            BaseOptions(
              connectTimeout: const Duration(seconds: 15),
              sendTimeout: const Duration(minutes: 2),
              receiveTimeout: const Duration(seconds: 30),
            ),
          );

  final ApiClient _api;
  final Dio _uploadDio;

  // --- Codes propres à l'envoi ---
  static const fileTooLarge = 'file_too_large';
  static const uploadFailed = 'upload_failed';

  /// Envoie l'image et renvoie son URL publique (à enregistrer dans la fiche).
  /// Toute erreur sort en ApiException (message affichable : `userMessage`).
  Future<UploadedMedia> upload({
    required Uint8List bytes,
    required ImageType type,
    required MediaPurpose purpose,
    ProgressCallback? onProgress,
    CancelToken? cancelToken,
  }) => _send(
    bytes: bytes,
    contentType: type.wire,
    purpose: purpose,
    label: 'Image',
    onProgress: onProgress,
    cancelToken: cancelToken,
  );

  /// Envoie une vidéo MP4 (usages `…Video`) ; même parcours, délai d'envoi plus long.
  Future<UploadedMedia> uploadVideo({
    required Uint8List bytes,
    required MediaPurpose purpose,
    ProgressCallback? onProgress,
    CancelToken? cancelToken,
  }) => _send(
    bytes: bytes,
    contentType: PresentationVideo.contentType,
    purpose: purpose,
    label: 'Vidéo',
    sendTimeout: const Duration(minutes: 20),
    onProgress: onProgress,
    cancelToken: cancelToken,
  );

  Future<UploadedMedia> _send({
    required Uint8List bytes,
    required String contentType,
    required MediaPurpose purpose,
    required String label,
    Duration? sendTimeout,
    ProgressCallback? onProgress,
    CancelToken? cancelToken,
  }) async {
    final ticket = await _api.post<UploadTicket>(
      '/media/uploads',
      body: {'purpose': purpose.wire, 'content_type': contentType, 'size_bytes': bytes.length},
      parse: (json) => UploadTicket.fromJson(json! as Map<String, dynamic>),
      cancelToken: cancelToken,
    );

    if (bytes.length > ticket.maxSizeBytes) {
      throw ApiException(
        code: fileTooLarge,
        message:
            '$label trop lourde (${formatFileSize(bytes.length)}) : ${formatFileSize(ticket.maxSizeBytes)} au maximum.',
        statusCode: 413,
      );
    }

    try {
      await _uploadDio.request<void>(
        ticket.uploadUrl,
        data: Stream<List<int>>.value(bytes),
        options: Options(
          method: ticket.method,
          contentType: contentType,
          sendTimeout: sendTimeout,
          headers: {
            ...ticket.headers,
            // Le navigateur calcule lui-même la longueur (en-tête interdit côté Web)
            if (!kIsWeb) Headers.contentLengthHeader: bytes.length,
          },
          responseType: ResponseType.plain,
        ),
        onSendProgress: onProgress,
        cancelToken: cancelToken,
      );
    } on DioException catch (error) {
      if (error.type == DioExceptionType.badResponse) {
        throw ApiException(
          code: uploadFailed,
          message: 'L’envoi ${label == 'Image' ? 'de l’image' : 'de la vidéo'} a échoué. Réessayez.',
          statusCode: error.response?.statusCode,
          details: error.response?.data,
        );
      }
      throw ApiException.fromDio(error);
    }

    return _api.post<UploadedMedia>(
      '/media/uploads/confirm',
      body: {'key': ticket.key},
      parse: (json) => UploadedMedia.fromJson(json! as Map<String, dynamic>),
      cancelToken: cancelToken,
    );
  }
}

final mediaRepositoryProvider = Provider<MediaRepository>(
  (ref) => MediaRepository(ref.watch(apiClientProvider)),
);