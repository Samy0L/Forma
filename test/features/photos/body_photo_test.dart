import 'package:flutter_test/flutter_test.dart';
import 'package:forma/features/onboarding/domain/onboarding_answers.dart';
import 'package:forma/features/photos/domain/body_photo.dart';

var _next = 0;
BodyPhoto _photo(PhotoAngle angle, DateTime takenAt) => BodyPhoto(id: 'p${_next++}', angle: angle, takenAt: takenAt);

void main() {
  final oct1 = [for (final a in PhotoAngle.values) _photo(a, DateTime(2026, 10, 1, 9))];
  final oct29Front = _photo(PhotoAngle.front, DateTime(2026, 10, 29, 9));
  final oct29Side = _photo(PhotoAngle.side, DateTime(2026, 10, 29, 9, 2));

  test('ziua pozei e data, fără oră', () {
    expect(oct29Side.day, DateTime(2026, 10, 29));
  });

  test('pozele din aceeași zi formează o sesiune, ordonată după unghi', () {
    final sessions = BodyPhotos.sessions([oct1[2], oct1[0], oct1[1]]);
    expect(sessions, hasLength(1));
    expect(sessions.single.day, DateTime(2026, 10, 1));
    expect(sessions.single.photos, oct1);
    expect(sessions.single.of(PhotoAngle.back), oct1[2]);
  });

  test('sesiunile la 4 săptămâni rămân separate, de la cea mai veche', () {
    expect(BodyPhotos.sessionDays([oct29Front, ...oct1, oct29Side]), [DateTime(2026, 10, 1), DateTime(2026, 10, 29)]);
    expect(BodyPhotos.sessionDays(const []), isEmpty);
    expect(BodyPhotos.latest([oct29Side, ...oct1, oct29Front]), [...oct1, oct29Front, oct29Side]);
  });

  test('în aceeași zi, poza nouă a unui unghi o înlocuiește pe cea veche', () {
    final retake = _photo(PhotoAngle.front, DateTime(2026, 10, 29, 18));
    expect(BodyPhotos.latest([oct29Front, oct29Side, retake]), [retake, oct29Side]);
    expect(BodyPhotos.replaced([retake, oct29Front, oct29Side]), [oct29Front]);
  });

  test('o sesiune nouă la mai puțin de 7 zile o înlocuiește pe cea dinainte cu totul', () {
    final oct6 = _photo(PhotoAngle.front, DateTime(2026, 10, 6, 9));
    expect(BodyPhotos.sessionDays([...oct1, oct6]), [DateTime(2026, 10, 6)]);
    expect(BodyPhotos.latest([...oct1, oct6]), [oct6], reason: 'și profilul, și spatele din 1 octombrie');
    expect(BodyPhotos.replaced([...oct1, oct6]), oct1);
  });

  test('la exact 7 zile e o sesiune nouă', () {
    final oct8 = _photo(PhotoAngle.front, DateTime(2026, 10, 8, 7));
    expect(BodyPhotos.sessionDays([...oct1, oct8]), [DateTime(2026, 10, 1), DateTime(2026, 10, 8)]);
    expect(BodyPhotos.replaced([...oct1, oct8]), isEmpty);
  });

  test('înlocuirile se înlănțuie: fiecare sesiune se compară cu cea rămasă înaintea ei', () {
    final oct5 = _photo(PhotoAngle.front, DateTime(2026, 10, 5));
    final oct10 = _photo(PhotoAngle.front, DateTime(2026, 10, 10));
    expect(BodyPhotos.sessionDays([...oct1, oct5, oct10]), [DateTime(2026, 10, 10)]);
  });

  test('peste an: 28 decembrie și 2 ianuarie sunt la 5 zile, deci a doua o înlocuiește pe prima', () {
    final dec28 = _photo(PhotoAngle.front, DateTime(2026, 12, 28));
    final jan2 = _photo(PhotoAngle.front, DateTime(2027, 1, 2));
    expect(BodyPhotos.sessionDays([dec28, jan2]), [DateTime(2027, 1, 2)]);
  });

  test('regula merge după data pozelor, oricum ar fi date în listă', () {
    final sep28 = _photo(PhotoAngle.front, DateTime(2026, 9, 28));
    expect(BodyPhotos.sessionDays([...oct1, sep28]), [DateTime(2026, 10, 1)]);
    expect(BodyPhotos.replaced([...oct1, sep28]), [sep28]);
  });

  test('o poză nouă nu se salvează cu o dată dinaintea celei mai noi poze (ceasul dat înapoi)', () {
    expect(BodyPhotos.saveTime(oct1, DateTime(2026, 9, 28, 8)), DateTime(2026, 10, 1, 9));
    expect(BodyPhotos.saveTime(oct1, DateTime(2026, 10, 29, 8)), DateTime(2026, 10, 29, 8));
    expect(BodyPhotos.saveTime(const [], DateTime(2026, 9, 28, 8)), DateTime(2026, 9, 28, 8));
  });

  test('poza unui unghi dintr-o sesiune', () {
    final all = [...oct1, oct29Front];
    expect(BodyPhotos.of(all, PhotoAngle.front, DateTime(2026, 10, 29, 12)), oct29Front);
    expect(BodyPhotos.of(all, PhotoAngle.side, DateTime(2026, 10, 29)), isNull);
    expect(BodyPhotos.of(all, PhotoAngle.back, DateTime(2026, 10, 2)), isNull);
  });
}
