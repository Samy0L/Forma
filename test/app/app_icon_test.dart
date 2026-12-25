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

  test('Android: iconița din notificări e silueta Forma, albă pe transparent, 24 dp în 5 densități', () {
    const densities = {'mdpi': 24, 'hdpi': 36, 'xhdpi': 48, 'xxhdpi': 72, 'xxxhdpi': 96};
    for (final MapEntry(key: density, value: size) in densities.entries) {
      final file = 'android/app/src/main/res/drawable-$density/ic_stat_forma.png';
      final icon = png(file);
      expect((icon.width, icon.height), (size, size), reason: file);
      expect(icon.getPixel(0, 0).a, 0, reason: '$file: colțul e transparent');
      // Android folosește doar transparența: tot ce se vede e alb.
      final colors = {
        for (final pixel in icon)
          if (pixel.a > 0) (pixel.r, pixel.g, pixel.b),
      };
      expect(colors, {(255, 255, 255)}, reason: file);
      // Litera umple zona vie (20 din 24 dp), cu marginea de 2 dp: nu e micșorată ca în iconița adaptivă.
      var (top, bottom, left, right) = (size, -1, size, -1);
      for (final pixel in icon) {
        if (pixel.a < 128) continue;
        if (pixel.y < top) top = pixel.y;
        if (pixel.y > bottom) bottom = pixel.y;
        if (pixel.x < left) left = pixel.x;
        if (pixel.x > right) right = pixel.x;
      }
      final unit = size / 24;
      expect((bottom - top + 1) / unit, closeTo(20, 1), reason: '$file: înălțimea literei');
      expect(top / unit, closeTo(2, 0.75), reason: '$file: marginea de sus');
      expect((size - 1 - right) / unit, greaterThanOrEqualTo(2.5), reason: '$file: litera e mai îngustă decât înaltă');
      expect(left / unit, closeTo((size - 1 - right) / unit, 1), reason: '$file: centrată');
    }
    // Clopoțelul vechi nu mai e; aplicația cere iconița după nume, iar build-ul de release o păstrează.
    expect(File('android/app/src/main/res/drawable/ic_stat_reminder.xml').existsSync(), isFalse);
    expect(File('android/app/src/main/res/raw/keep.xml').readAsStringSync(), contains('@drawable/ic_stat_forma'));
    expect(
      File('lib/core/device/local_notifications.dart').readAsStringSync(),
      contains("androidIcon = 'ic_stat_forma'"),
    );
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
