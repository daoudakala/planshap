import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:planshap_core/planshap_core.dart';

/// Image choisie sur l'ordinateur, prête à être envoyée (MediaRepository.upload).
class PickedImage {
  const PickedImage({required this.bytes, required this.name, required this.type});

  final Uint8List bytes;
  final String name;
  final ImageType type;
}

/// Fichier refusé avant tout envoi (format non pris en charge, fichier illisible).
class ImagePickException implements Exception {
  const ImagePickException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Seul accès du dashboard à file_picker (images et vidéos) (API ≥ 12 : `FilePicker.pickFile` / `pickFiles`,
/// lecture par `readAsBytes`). Liste vide si l'utilisateur annule.
/// Lève ImagePickException si un fichier n'est pas une image JPEG, PNG ou WebP.
Future<List<PickedImage>> pickImages({bool multiple = false}) async {
  final List<PlatformFile> files;
  try {
    if (multiple) {
      files = await FilePicker.pickFiles(type: FileType.custom, allowedExtensions: ImageType.allExtensions);
    } else {
      final file = await FilePicker.pickFile(type: FileType.custom, allowedExtensions: ImageType.allExtensions);
      files = file == null ? const [] : [file];
    }
  } on Object {
    throw const ImagePickException('Impossible d’ouvrir le sélecteur de fichiers.');
  }

  final images = <PickedImage>[];
  for (final file in files) {
    final type = ImageType.fromFileName(file.name);
    if (type == null) throw ImagePickException('« ${file.name} » : formats acceptés JPEG, PNG ou WebP.');
    final Uint8List bytes;
    try {
      bytes = Uint8List.fromList(await file.readAsBytes());
    } on Object {
      throw ImagePickException('Impossible de lire « ${file.name} ».');
    }
    images.add(PickedImage(bytes: bytes, name: file.name, type: type));
  }
  return images;
}


/// Vidéo choisie sur l'ordinateur (MP4), prête à être contrôlée puis envoyée.
class PickedVideo {
  const PickedVideo({required this.bytes, required this.name});

  final Uint8List bytes;
  final String name;
}

/// Une vidéo MP4 de 60 Mo au plus ; null si l'utilisateur annule.
/// Lève ImagePickException pour un autre format ou un fichier trop lourd.
Future<PickedVideo?> pickVideo() async {
  final PlatformFile? file;
  try {
    file = await FilePicker.pickFile(type: FileType.custom, allowedExtensions: PresentationVideo.extensions);
  } on Object {
    throw const ImagePickException('Impossible d’ouvrir le sélecteur de fichiers.');
  }
  if (file == null) return null;

  final name = file.name;
  if (!name.toLowerCase().endsWith('.mp4')) {
    throw ImagePickException(
      '« $name » : vidéo au format MP4 (H.264) uniquement. '
      'Sur iPhone, exportez-la en « Plus compatible » ; sinon, convertissez-la avec HandBrake.',
    );
  }
  final Uint8List bytes;
  try {
    bytes = Uint8List.fromList(await file.readAsBytes());
  } on Object {
    throw ImagePickException('Impossible de lire « $name ».');
  }
  // file_picker ≥ 12 ne donne plus la taille avant lecture : contrôle sur les octets lus
  if (bytes.length > PresentationVideo.maxBytes) {
    throw ImagePickException(
      '« $name » pèse ${formatFileSize(bytes.length)} : ${formatFileSize(PresentationVideo.maxBytes)} au maximum. '
      'Réduisez la résolution (1080p suffit) ou la durée.',
    );
  }
  return PickedVideo(bytes: bytes, name: name);
}