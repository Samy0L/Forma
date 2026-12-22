import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/core/time/clock.dart';
import 'package:forma/features/community/data/chat_repository.dart';
import 'package:forma/features/community/data/community_settings_repository.dart';
import 'package:forma/features/community/data/community_test_data.dart';
import 'package:forma/features/community/domain/community.dart';
import 'package:forma/features/community/domain/community_settings.dart';
import 'package:forma/features/community/domain/zone_code.dart';
import 'package:forma/features/community/presentation/community_providers.dart';

void main() {
  late InMemoryChatRepository chat;
  late InMemoryCommunitySettingsRepository saved;
  const group = CommunityTestData.designGroupId;

  ProviderContainer start([CommunitySettings initial = CommunitySettings.initial]) {
    chat = InMemoryChatRepository(now: () => DateTime(2026, 12, 20, 10));
    saved = InMemoryCommunitySettingsRepository();
    final c = ProviderContainer(
      overrides: [
        clockProvider.overrideWithValue(() => DateTime(2026, 12, 20, 10)),
        chatRepositoryProvider.overrideWithValue(chat),
        communitySettingsRepositoryProvider.overrideWithValue(saved),
        initialCommunitySettingsProvider.overrideWithValue(initial),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  Future<List<ChatItem>> visible(ProviderContainer c) async {
    final sub = c.listen(visibleChatProvider(group), (_, _) {});
    addTearDown(sub.close);
    await c.read(chatItemsProvider(group).future);
    return c.read(visibleChatProvider(group)).requireValue;
  }

  test('fiecare schimbare se salvează pe telefon', () async {
    final c = start();
    final controller = c.read(communitySettingsProvider.notifier);
    await controller.answerAge(AgeAnswer.atLeast18);
    expect((await saved.load())?.age, AgeAnswer.atLeast18);
    await controller.setZone(ZoneCode.parse('u82f1'), ZoneSource.manual);
    await controller.acceptRules();
    expect(await saved.load(), c.read(communitySettingsProvider));
    expect(c.read(communitySettingsProvider).step, CommunityStep.chat);
  });

  test('anul nașterii: se salvează doar rezultatul', () async {
    final c = start();
    await c.read(communitySettingsProvider.notifier).answerBirthYear(2001);
    expect(c.read(communitySettingsProvider).age, AgeAnswer.atLeast18);
    await c.read(communitySettingsProvider.notifier).correctAge();
    expect(c.read(communitySettingsProvider).age, AgeAnswer.atLeast18, reason: 'nimic de corectat');
    final closed = start();
    await closed.read(communitySettingsProvider.notifier).answerBirthYear(2012);
    expect(closed.read(communitySettingsProvider).step, CommunityStep.closed);
    await closed.read(communitySettingsProvider.notifier).correctAge();
    expect((await saved.load())?.step, CommunityStep.age);
  });

  test('pornește din setările citite de pe disc', () {
    const initial = CommunitySettings(age: AgeAnswer.under16);
    expect(start(initial).read(communitySettingsProvider).step, CommunityStep.closed);
  });

  test('blocarea ascunde imediat mesajele și e transmisă depozitului', () async {
    final c = start();
    expect(await visible(c), hasLength(4));
    await c.read(communitySettingsProvider.notifier).block(CommunityTestData.radu);
    final after = c.read(visibleChatProvider(group)).requireValue;
    expect(after.map((i) => i.author.id), isNot(contains('radu')));
    expect(chat.blocked, {'radu'});

    await c.read(communitySettingsProvider.notifier).unblock('radu');
    expect(c.read(visibleChatProvider(group)).requireValue, hasLength(4));
    expect(chat.blocked, isEmpty);
  });

  test('raportarea ascunde mesajul, cu motivul transmis la moderare', () async {
    final c = start();
    final items = await visible(c);
    final radu = items[1];
    await c.read(communitySettingsProvider.notifier).report(radu, ReportReason.harassment);
    expect(c.read(visibleChatProvider(group)).requireValue.map((i) => i.id), isNot(contains(radu.id)));
    expect(chat.reports.single, (itemId: radu.id, reason: ReportReason.harassment));
    expect(c.read(communitySettingsProvider).reported, {radu.id});
  });

  test('propriul mesaj nu se poate raporta', () async {
    final c = start();
    final mine = (await visible(c)).firstWhere((i) => i.mine);
    await c.read(communitySettingsProvider.notifier).report(mine, ReportReason.spam);
    expect(chat.reports, isEmpty);
    expect(c.read(communitySettingsProvider).reported, isEmpty);
  });

  test('mesajele noi apar în lista vizibilă', () async {
    final c = start();
    await visible(c);
    await chat.send(group, 'Ne vedem acolo');
    await pumpEventQueue();
    expect(
      c.read(visibleChatProvider(group)).requireValue.last,
      isA<ChatMessage>().having((m) => m.text, 'text', 'Ne vedem acolo'),
    );
  });

  test('zona salvată dă comunitatea ei; fără zonă, nimic', () async {
    final c = start();
    expect(await c.read(communityZoneProvider.future), isNull);
    await c.read(communitySettingsProvider.notifier).setZone(ZoneCode.parse('u82f1'), ZoneSource.location);
    expect((await c.read(communityZoneProvider.future))?.district, 'Mărăști');
    await c.read(communitySettingsProvider.notifier).clearZone();
    expect(await c.read(communityZoneProvider.future), isNull);
  });

  test('o scriere eșuată nu anulează schimbarea', () async {
    final c = ProviderContainer(
      overrides: [communitySettingsRepositoryProvider.overrideWithValue(_FailingRepository())],
    );
    addTearDown(c.dispose);
    final errors = <FlutterErrorDetails>[];
    final previous = FlutterError.onError;
    FlutterError.onError = errors.add;
    addTearDown(() => FlutterError.onError = previous);

    await c.read(communitySettingsProvider.notifier).answerAge(AgeAnswer.atLeast18);
    expect(c.read(communitySettingsProvider).age, AgeAnswer.atLeast18);
    expect(errors, hasLength(1));
  });
}

class _FailingRepository implements CommunitySettingsRepository {
  @override
  Future<CommunitySettings?> load() async => null;

  @override
  Future<void> save(CommunitySettings settings) async => throw StateError('disc plin');
}
