import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/features/community/data/moderation_repository.dart';
import 'package:forma/features/community/domain/community.dart';
import 'package:forma/features/community/domain/community_settings.dart';
import 'package:forma/features/community/domain/moderation.dart';
import 'package:forma/features/community/presentation/community_providers.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;

void main() {
  final at = DateTime(2026, 12, 18, 9);
  ModerationCase item(ModerationStatus status, {String id = 'm1', String? author = 'Ana P.'}) => ModerationCase(
    messageId: id,
    groupKind: GroupKind.general,
    areaName: 'Cluj-Napoca',
    createdAt: at,
    status: status,
    text: 'Salut',
    authorName: author,
    openReports: 2,
    reasons: const [ReportReason.spam],
  );
  const cluj = ModerationSummary(
    areas: [ModerationArea(id: '1', name: 'Cluj-Napoca', county: 'Cluj')],
    open: 0,
  );

  group('ModerationCase.actions', () {
    test('în verificare și ascuns automat: ascunde sau restabilește', () {
      expect(item(ModerationStatus.inReview).actions, [ModerationAction.hide, ModerationAction.restore]);
      expect(item(ModerationStatus.autoHidden).actions, [ModerationAction.hide, ModerationAction.restore]);
    });

    test('ascuns de moderare: doar restabilește', () {
      expect(item(ModerationStatus.hiddenByModerator).actions, [ModerationAction.restore]);
    });

    test('autorul și-a șters contul: doar ascunde (mesajul nu se mai poate restabili)', () {
      final deleted = item(ModerationStatus.autoHidden, author: null);
      expect(deleted.authorDeleted, isTrue);
      expect(deleted.actions, [ModerationAction.hide]);
    });
  });

  group('SupabaseModerationRepository', () {
    test('rândul din moderation_cases, fără motivul serverului în listă', () {
      final parsed = SupabaseModerationRepository.parseCase({
        'message_id': 'm1',
        'group_kind': 'beginners',
        'area_name': 'Cluj-Napoca',
        'body': 'Un cuvânt',
        'author_id': null,
        'author_name': 'Ana P.',
        'created_at': '2026-12-18T07:00:00Z',
        'status': 'auto_hidden',
        'open_reports': 3,
        'reasons': ['blocked', 'harassment', 'word_filter'],
        'last_reported_at': '2026-12-18T08:00:00Z',
      });
      expect(parsed?.groupKind, GroupKind.beginners);
      expect(parsed?.status, ModerationStatus.autoHidden);
      expect(parsed?.reasons, [ReportReason.harassment]);
      expect(parsed?.filtered, isTrue);
      expect(parsed?.blocked, isTrue, reason: 'raportat și prin „Blochează”');
      expect(parsed?.openReports, 3);
      expect(parsed?.createdAt.toUtc(), DateTime.utc(2026, 12, 18, 7));
      expect(parsed?.lastReportedAt?.toUtc(), DateTime.utc(2026, 12, 18, 8));
    });

    test('stare necunoscută (server mai nou): rândul se sare', () {
      expect(
        SupabaseModerationRepository.parseCase({
          'message_id': 'm1',
          'group_kind': 'general',
          'area_name': 'X',
          'created_at': '2026-12-18T07:00:00Z',
          'status': 'escalated',
        }),
        isNull,
      );
    });

    test('my_moderation: zonele și numărul', () {
      final summary = SupabaseModerationRepository.parseSummary({
        'areas': [
          {'id': 7, 'name': 'Cluj-Napoca', 'county': 'Cluj'},
        ],
        'open': 4,
      });
      expect(summary.areas.single, const ModerationArea(id: '7', name: 'Cluj-Napoca', county: 'Cluj'));
      expect(summary.open, 4);
    });

    test('refuzurile serverului', () {
      ModerationFailure of(String message) =>
          SupabaseModerationRepository.failure(PostgrestException(message: message)).failure;
      expect(of('moderator_required'), ModerationFailure.notAllowed);
      expect(of('message_not_found'), ModerationFailure.stale);
      expect(of('message_already_hidden'), ModerationFailure.stale);
      expect(of('message_not_reported'), ModerationFailure.stale);
      expect(of('message_author_deleted'), ModerationFailure.stale);
      expect(of('altceva'), ModerationFailure.network);
    });
  });

  group('providerele', () {
    ProviderContainer container(InMemoryModerationRepository repository, {AgeAnswer age = AgeAnswer.atLeast18}) {
      final c = ProviderContainer(
        overrides: [
          moderationRepositoryProvider.overrideWithValue(repository),
          initialCommunitySettingsProvider.overrideWithValue(CommunitySettings(age: age)),
        ],
      );
      addTearDown(c.dispose);
      return c;
    }

    test('fără vârstă: nu e moderator, nici dacă serverul ar spune altfel', () async {
      final c = container(InMemoryModerationRepository(summary: cluj), age: AgeAnswer.unanswered);
      expect(await c.read(moderationSummaryProvider.future), isNull);
    });

    test('ascunderea mută cazul în „Ascunse de moderare” și scade numărul', () async {
      final repository = InMemoryModerationRepository(
        summary: cluj,
        open: [
          item(ModerationStatus.inReview),
          item(ModerationStatus.autoHidden, id: 'm2'),
        ],
      );
      final c = container(repository);
      expect((await c.read(moderationSummaryProvider.future))?.open, 2);
      await c.read(moderationActionsProvider).apply(item(ModerationStatus.inReview), ModerationAction.hide);
      expect((await c.read(moderationSummaryProvider.future))?.open, 1);
      final hidden = await c.read(moderationCasesProvider(ModerationView.hidden).future);
      expect(hidden.single.status, ModerationStatus.hiddenByModerator);
      expect(repository.calls, ['hide:m1']);
    });

    test('un refuz reîncarcă listele (cazul decis de altcineva dispare)', () async {
      final repository = InMemoryModerationRepository(summary: cluj, open: [item(ModerationStatus.inReview)])
        ..failNext = const ModerationException(ModerationFailure.stale);
      final c = container(repository);
      expect(await c.read(moderationCasesProvider(ModerationView.open).future), hasLength(1));
      repository.open.clear();
      await expectLater(
        c.read(moderationActionsProvider).apply(item(ModerationStatus.inReview), ModerationAction.restore),
        throwsA(isA<ModerationException>()),
      );
      expect(await c.read(moderationCasesProvider(ModerationView.open).future), isEmpty);
    });
  });
}
