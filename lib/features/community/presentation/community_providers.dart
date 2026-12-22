import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/time/clock.dart';
import '../../account/data/account_repository.dart';
import '../../account/domain/account_models.dart';
import '../../account/presentation/account_providers.dart';
import '../data/chat_repository.dart';
import '../data/community_directory.dart';
import '../data/community_settings_repository.dart';
import '../domain/community.dart';
import '../domain/community_settings.dart';
import '../domain/zone_code.dart';

final chatRepositoryProvider = Provider<ChatRepository>((ref) => InMemoryChatRepository(now: ref.read(clockProvider)));

final communityDirectoryProvider = Provider<CommunityDirectory>((ref) => TestCommunityDirectory());

final communitySettingsRepositoryProvider = Provider<CommunitySettingsRepository>(
  (ref) => InMemoryCommunitySettingsRepository(),
);

/// Setările citite de pe disc la pornire (`AppStorage.load`).
final initialCommunitySettingsProvider = Provider<CommunitySettings>((ref) => CommunitySettings.initial);

/// Vârsta, zona, regulile, blocările și raportările. Fiecare schimbare se aplică imediat și se
/// salvează; dacă scrierea pe disc eșuează, eroarea e raportată, iar schimbarea rămâne activă
/// până la închiderea aplicației.
///
/// Cu server, categoria de vârstă e a contului: răspunsul pleacă întâi pe server, iar categoria
/// din profil se preia pe telefon la fiecare încărcare a profilului ([AgeSync]).
class CommunitySettingsController extends Notifier<CommunitySettings> {
  @override
  CommunitySettings build() {
    // Doar un profil abia sosit: în timpul reîncărcării, valoarea veche poate fi depășită.
    ref.listen(accountProfileProvider, (_, next) {
      if (next case AsyncData(value: final profile?)) unawaited(_set(AgeSync.adopt(state, profile)));
    });
    final initial = ref.read(initialCommunitySettingsProvider);
    return switch (ref.read(accountProfileProvider)) {
      AsyncData(value: final profile?) => AgeSync.adopt(initial, profile),
      _ => initial,
    };
  }

  Future<void> _set(CommunitySettings next) async {
    if (next == state) return;
    state = next;
    await _guard('salvarea setărilor Comunității', () => ref.read(communitySettingsRepositoryProvider).save(next));
  }

  Future<void> _guard(String what, Future<void> Function() action) async {
    try {
      await action();
    } on Object catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(exception: error, stack: stack, library: 'forma', context: ErrorDescription(what)),
      );
    }
  }

  /// Răspunsul de la întrebarea despre vârstă. Cu cont, se salvează întâi în profil; dacă serverul
  /// nu-l primește, aruncă [AccountException] și nimic nu se schimbă pe telefon.
  Future<void> answerAge(AgeAnswer answer) async {
    final repository = ref.read(accountRepositoryProvider);
    final group = answer.group;
    if (repository != null && repository.current != null && group != null) {
      try {
        await repository.updateProfile(ageGroup: group);
      } on AccountException catch (e) {
        if (e.failure != AccountFailure.ageLocked) rethrow;
        // Corectura s-a folosit deja (de ex. pe alt telefon): rămâne categoria din profil.
        ref.invalidate(accountProfileProvider);
        return;
      }
      await _set(state.withAge(answer));
      ref.invalidate(accountProfileProvider);
      return;
    }
    await _set(state.withAge(answer));
  }

  /// Anul ales în listă: se păstrează doar categoria, nu anul.
  Future<void> answerBirthYear(int year) => answerAge(AgeCheck.fromBirthYear(year, ref.read(clockProvider)()));

  /// „Am greșit anul nașterii” (Profil), o singură dată.
  Future<void> correctAge() => _set(state.correctAge());

  /// „Resetează datele” (build-urile de test): Comunitatea o ia de la capăt.
  Future<void> reset() => _set(CommunitySettings.initial);

  /// Anunțul resetării a fost văzut.
  Future<void> dismissResetNotice() => _set(state.dismissResetNotice());

  /// Zona din locația aproximativă (coordonatele devin cod imediat) sau din lista de orașe.
  Future<void> setZone(ZoneCode code, ZoneSource source) => _set(state.withZone(code, source));

  /// „Oprește locația”.
  Future<void> clearZone() => _set(state.withoutZone());

  Future<void> acceptRules() => _set(state.acceptRules());

  /// Mesajele lui [member] dispar imediat; blocarea se transmite apoi la server.
  Future<void> block(CommunityMember member) async {
    await _set(state.block(member));
    await _guard('blocarea', () => ref.read(chatRepositoryProvider).block(member.id));
  }

  Future<void> unblock(String memberId) async {
    await _set(state.unblock(memberId));
    await _guard('deblocarea', () => ref.read(chatRepositoryProvider).unblock(memberId));
  }

  /// Mesajul dispare imediat pentru utilizator; raportarea se transmite apoi la moderare.
  Future<void> report(ChatItem item, ReportReason reason) async {
    if (item.mine) return;
    await _set(state.report(item.id));
    await _guard('raportarea', () => ref.read(chatRepositoryProvider).report(item.id, reason));
  }
}

final communitySettingsProvider = NotifierProvider<CommunitySettingsController, CommunitySettings>(
  CommunitySettingsController.new,
);

/// Comunitatea zonei salvate; `null` fără zonă sau dacă zona nu are încă o comunitate.
final communityZoneProvider = FutureProvider<CommunityZone?>((ref) async {
  final code = ref.watch(communitySettingsProvider.select((s) => s.zone));
  if (code == null) return null;
  return ref.watch(communityDirectoryProvider).zoneFor(code);
});

/// Toate mesajele grupului, așa cum vin de la depozit.
final chatItemsProvider = StreamProvider.family<List<ChatItem>, String>(
  (ref, groupId) => ref.watch(chatRepositoryProvider).watch(groupId),
);

/// Ce vede utilizatorul în grup: fără oamenii blocați și fără mesajele raportate.
final visibleChatProvider = Provider.family<AsyncValue<List<ChatItem>>, String>((ref, groupId) {
  final settings = ref.watch(communitySettingsProvider);
  return ref.watch(chatItemsProvider(groupId)).whenData((items) => ChatFilter.visible(items, settings));
});
