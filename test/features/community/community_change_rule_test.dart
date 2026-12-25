import 'package:flutter_test/flutter_test.dart';
import 'package:forma/features/community/domain/community_change_rule.dart';

/// Regula comunităților, aceeași ca pe server (`two_communities.test.sql`).
void main() {
  final started = DateTime(2026, 12, 1, 10);

  group('perioada liberă (7 zile de la prima intrare)', () {
    test('ține 7 zile', () {
      expect(CommunityChangeRule.freeUntil(started), DateTime(2026, 12, 8, 10));
      expect(CommunityChangeRule.inFreePeriod(startedAt: started, now: DateTime(2026, 12, 8, 9, 59)), isTrue);
      expect(CommunityChangeRule.inFreePeriod(startedAt: started, now: DateTime(2026, 12, 8, 10)), isFalse);
    });

    test('înainte de prima intrare nu există perioadă liberă (dar nici regulă)', () {
      expect(CommunityChangeRule.freeUntil(null), isNull);
      expect(CommunityChangeRule.inFreePeriod(startedAt: null, now: started), isFalse);
      expect(
        CommunityChangeRule.nextChangeAt(startedAt: null, changedAt: started, now: started),
        isNull,
      );
    });

    test('în perioada liberă se schimbă oricând, chiar cu o schimbare recentă', () {
      expect(
        CommunityChangeRule.nextChangeAt(
          startedAt: started,
          changedAt: DateTime(2026, 12, 3),
          now: DateTime(2026, 12, 4),
        ),
        isNull,
      );
    });

    test('o schimbare în perioada liberă nu consumă nimic', () {
      expect(CommunityChangeRule.nextAfterChangeNow(startedAt: started, now: DateTime(2026, 12, 5)), isNull);
    });
  });

  group('o schimbare la 30 de zile', () {
    final now = DateTime(2027, 1, 10, 12);

    test('fără nicio schimbare, se poate acum', () {
      expect(CommunityChangeRule.nextChangeAt(startedAt: started, changedAt: null, now: now), isNull);
    });

    test('în cele 30 de zile: data de la care se poate', () {
      expect(
        CommunityChangeRule.nextChangeAt(startedAt: started, changedAt: DateTime(2026, 12, 25, 9), now: now),
        DateTime(2027, 1, 24, 9),
      );
    });

    test('la 30 de zile, din nou', () {
      expect(
        CommunityChangeRule.nextChangeAt(startedAt: started, changedAt: DateTime(2026, 12, 11, 12), now: now),
        isNull,
      );
    });

    test('o schimbare făcută acum: următoarea peste 30 de zile („Vei putea intra … de pe 9 februarie”)', () {
      expect(CommunityChangeRule.nextAfterChangeNow(startedAt: started, now: now), DateTime(2027, 2, 9, 12));
    });

    test('ieșirea și intrarea pornesc același ceas (la fel ca pe server)', () {
      final left = DateTime(2026, 12, 25, 9);
      final next = CommunityChangeRule.nextAfterChangeNow(startedAt: started, now: left);
      expect(next, CommunityChangeRule.nextChangeAt(startedAt: started, changedAt: left, now: left));
    });
  });

  group('cardul de așteptare', () {
    final until = DateTime(2027, 1, 24, 9);

    test('zilele rămase, rotunjite în sus', () {
      expect(CommunityChangeRule.daysLeft(until, DateTime(2026, 12, 25, 9)), 30);
      expect(CommunityChangeRule.daysLeft(until, DateTime(2027, 1, 23, 10)), 1);
      expect(CommunityChangeRule.daysLeft(until, until), 0);
      expect(CommunityChangeRule.daysLeft(until, DateTime(2027, 2, 1)), 0);
    });

    test('bara: cât din cele 30 de zile a trecut', () {
      expect(CommunityChangeRule.progress(until, DateTime(2026, 12, 25, 9)), 0);
      expect(CommunityChangeRule.progress(until, DateTime(2027, 1, 9, 9)), closeTo(0.5, 0.001));
      expect(CommunityChangeRule.progress(until, until), 1);
    });
  });

  test('cel mult două comunități', () => expect(CommunityChangeRule.maxCommunities, 2));
}
