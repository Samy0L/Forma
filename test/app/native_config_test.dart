import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Hotărârile tale (25.12.2026): la prima versiune, doar iPhone și doar portret, pe iOS și pe Android;
/// id-ul aplicației `ro.samipinte.forma`, pe ambele platforme (după prima publicare nu se mai schimbă).
/// Testul păzește fișierele native, ca o regenerare a proiectului să nu le schimbe pe nesimțite.
void main() {
  const appId = 'ro.samipinte.forma';

  test('Android: id-ul aplicației, namespace-ul și pachetul din MainActivity', () {
    final gradle = File('android/app/build.gradle.kts').readAsStringSync();
    expect(RegExp(r'applicationId = "([^"]+)"').firstMatch(gradle)!.group(1), appId);
    expect(RegExp(r'namespace = "([^"]+)"').firstMatch(gradle)!.group(1), appId);
    final activity = File('android/app/src/main/kotlin/${appId.replaceAll('.', '/')}/MainActivity.kt');
    expect(activity.existsSync(), isTrue, reason: activity.path);
    expect(activity.readAsLinesSync().first, 'package $appId');
  });

  test('iOS: id-ul aplicației în toate configurațiile (și al testelor, sub el)', () {
    final project = File('ios/Runner.xcodeproj/project.pbxproj').readAsStringSync();
    final ids = RegExp(r'PRODUCT_BUNDLE_IDENTIFIER = ([^;]+);').allMatches(project).map((m) => m.group(1)!).toSet();
    expect(ids, {appId, '$appId.RunnerTests'});
    final plist = File('ios/Runner/Info.plist').readAsStringSync();
    expect(plist, contains('<string>$appId.auth</string>'));
  });

  test('nicio urmă a id-ului provizoriu', () {
    for (final path in [
      'android/app/build.gradle.kts',
      'android/app/src/main/AndroidManifest.xml',
      'ios/Runner.xcodeproj/project.pbxproj',
      'ios/Runner/Info.plist',
    ]) {
      expect(File(path).readAsStringSync(), isNot(contains('numeletau')), reason: path);
    }
    expect(Directory('android/app/src/main/kotlin/ro/numeletau').existsSync(), isFalse);
  });

  test('iOS: doar iPhone (TARGETED_DEVICE_FAMILY = 1) în toate configurațiile', () {
    final project = File('ios/Runner.xcodeproj/project.pbxproj').readAsStringSync();
    final families = RegExp(r'TARGETED_DEVICE_FAMILY = ([^;]+);').allMatches(project).map((m) => m.group(1)).toList();
    expect(families, isNotEmpty);
    expect(families, everyElement('1'));
  });

  test('iOS: doar portret, fără orientări separate pentru iPad', () {
    final plist = File('ios/Runner/Info.plist').readAsStringSync();
    final orientations = RegExp(
      r'<key>UISupportedInterfaceOrientations</key>\s*<array>([\s\S]*?)</array>',
    ).firstMatch(plist)!.group(1)!;
    expect(RegExp(r'<string>(\w+)</string>').allMatches(orientations).map((m) => m.group(1)), [
      'UIInterfaceOrientationPortrait',
    ]);
    expect(plist, isNot(contains('UISupportedInterfaceOrientations~ipad')));
  });

  test('Android: MainActivity doar în portret', () {
    final manifest = File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
    final activity = RegExp(r'<activity\s[^>]*android:name="\.MainActivity"[^>]*>').firstMatch(manifest)!.group(0)!;
    expect(activity, contains('android:screenOrientation="portrait"'));
  });
}
