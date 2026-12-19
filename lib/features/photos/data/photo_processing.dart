import 'dart:isolate';
import 'dart:typed_data';

import 'package:image/image.dart' as img;

/// Poza nu e o imagine pe care o putem citi.
class PhotoProcessingException implements Exception {
  const PhotoProcessingException(this.message);

  final String message;

  @override
  String toString() => 'PhotoProcessingException: $message';
}

/// Pregătește o poză înainte de criptare (decizia din Etapa 4):
/// - o rotește după orientarea din EXIF, ca să arate la fel fără EXIF;
/// - o micșorează ca latura lungă să aibă cel mult [maxSide] px (o poză mai mică nu e mărită);
/// - scoate tot EXIF-ul (poate conține locația GPS și telefonul), profilul ICC și textele;
/// - o salvează ca JPEG de calitate [quality].
///
/// Rulează într-un isolate separat: decodarea unei poze de 12 MP durează câteva sute de ms.
Future<Uint8List> preparePhoto(Uint8List bytes, {int maxSide = 1600, int quality = 85}) =>
    Isolate.run(() => preparePhotoSync(bytes, maxSide: maxSide, quality: quality));

/// [preparePhoto] pe firul curent (teste).
Uint8List preparePhotoSync(Uint8List bytes, {int maxSide = 1600, int quality = 85}) {
  final decoded = img.decodeImage(bytes);
  if (decoded == null) throw const PhotoProcessingException('format necunoscut');
  var image = img.bakeOrientation(decoded);
  final longSide = image.width > image.height ? image.width : image.height;
  if (longSide > maxSide) {
    image = image.width >= image.height
        ? img.copyResize(image, width: maxSide, interpolation: img.Interpolation.average)
        : img.copyResize(image, height: maxSide, interpolation: img.Interpolation.average);
  }
  image
    ..exif = img.ExifData()
    ..iccProfile = null
    ..textData = null;
  return img.encodeJpg(image, quality: quality);
}
