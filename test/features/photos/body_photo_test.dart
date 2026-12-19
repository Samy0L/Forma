import 'package:flutter_test/flutter_test.dart';
import 'package:forma/features/onboarding/domain/onboarding_answers.dart';
import 'package:forma/features/photos/domain/body_photo.dart';

BodyPhoto _photo(String id, PhotoAngle angle, DateTime takenAt) => BodyPhoto(id: id, angle: angle, takenAt: takenAt);

void main() {
  final novFront = _photo('a', PhotoAngle.front, DateTime(2026, 11, 3, 8));
  final decFront = _photo('b', PhotoAngle.front, DateTime(2026, 12, 1, 9));
  final decFrontLater = _photo('c', PhotoAngle.front, DateTime(2026, 12, 18, 7));
  final decBack = _photo('d', PhotoAngle.back, DateTime(2026, 12, 1, 9));
  final decSide = _photo('e', PhotoAngle.side, DateTime(2026, 12, 1, 9));

  test('luna pozei e prima zi a lunii în care a fost făcută', () {
    expect(decFrontLater.month, DateTime(2026, 12));
  });

  test('lunile cu poze, de la cea mai veche, fără repetări', () {
    expect(BodyPhotos.months([decBack, novFront, decFront]), [DateTime(2026, 11), DateTime(2026, 12)]);
    expect(BodyPhotos.months(const []), isEmpty);
  });

  test('o poză pe lună pentru fiecare unghi: rămâne cea mai nouă', () {
    expect(BodyPhotos.latest([decFrontLater, decFront]), [decFrontLater]);
    expect(BodyPhotos.latest([decFront, decFrontLater]), [decFrontLater]);
  });

  test('unghiurile și lunile diferite rămân separate, ordonate după lună și unghi', () {
    expect(BodyPhotos.latest([decBack, decFront, novFront, decSide]), [novFront, decFront, decSide, decBack]);
  });

  test('pozele înlocuite sunt cele mai vechi din aceeași lună și cu același unghi', () {
    expect(BodyPhotos.replaced([decFront, decBack, decFrontLater, novFront]), [decFront]);
    expect(BodyPhotos.replaced([decFront, decBack]), isEmpty);
  });

  test('poza unui unghi dintr-o lună', () {
    final all = [novFront, decFront, decFrontLater, decBack];
    expect(BodyPhotos.of(all, PhotoAngle.front, DateTime(2026, 12, 25)), decFrontLater);
    expect(BodyPhotos.of(all, PhotoAngle.side, DateTime(2026, 12)), isNull);
    expect(BodyPhotos.of(all, PhotoAngle.back, DateTime(2026, 11)), isNull);
  });
}
