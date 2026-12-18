import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/app/app_storage.dart';
import 'package:forma/app/data_loss_notice.dart';
import 'package:forma/app/router.dart';
import 'package:forma/features/plan/data/plan_repository.dart';
import 'package:forma/features/plan/presentation/saved_plan_controller.dart';

import '../support/plan_fixtures.dart';

void main() {
  late Directory dir;

  setUp(() async => dir = await Directory.systemTemp.createTemp('forma_storage_'));
  tearDown(() => dir.delete(recursive: true));

  Future<ProviderContainer> start() async {
    final container = ProviderContainer(overrides: await AppStorage(dir).load());
    addTearDown(container.dispose);
    return container;
  }

  test('prima pornire: fără plan, fără mesaj, la Bun venit', () async {
    final c = await start();
    expect(c.read(savedPlanProvider), isNull);
    expect(c.read(initialDataLossProvider), isFalse);
    expect(c.read(initialLocationProvider), AppRoutes.welcome);
  });

  test('planul salvat e citit la pornire și aplicația începe pe Azi', () async {
    final first = await start();
    await first.read(planRepositoryProvider).save(designSavedPlan(variant: 2));

    final c = await start();
    expect(c.read(savedPlanProvider)?.variant, 2);
    expect(c.read(initialDataLossProvider), isFalse);
    expect(c.read(initialLocationProvider), AppRoutes.today);
  });

  test('un plan stricat: pornire curată, copie păstrată și mesajul pe Bun venit', () async {
    await File('${dir.path}${Platform.pathSeparator}plan.json').writeAsString('{"schemaVersion": 1, "data": {');

    final c = await start();
    expect(c.read(savedPlanProvider), isNull);
    expect(c.read(initialLocationProvider), AppRoutes.welcome);
    expect(c.read(dataLossNoticeProvider).take(), isTrue);
    expect(c.read(dataLossNoticeProvider).take(), isFalse, reason: 'o singură dată');
    expect(
      dir.listSync().map((f) => f.uri.pathSegments.last),
      [startsWith('plan.corrupt-')],
    );

    // La pornirea următoare copia nu mai e citită: fără mesaj.
    final next = await start();
    expect(next.read(initialDataLossProvider), isFalse);
  });
}
