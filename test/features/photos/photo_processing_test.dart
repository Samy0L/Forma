import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:forma/features/onboarding/data/simulated_scan_camera.dart';
import 'package:forma/features/photos/data/photo_processing.dart';
import 'package:image/image.dart' as img;

/// O poză de telefon: [width]×[height], cu orientarea [orientation] și locația GPS în EXIF.
Uint8List _phonePhoto(int width, int height, {int orientation = 1}) {
  final image = img.Image(width: width, height: height);
  // Stânga sus roșu, restul albastru: arată în ce parte a ajuns colțul după rotire.
  img.fill(image, color: img.ColorRgb8(0, 0, 255));
  img.fillRect(image, x1: 0, y1: 0, x2: width ~/ 4, y2: height ~/ 4, color: img.ColorRgb8(255, 0, 0));
  image.exif.imageIfd
    ..orientation = orientation
    ..make = 'TelefonTest'
    ..model = 'Model X';
  image.exif.gpsIfd['GPSLatitude'] = img.IfdValueRational(44, 1);
  image.exif.gpsIfd['GPSLongitude'] = img.IfdValueRational(26, 1);
  image.textData = {'Comment': 'Strada Exemplu 1'};
  return img.encodeJpg(image, quality: 90);
}

bool _containsText(Uint8List bytes, String text) => latin1.decode(bytes, allowInvalid: true).contains(text);

void main() {
  test('poza de test are într-adevăr EXIF cu GPS (altfel testele de mai jos n-ar dovedi nimic)', () {
    final original = _phonePhoto(400, 300);
    expect(_containsText(original, 'Exif'), isTrue);
    expect(_containsText(original, 'TelefonTest'), isTrue);
    expect(img.decodeJpg(original)!.exif.gpsIfd.isEmpty, isFalse);
  });

  test('latura lungă ajunge la 1600 px, proporțiile rămân', () {
    final landscape = img.decodeJpg(preparePhotoSync(_phonePhoto(3200, 2400)))!;
    expect((landscape.width, landscape.height), (1600, 1200));
    final portrait = img.decodeJpg(preparePhotoSync(_phonePhoto(1500, 2000)))!;
    expect((portrait.width, portrait.height), (1200, 1600));
  });

  test('o poză mai mică de 1600 px nu e mărită', () {
    final small = img.decodeJpg(preparePhotoSync(_phonePhoto(800, 600)))!;
    expect((small.width, small.height), (800, 600));
  });

  test('fără EXIF (nici GPS, nici telefonul) și fără comentarii', () {
    final prepared = preparePhotoSync(_phonePhoto(2000, 1500));
    final decoded = img.decodeJpg(prepared)!;
    expect(decoded.exif.isEmpty, isTrue);
    expect(decoded.exif.gpsIfd.isEmpty, isTrue);
    for (final text in ['Exif', 'TelefonTest', 'Model X', 'Strada Exemplu']) {
      expect(_containsText(prepared, text), isFalse, reason: text);
    }
  });

  test('orientarea din EXIF e aplicată pe pixeli, ca poza să nu apară culcată fără EXIF', () {
    // Orientarea 6: telefonul ținut vertical, senzorul a scris poza culcată (rotită 90° în sens orar).
    final prepared = img.decodeJpg(preparePhotoSync(_phonePhoto(2000, 1500, orientation: 6)))!;
    expect((prepared.width, prepared.height), (1200, 1600));
    // Colțul roșu (stânga sus în senzor) ajunge dreapta sus.
    final topRight = prepared.getPixel(prepared.width - 20, 20);
    expect(topRight.r, greaterThan(200));
    expect(topRight.b, lessThan(60));
    expect(prepared.getPixel(20, 20).b, greaterThan(200));
  });

  test('rezultatul e JPEG, chiar dacă poza venea ca PNG (ca poza simulată)', () {
    final prepared = preparePhotoSync(SimulatedScanCamera.photoBytes);
    expect(prepared.sublist(0, 3), [0xFF, 0xD8, 0xFF]);
  });

  test('ce nu e imagine e respins', () {
    expect(
      () => preparePhotoSync(Uint8List.fromList(utf8.encode('nu e o poză'))),
      throwsA(isA<PhotoProcessingException>()),
    );
  });

  test('preparePhoto rulează într-un isolate separat și dă același rezultat', () async {
    final original = _phonePhoto(1800, 1200);
    expect(await preparePhoto(original), preparePhotoSync(original));
  });
}
