import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/backend/backend.dart';
import '../../../core/time/clock.dart';
import '../../account/data/account_repository.dart';
import '../../account/domain/account_models.dart';
import '../../account/presentation/account_providers.dart';
import '../data/chat_repository.dart';
import '../data/community_directory.dart';
import '../data/community_settings_repository.dart';
import '../domain/community.dart';
import '../domain/community_settings.dart';

/// Cu server, chatul de pe server (cu Realtime); fără, cel din memorie, cu datele de test.
final chatRepositoryProvider = Provider<ChatRepository>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return client == null ? InMemoryChatRepository(now: ref.read(clockProvider)) : SupabaseChatRepository(client);
});

/// Cu server, comunitatea din profil (`my_community`); fără, cea din datele de test.
final communityDirectoryProvider = Provider<CommunityDirectory>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return client == null ? TestCommunityDirectory() : SupabaseCommunityDirectory(client);
});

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

  /// „Intră în grup”, de pe ecranul „Grupul localității tale”.
  Future<void> join() => _set(state.join());

  /// A văzut mesajele până la [latest] (punctul de pe tab dispare).
  Future<void> markSeen(DateTime latest) => _set(state.markSeen(latest));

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

  /// Cu server, preia blocările de pe server (la deschiderea chatului).
  Future<void> syncWithServer() => _guard('blocările de pe server', () async {
    final blocked = await ref.read(chatRepositoryProvider).blockedMembers();
    if (blocked != null) await _set(state.withServerState(blocked));
  });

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

/// Comunitatea localității din profil; `null` fără acces (vezi [CommunityDirectory.mine]). Se
/// reîncarcă după o schimbare a localității sau a categoriei de vârstă.
final communityZoneProvider = FutureProvider<CommunityZone?>((ref) async {
  ref.watch(accountProfileProvider.select((p) => (p.value?.locality.siruta, p.value?.ageGroup)));
  return ref.watch(communityDirectoryProvider).mine();
});

/// Ora celui mai nou mesaj de la alții din grupurile zonei; `null` până la chat (vârstă, ecranul
/// localității) și cât nu e niciunul. Cu altă localitate, se întreabă din nou serverul.
final communityLatestProvider = StreamProvider<DateTime?>((ref) {
  final inChat = ref.watch(communitySettingsProvider.select((s) => s.step == CommunityStep.chat));
  if (!inChat) return Stream.value(null);
  ref.watch(accountProfileProvider.select((p) => p.value?.locality.siruta));
  return ref.watch(chatRepositoryProvider).latestFromOthers();
});

/// Punctul de pe tabul Comunității: un mesaj de la alții, mai nou decât ce s-a văzut.
final communityUnreadProvider = Provider<bool>((ref) {
  final latest = ref.watch(communityLatestProvider).value;
  return ref.watch(communitySettingsProvider.select((s) => s.hasUnread(latest)));
});

/// Toate mesajele grupului, așa cum vin de la depozit.
final chatItemsProvider = StreamProvider.family<List<ChatItem>, String>(
  (ref, groupId) => ref.watch(chatRepositoryProvider).watch(groupId),
);

/// Ce vede utilizatorul în grup: fără oamenii blocați și fără mesajele raportate. O eroare fără
/// mesaje încă rămâne eroare și cât timp Riverpod reîncearcă singur (starea e atunci „loading”).
final visibleChatProvider = Provider.family<AsyncValue<List<ChatItem>>, String>((ref, groupId) {
  final settings = ref.watch(communitySettingsProvider);
  final items = ref.watch(chatItemsProvider(groupId));
  if (items case AsyncValue(:final error?, :final stackTrace?, hasValue: false)) return AsyncError(error, stackTrace);
  return items.whenData((items) => ChatFilter.visible(items, settings));
});
