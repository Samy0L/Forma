import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/core/time/clock.dart';
import 'package:forma/features/account/data/account_repository.dart';
import 'package:forma/features/account/domain/account_models.dart';
import 'package:forma/features/account/presentation/account_providers.dart';
import 'package:forma/features/community/data/community_settings_repository.dart';
import 'package:forma/features/community/domain/community_settings.dart';
import 'package:forma/features/community/presentation/community_providers.dart';

import '../../support/fake_account_repository.dart';

AccountProfile profileWith(AccountProfile base, {AgeGroup? age, bool corrected = false}) => AccountProfile(
  firstName: base.firstName,
  lastName: base.lastName,
  phone: base.phone,
  email: base.email,
  locality: base.locality,
  avatar: base.avatar,
  memberSince: base.memberSince,
  ageGroup: age,
  ageCorrected: corrected,
);

void main() {
  group('AgeGroup.current', () {
    final setAt = DateTime.utc(2026, 3, 10, 12);

    test('16–17 devine 18+ după 2 ani, ca pe server', () {
      expect(AgeGroup.current(AgeGroup.from16to17, setAt, DateTime.utc(2028, 3, 10, 11)), AgeGroup.from16to17);
      expect(AgeGroup.current(AgeGroup.from16to17, setAt, DateTime.utc(2028, 3, 10, 12)), AgeGroup.atLeast18);
    });

    test('celelalte categorii rămân', () {
      final later = DateTime.utc(2040);
      expect(AgeGroup.current(AgeGroup.under16, setAt, later), AgeGroup.under16);
      expect(AgeGroup.current(AgeGroup.atLeast18, setAt, later), AgeGroup.atLeast18);
      expect(AgeGroup.current(null, null, later), isNull);
    });

    test('valorile de pe server', () {
      for (final group in AgeGroup.values) {
        expect(AgeGroup.fromWire(group.wire), group);
      }
      expect(AgeGroup.fromWire(null), isNull);
      expect(AgeGroup.fromWire('16+'), isNull);
    });
  });

  group('AgeSync.adopt', () {
    final base = FakeAccountRepository().profile;

    test('pe un telefon nou, categoria vine din profil', () {
      final next = AgeSync.adopt(CommunitySettings.initial, profileWith(base, age: AgeGroup.atLeast18));
      expect(next.age, AgeAnswer.atLeast18);
      expect(next.step, CommunityStep.intro);
    });

    test('profilul fără categorie: întrebarea apare din nou, răspunsul de pe telefon nu urcă singur', () {
      const local = CommunitySettings(age: AgeAnswer.from16to17);
      expect(AgeSync.adopt(local, profileWith(base)).age, AgeAnswer.unanswered);
    });

    test('corectura folosită pe alt telefon nu mai apare în Profil', () {
      const local = CommunitySettings(age: AgeAnswer.under16);
      expect(local.canCorrectAge, isTrue);
      final next = AgeSync.adopt(local, profileWith(base, age: AgeGroup.under16, corrected: true));
      expect(next.canCorrectAge, isFalse);
    });

    test('corectura începută pe telefon așteaptă noul răspuns', () {
      final local = const CommunitySettings(age: AgeAnswer.under16).correctAge();
      final next = AgeSync.adopt(local, profileWith(base, age: AgeGroup.under16));
      expect(next.step, CommunityStep.age);
      expect(next.ageCorrected, isTrue);
    });
  });

  group('CommunitySettingsController cu cont', () {
    late FakeAccountRepository account;

    ProviderContainer start([CommunitySettings initial = CommunitySettings.initial]) {
      account = FakeAccountRepository()..emitUser(const AccountUser(id: 'u1', email: 'a@b.ro', emailConfirmed: true));
      final c = ProviderContainer(
        overrides: [
          clockProvider.overrideWithValue(() => DateTime(2026, 12, 20, 10)),
          accountRepositoryProvider.overrideWithValue(account),
          communitySettingsRepositoryProvider.overrideWithValue(InMemoryCommunitySettingsRepository()),
          initialCommunitySettingsProvider.overrideWithValue(initial),
        ],
      );
      addTearDown(c.dispose);
      addTearDown(account.dispose);
      return c;
    }

    Future<void> settle(ProviderContainer c) async {
      await c.read(accountProfileProvider.future);
      await Future<void>.delayed(Duration.zero);
    }

    test('răspunsul se salvează întâi în profil, doar categoria', () async {
      final c = start();
      c.listen(communitySettingsProvider, (_, _) {});
      await settle(c);
      await c.read(communitySettingsProvider.notifier).answerBirthYear(2009);
      expect(account.calls, contains('updateProfile:age=16_17'));
      expect(account.profile.ageGroup, AgeGroup.from16to17);
      await settle(c);
      expect(c.read(communitySettingsProvider).age, AgeAnswer.from16to17);
    });

    test('fără internet: eroarea ajunge la ecran și nimic nu se schimbă pe telefon', () async {
      final c = start();
      c.listen(communitySettingsProvider, (_, _) {});
      await settle(c);
      account.failNext = AccountFailure.network;
      await expectLater(
        c.read(communitySettingsProvider.notifier).answerBirthYear(2001),
        throwsA(isA<AccountException>().having((e) => e.failure, 'failure', AccountFailure.network)),
      );
      expect(c.read(communitySettingsProvider).age, AgeAnswer.unanswered);
    });

    test('categoria din profil se preia la pornire', () async {
      final c = start();
      account.profile = profileWith(account.profile, age: AgeGroup.under16);
      c.listen(communitySettingsProvider, (_, _) {});
      await settle(c);
      expect(c.read(communitySettingsProvider).step, CommunityStep.closed);
    });

    test('corectura: o dată în sus de la „sub 16”; a doua oară rămâne categoria din profil', () async {
      final c = start();
      account.profile = profileWith(account.profile, age: AgeGroup.under16);
      c.listen(communitySettingsProvider, (_, _) {});
      await settle(c);
      final controller = c.read(communitySettingsProvider.notifier);
      await controller.correctAge();
      await controller.answerBirthYear(2001);
      await settle(c);
      expect(c.read(communitySettingsProvider).age, AgeAnswer.atLeast18);
      expect(account.profile.ageCorrected, isTrue);

      // Pe alt telefon, cu setările de la început: profilul spune deja „corectat”.
      final other = start();
      account.profile = profileWith(account.profile, age: AgeGroup.under16, corrected: true);
      other.listen(communitySettingsProvider, (_, _) {});
      await settle(other);
      expect(other.read(communitySettingsProvider).canCorrectAge, isFalse);
      await other.read(communitySettingsProvider.notifier).answerBirthYear(2001);
      await settle(other);
      expect(other.read(communitySettingsProvider).step, CommunityStep.closed);
    });
  });
}
