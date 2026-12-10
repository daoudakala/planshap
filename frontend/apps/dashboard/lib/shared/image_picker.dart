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

/// Seul accès du dashboard à file_picker (API ≥ 12 : `FilePicker.pickFile` / `pickFiles`,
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
