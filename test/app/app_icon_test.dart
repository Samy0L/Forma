import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

/// Iconița aplicației și favicon-ul panoului (Etapa 12A, Identitate.dc.html, DESIGN-ajustari.md §6).
/// PNG-urile vin din `design/iconita/*.svg` prin `npm run icons` și `dart run flutter_launcher_icons`.
void main() {
  img.Image png(String path) => img.decodePng(File(path).readAsBytesSync())!;

  test('iOS: iconița de 1024 e pătrată și fără canal alfa (App Store o refuză altfel)', () {
    final icon = png('ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-1024x1024@1x.png');
    expect((icon.width, icon.height), (1024, 1024));
    expect(icon.numChannels, 3);
    // Colțul e lime: magazinul aplică singur forma.
    final corner = icon.getPixel(0, 0);
    expect((corner.r, corner.g, corner.b), (0xD6, 0xF8, 0x4A));
  });

  test('iOS: fiecare iconiță din Contents.json există, cu mărimea cerută', () {
    const dir = 'ios/Runner/Assets.xcassets/AppIcon.appiconset';
    final contents = jsonDecode(File('$dir/Contents.json').readAsStringSync()) as Map<String, Object?>;
    final images = (contents['images']! as List).cast<Map<String, Object?>>();
    expect(images.where((i) => i['idiom'] == 'iphone'), isNotEmpty);
    for (final image in images) {
      final file = '$dir/${image['filename']}';
      final points = double.parse((image['size']! as String).split('x').first);
      final scale = int.parse((image['scale']! as String).replaceAll('x', ''));
      final decoded = png(file);
      expect(decoded.width, (points * scale).round(), reason: file);
      expect(decoded.numChannels, 3, reason: '$file: fără canal alfa');
    }
  });

  test('iOS: setarea catalogului de imagini rămâne YES (flutter_launcher_icons o strică)', () {
    final project = File('ios/Runner.xcodeproj/project.pbxproj').readAsStringSync();
    final values = RegExp(r'ASSETCATALOG_COMPILER_GENERATE_SWIFT_ASSET_SYMBOL_EXTENSIONS = (\w+);')
        .allMatches(project)
        .map((m) => m.group(1));
    expect(values, isNotEmpty);
    expect(values, everyElement('YES'));
  });

  test('Android: iconița adaptivă (fundal lime, litera fără margine în plus) și cea monocromă', () {
    final adaptive = File('android/app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml').readAsStringSync();
    expect(adaptive, contains('@color/ic_launcher_background'));
    expect(adaptive, contains('@drawable/ic_launcher_foreground'));
    expect(adaptive, contains('<monochrome>'));
    expect(adaptive, contains('@drawable/ic_launcher_monochrome'));
    expect(RegExp(r'android:inset="([^"]+)"').allMatches(adaptive).map((m) => m.group(1)), everyElement('0%'));
    final colors = File('android/app/src/main/res/values/colors.xml').readAsStringSync();
    expect(colors, contains('<color name="ic_launcher_background">#D6F84A</color>'));

    const densities = {'mdpi': 108, 'hdpi': 162, 'xhdpi': 216, 'xxhdpi': 324, 'xxxhdpi': 432};
    for (final MapEntry(key: density, value: size) in densities.entries) {
      for (final layer in ['foreground', 'monochrome']) {
        final file = 'android/app/src/main/res/drawable-$density/ic_launcher_$layer.png';
        final image = png(file);
        expect((image.width, image.height), (size, size), reason: file);
        // Transparent pe margini (sistemul pune fundalul), litera în mijloc.
        expect(image.getPixel(0, 0).a, 0, reason: file);
      }
      expect(File('android/app/src/main/res/mipmap-$density/ic_launcher.png').existsSync(), isTrue);
    }
    final mono = png('android/app/src/main/res/drawable-xxxhdpi/ic_launcher_monochrome.png');
    final colored = {
      for (final pixel in mono)
        if (pixel.a > 250) (pixel.r, pixel.g, pixel.b),
    };
    expect(colored, {(0, 0, 0)}, reason: 'monocromă: o singură culoare, sistemul o colorează');
  });

  test('panoul web: favicon SVG, plus PNG 32 și 16, legate din index.html', () {
    final index = File('web/index.html').readAsStringSync();
    expect(index, contains('<link rel="icon" type="image/svg+xml" href="favicon.svg"/>'));
    expect(index, contains('sizes="32x32" href="favicon.png"'));
    expect(index, contains('sizes="16x16" href="favicon-16.png"'));
    expect(File('web/favicon.svg').readAsStringSync(), File('design/iconita/favicon.svg').readAsStringSync());
    expect(png('web/favicon.png').width, 32);
    expect(png('web/favicon-16.png').width, 16);

    final manifest = jsonDecode(File('web/manifest.json').readAsStringSync()) as Map<String, Object?>;
    for (final icon in (manifest['icons']! as List).cast<Map<String, Object?>>()) {
      final size = int.parse((icon['sizes']! as String).split('x').first);
      expect(png('web/${icon['src']}').width, size, reason: '${icon['src']}');
    }
  });
}
