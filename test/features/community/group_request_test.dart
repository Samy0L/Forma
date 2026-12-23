import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/features/community/data/group_request_repository.dart';
import 'package:forma/features/community/domain/community_settings.dart';
import 'package:forma/features/community/domain/group_request.dart';
import 'package:forma/features/community/presentation/community_providers.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;

void main() {
  final created = DateTime(2026, 12, 18, 10);
  GroupRequest request(GroupRequestStatus status, {DateTime? decidedAt, bool seen = false, String? reason}) =>
      GroupRequest(
        id: '1',
        status: status,
        wantsModerator: true,
        createdAt: created,
        decidedAt: decidedAt,
        reason: reason,
        seen: seen,
      );

  group('GroupRequestState', () {
    test('fără cerere: se poate cere; cu cererea altcuiva: „în curs de aprobare”', () {
      expect(const GroupRequestState(hasGroups: false, pendingByOther: false).step, GroupRequestStep.canRequest);
      expect(const GroupRequestState(hasGroups: false, pendingByOther: true).step, GroupRequestStep.someoneElse);
    });

    test('cererea mea în așteptare: ecranul cererii trimise', () {
      final state = GroupRequestState(
        hasGroups: false,
        pendingByOther: false,
        mine: request(GroupRequestStatus.pending),
      );
      expect(state.step, GroupRequestStep.mine);
      expect(state.unseenAnswer, isNull, reason: 'încă nu are răspuns');
    });

    test('după o respingere se poate cere din nou; cardul rămâne 30 de zile', () {
      final decided = DateTime(2026, 12, 19, 9);
      final state = GroupRequestState(
        hasGroups: false,
        pendingByOther: false,
        mine: request(GroupRequestStatus.rejected, decidedAt: decided, reason: 'Motiv'),
      );
      expect(state.step, GroupRequestStep.canRequest);
      expect(state.unseenAnswer, isNotNull);
      expect(state.recentRejection(decided.add(const Duration(days: 29))), isNotNull);
      expect(state.recentRejection(decided.add(const Duration(days: 30))), isNull);
    });

    test('un răspuns văzut nu mai e „nou”; o aprobare nu e respingere', () {
      final seen = GroupRequestState(
        hasGroups: true,
        pendingByOther: false,
        mine: request(GroupRequestStatus.approved, decidedAt: created, seen: true),
      );
      expect(seen.unseenAnswer, isNull);
      expect(seen.recentRejection(created), isNull);
    });
  });

  group('SupabaseGroupRequestRepository', () {
    test('citește starea de pe server', () {
      final state = SupabaseGroupRequestRepository.parse({
        'area_id': 7,
        'has_groups': false,
        'pending_by_other': false,
        'mine': {
          'id': 12,
          'status': 'rejected',
          'wants_moderator': true,
          'created_at': '2026-12-18T08:00:00+00:00',
          'decided_at': '2026-12-19T07:30:00+00:00',
          'reason': 'Zona are deja un grup.',
          'seen': false,
        },
      });
      expect(state.hasGroups, isFalse);
      expect(state.mine!.id, '12');
      expect(state.mine!.status, GroupRequestStatus.rejected);
      expect(state.mine!.wantsModerator, isTrue);
      expect(state.mine!.decidedAt!.toUtc(), DateTime.utc(2026, 12, 19, 7, 30));
      expect(state.mine!.reason, 'Zona are deja un grup.');
      expect(state.unseenAnswer, isNotNull);
    });

    test('fără cerere, sau cu o stare necunoscută: nicio cerere', () {
      expect(
        SupabaseGroupRequestRepository.parse({'has_groups': false, 'pending_by_other': true, 'mine': null}),
        const GroupRequestState(hasGroups: false, pendingByOther: true),
      );
      expect(
        SupabaseGroupRequestRepository.parse({
          'has_groups': false,
          'pending_by_other': false,
          'mine': {'id': 1, 'status': 'withdrawn', 'created_at': '2026-12-18T08:00:00Z'},
        }).mine,
        isNull,
      );
    });

    test('refuzurile serverului', () {
      GroupRequestException map(String message, [String? details]) =>
          SupabaseGroupRequestRepository.failure(PostgrestException(message: message, details: details));
      expect(map('group_request_pending').failure, GroupRequestFailure.pending);
      expect(map('group_exists').failure, GroupRequestFailure.groupExists);
      expect(map('group_request_limit').failure, GroupRequestFailure.limit);
      final tooSoon = map('group_request_too_soon', '2026-12-26T09:00:00Z');
      expect(tooSoon.failure, GroupRequestFailure.tooSoon);
      expect(tooSoon.retryAt!.toUtc(), DateTime.utc(2026, 12, 26, 9));
      expect(map('community_access_required').failure, GroupRequestFailure.rejected);
    });
  });

  group('providerele', () {
    ProviderContainer start(InMemoryGroupRequestRepository repository, CommunitySettings settings) {
      final c = ProviderContainer(
        overrides: [
          groupRequestRepositoryProvider.overrideWithValue(repository),
          initialCommunitySettingsProvider.overrideWithValue(settings),
        ],
      );
      addTearDown(c.dispose);
      return c;
    }

    test('înainte de vârstă sau sub 16 ani: fără stare', () async {
      final repository = InMemoryGroupRequestRepository(
        state: const GroupRequestState(hasGroups: false, pendingByOther: false),
      );
      for (final age in [AgeAnswer.unanswered, AgeAnswer.under16]) {
        final c = start(repository, CommunitySettings(age: age));
        expect(await c.read(groupRequestProvider.future), isNull);
      }
    });

    test('cererea, apoi retragerea: starea se ia din nou', () async {
      final repository = InMemoryGroupRequestRepository(
        state: const GroupRequestState(hasGroups: false, pendingByOther: false),
        now: () => created,
      );
      final c = start(repository, const CommunitySettings(age: AgeAnswer.atLeast18));
      expect((await c.read(groupRequestProvider.future))!.step, GroupRequestStep.canRequest);

      await c.read(groupRequestActionsProvider).request(wantsModerator: true);
      final pending = (await c.read(groupRequestProvider.future))!;
      expect(pending.step, GroupRequestStep.mine);
      expect(pending.mine!.wantsModerator, isTrue);

      await c.read(groupRequestActionsProvider).withdraw();
      expect((await c.read(groupRequestProvider.future))!.step, GroupRequestStep.canRequest);
      expect(repository.calls, ['request:true', 'withdraw']);
    });

    test('un refuz reîncarcă starea (de ex. altcineva a cerut între timp)', () async {
      final repository = InMemoryGroupRequestRepository(
        state: const GroupRequestState(hasGroups: false, pendingByOther: false),
      );
      final c = start(repository, const CommunitySettings(age: AgeAnswer.atLeast18));
      await c.read(groupRequestProvider.future);
      repository
        ..failNext = const GroupRequestException(GroupRequestFailure.pending)
        ..state = const GroupRequestState(hasGroups: false, pendingByOther: true);
      await expectLater(
        c.read(groupRequestActionsProvider).request(wantsModerator: false),
        throwsA(isA<GroupRequestException>().having((e) => e.failure, 'failure', GroupRequestFailure.pending)),
      );
      expect((await c.read(groupRequestProvider.future))!.step, GroupRequestStep.someoneElse);
    });

    test('punctul de pe tab: răspunsul nevăzut, apoi văzut', () async {
      final repository = InMemoryGroupRequestRepository(
        state: GroupRequestState(
          hasGroups: true,
          pendingByOther: false,
          mine: request(GroupRequestStatus.approved, decidedAt: created),
        ),
      );
      final c = start(repository, const CommunitySettings(age: AgeAnswer.atLeast18));
      c.listen(communityNoticeProvider, (_, _) {});
      await c.read(groupRequestProvider.future);
      expect(c.read(communityNoticeProvider), CommunityNotice.groupAnswer);

      await c.read(groupRequestActionsProvider).markSeen();
      await c.read(groupRequestProvider.future);
      expect(c.read(communityNoticeProvider), isNull);
    });
  });
}
