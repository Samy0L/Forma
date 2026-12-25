import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Hotărârea ta (25.12.2026): la prima versiune, doar iPhone și doar portret, pe iOS și pe Android.
/// Testul păzește fișierele native, ca o regenerare a proiectului să nu le schimbe pe nesimțite.
void main() {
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
