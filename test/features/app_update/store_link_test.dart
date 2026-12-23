import 'package:flutter_test/flutter_test.dart';
import 'package:forma/features/app_update/data/app_requirements_repository.dart';
import 'package:forma/features/app_update/domain/store_link.dart';

void main() {
  test('doar https, pe magazinul platformei, cu o pagină', () {
    const play = 'https://play.google.com/store/apps/details?id=ro.forma.app';
    const apple = 'https://apps.apple.com/ro/app/forma/id123456789';
    expect(StoreLink.parse(play, 'android'), Uri.parse(play));
    expect(StoreLink.parse(apple, 'ios'), Uri.parse(apple));
    expect(StoreLink.parse(' $apple ', 'ios'), Uri.parse(apple));
    for (final (value, platform) in [
      (play, 'ios'),
      (apple, 'android'),
      ('http://play.google.com/store/apps/details?id=ro.forma.app', 'android'),
      ('https://play.google.com.evil.example/store', 'android'),
      ('https://user@apps.apple.com/app/id1', 'ios'),
      ('https://apps.apple.com:8443/app/id1', 'ios'),
      ('https://apps.apple.com/', 'ios'),
      ('javascript:alert(1)', 'ios'),
      ('', 'ios'),
      (null, 'ios'),
      (42, 'android'),
      (apple, 'web'),
    ]) {
      expect(StoreLink.parse(value, platform), isNull, reason: '$value / $platform');
    }
  });

  test('răspunsul serverului: versiunea minimă și linkul platformei', () {
    final r = SupabaseAppRequirementsRepository.parse({
      'android': ' 1.3.0 ',
      'ios': null,
      'android_store': 'https://play.google.com/store/apps/details?id=ro.forma.app',
      'ios_store': 'https://example.com/forma',
    }, 'android');
    expect(r.minimum, '1.3.0');
    expect(r.store?.host, 'play.google.com');
    final ios = SupabaseAppRequirementsRepository.parse({'ios_store': 'https://example.com/forma'}, 'ios');
    expect((ios.minimum, ios.store), (null, null));
  });
}
