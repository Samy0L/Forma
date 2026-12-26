import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/backend/backend.dart';
import '../../../core/time/clock.dart';
import '../../account/data/account_repository.dart';
import '../../account/domain/account_models.dart';
import '../../account/presentation/account_providers.dart';
import '../../telemetry/domain/telemetry_event.dart';
import '../../telemetry/presentation/telemetry_providers.dart';
import '../data/chat_repository.dart';
import '../data/community_directory.dart';
import '../data/community_test_data.dart';
import '../data/community_settings_repository.dart';
import '../data/group_request_repository.dart';
import '../data/moderation_repository.dart';
import '../domain/community.dart';
import '../domain/community_notices.dart';
import '../domain/community_settings.dart';
import '../domain/group_request.dart';
import '../domain/moderation.dart';

/// Cu server, chatul de pe server (cu Realtime); fără, cel din memorie, cu datele de test.
final chatRepositoryProvider = Provider<ChatRepository>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return client == null ? InMemoryChatRepository(now: ref.read(clockProvider)) : SupabaseChatRepository(client);
});

/// Cu server, comunitățile de pe server (`my_communities`); fără, cele din datele de test.
final communityDirectoryProvider = Provider<CommunityDirectory>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return client == null
      ? TestCommunityDirectory(CommunityTestData.zone, ref.read(clockProvider))
      : SupabaseCommunityDirectory(client);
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

  /// Mesajele lui [member] dispar imediat; blocarea se transmite apoi la server. Pornită din mesajul
  /// [messageId], îl trimite și la moderare (motivul „blocat”).
  Future<void> block(CommunityMember member, {String? messageId}) async {
    await _set(state.block(member));
    final chat = ref.read(chatRepositoryProvider);
    await _guard('blocarea', () => messageId == null ? chat.block(member.id) : chat.blockAuthor(messageId, member.id));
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

  /// „×” pe anunț: nu mai apare pe acest telefon.
  Future<void> dismissAnnouncement(String id) => _set(state.dismissAnnouncement(id));

  /// Comutatorul de pe Comunitate: comunitatea aleasă rămâne deschisă și data viitoare.
  Future<void> selectArea(String areaId) => _set(state.selectArea(areaId));

  /// A ieșit din comunitatea [name] (cardul de așteptare o pomenește).
  Future<void> recordLeft(String name, DateTime at) => _set(state.left(name, at));

  /// Mesajul dispare imediat pentru utilizator; raportarea se transmite apoi la moderare.
  Future<void> report(ChatItem item, ReportReason reason) async {
    if (item.mine) return;
    await _set(state.report(item.id));
    await _guard('raportarea', () => ref.read(chatRepositoryProvider).report(item.id, reason));
    ref.read(telemetryProvider).track(TelemetryEvent.communityMessageReported(reason: reason));
  }
}

final communitySettingsProvider = NotifierProvider<CommunitySettingsController, CommunitySettings>(
  CommunitySettingsController.new,
);

/// Comunitățile tale; `null` fără acces (vezi [CommunityDirectory.communities]). Se reîncarcă după o
/// schimbare a localității sau a categoriei de vârstă și după fiecare intrare sau ieșire.
final myCommunitiesProvider = FutureProvider<MyCommunities?>((ref) async {
  ref.watch(accountProfileProvider.select((p) => (p.value?.locality.siruta, p.value?.ageGroup)));
  return ref.watch(communityDirectoryProvider).communities();
});

/// Comunitatea deschisă pe tab: cea aleasă ultima dată în comutator (sau prima, „Acasă”). Înainte de
/// prima intrare, zona contului (ecranul „Grupul localității tale”). `null` fără acces sau fără nicio
/// comunitate (vezi [MyCommunities.communities]).
///
/// Starea (încărcare, eroare) e cea a [myCommunitiesProvider], ca o eroare să se vadă și cât timp
/// Riverpod reîncearcă singur.
final communityZoneProvider = Provider<AsyncValue<CommunityZone?>>((ref) {
  final selected = ref.watch(communitySettingsProvider.select((s) => s.selectedArea));
  final mine = ref.watch(myCommunitiesProvider);
  if (mine.hasValue) return AsyncData(mine.value?.shown(selected));
  if (mine case AsyncValue(:final error?, :final stackTrace?)) return AsyncError(error, stackTrace);
  return const AsyncLoading();
});

/// „Intră” și „Ieși”: după fiecare (și după un refuz), comunitățile se iau din nou de pe server.
final communityActionsProvider = Provider<CommunityActions>(CommunityActions.new);

class CommunityActions {
  CommunityActions(this._ref);

  final Ref _ref;

  CommunityDirectory get _directory => _ref.read(communityDirectoryProvider);

  /// Intră în comunitatea localității [siruta] și o deschide pe tab. Aruncă [CommunityChangeException].
  Future<void> join(int siruta, {required String areaId}) async {
    try {
      await _directory.join(siruta);
      await _ref.read(communitySettingsProvider.notifier).selectArea(areaId);
    } finally {
      _ref
        ..invalidate(myCommunitiesProvider)
        ..invalidate(groupRequestProvider);
    }
  }

  /// Iese din [community], imediat. Aruncă [CommunityChangeException].
  Future<void> leave(CommunityMembership community, {required String name}) async {
    try {
      await _directory.leave(community.zone.id);
      await _ref.read(communitySettingsProvider.notifier).recordLeft(name, _ref.read(clockProvider)());
    } finally {
      _ref
        ..invalidate(myCommunitiesProvider)
        ..invalidate(moderationSummaryProvider);
    }
  }
}

/// Suspendarea activă din Comunitate (atunci zona e `null`). `null` fără suspendare, înainte de
/// vârstă, sub 16 ani sau fără cont confirmat (cu server).
final communitySuspensionProvider = FutureProvider<CommunitySuspension?>((ref) async {
  if (!ref.watch(communitySettingsProvider.select((s) => s.age.allowsCommunity))) return null;
  final confirmed = ref.watch(accountUserProvider.select((user) => user.value?.emailConfirmed ?? false));
  if (ref.watch(accountsAvailableProvider) && !confirmed) return null;
  ref.watch(accountProfileProvider.select((p) => (p.value?.locality.siruta, p.value?.ageGroup)));
  return ref.watch(communityDirectoryProvider).suspension();
});

/// Anunțurile active ale zonei, cele mai noi întâi. Se iau din nou la fiecare deschidere a chatului
/// (fără chat pe ecran, nu se țin).
final communityAnnouncementsProvider = FutureProvider.autoDispose<List<CommunityAnnouncement>>((ref) async {
  ref.watch(accountProfileProvider.select((p) => (p.value?.locality.siruta, p.value?.ageGroup)));
  return ref.watch(communityDirectoryProvider).announcements();
});

/// Anunțul de deasupra chatului: cel mai nou pe care utilizatorul nu l-a închis. Fără internet, niciunul.
final visibleAnnouncementProvider = Provider.autoDispose<CommunityAnnouncement?>((ref) {
  final dismissed = ref.watch(communitySettingsProvider.select((s) => s.dismissedAnnouncements));
  final announcements = ref.watch(communityAnnouncementsProvider).value ?? const [];
  return CommunityAnnouncement.firstVisible(announcements, dismissed);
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

/// Cu server, cererile de grup de pe server; fără, cele din memorie (zona are grupuri).
final groupRequestRepositoryProvider = Provider<GroupRequestRepository>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return client == null
      ? InMemoryGroupRequestRepository(now: ref.read(clockProvider))
      : SupabaseGroupRequestRepository(client);
});

/// Starea cererii de grup pentru zona din profil. `null` înainte de vârstă, sub 16 ani, fără cont
/// confirmat (cu server) sau fără acces. Se reîncarcă după o schimbare a localității sau a vârstei.
final groupRequestProvider = FutureProvider<GroupRequestState?>((ref) async {
  if (!ref.watch(communitySettingsProvider.select((s) => s.age.allowsCommunity))) return null;
  final confirmed = ref.watch(accountUserProvider.select((user) => user.value?.emailConfirmed ?? false));
  if (ref.watch(accountsAvailableProvider) && !confirmed) return null;
  ref.watch(accountProfileProvider.select((p) => (p.value?.locality.siruta, p.value?.ageGroup)));
  return ref.watch(groupRequestRepositoryProvider).mine();
});

/// Starea cererii de grup pentru zona localității [siruta] (A doua comunitate, o zonă fără grup).
final areaGroupRequestProvider = FutureProvider.family<GroupRequestState?, int>((ref, siruta) async {
  if (!ref.watch(communitySettingsProvider.select((s) => s.age.allowsCommunity))) return null;
  return ref.watch(groupRequestRepositoryProvider).mine(localitySiruta: siruta);
});

/// „Cere grupul”, „Retrage cererea” și răspunsul văzut; după fiecare, starea se ia din nou de pe server.
final groupRequestActionsProvider = Provider<GroupRequestActions>(GroupRequestActions.new);

class GroupRequestActions {
  GroupRequestActions(this._ref);

  final Ref _ref;

  GroupRequestRepository get _repository => _ref.read(groupRequestRepositoryProvider);

  /// Aruncă [GroupRequestException]; după orice refuz, starea se reîncarcă (ex. altcineva a cerut între timp).
  Future<void> request({required bool wantsModerator, int? localitySiruta}) async {
    try {
      await _repository.request(wantsModerator: wantsModerator, localitySiruta: localitySiruta);
      _ref.read(telemetryProvider).track(TelemetryEvent.groupRequested());
    } finally {
      _ref
        ..invalidate(groupRequestProvider)
        ..invalidate(areaGroupRequestProvider);
    }
  }

  Future<void> withdraw() async {
    try {
      await _repository.withdraw();
    } finally {
      _ref
        ..invalidate(groupRequestProvider)
        ..invalidate(areaGroupRequestProvider);
    }
  }

  /// După o aprobare, zona are grupuri: se reîncarcă și ea.
  Future<void> markSeen() async {
    try {
      await _repository.markSeen();
    } on Object catch (error) {
      debugPrint('Forma: răspunsul la cererea de grup nu s-a putut marca văzut ($error)');
    }
    _ref
      ..invalidate(groupRequestProvider)
      ..invalidate(myCommunitiesProvider);
  }
}

final moderationRepositoryProvider = Provider<ModerationRepository>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return client == null ? InMemoryModerationRepository() : SupabaseModerationRepository(client);
});

/// Zonele moderate de utilizator și câte mesaje așteaptă o decizie. `null` pentru cine nu e moderator
/// local (sau fără cont confirmat, sub 16 ani). Rolul depinde de localitate și vârstă: se reîncarcă
/// după schimbarea lor.
final moderationSummaryProvider = FutureProvider<ModerationSummary?>((ref) async {
  if (!ref.watch(communitySettingsProvider.select((s) => s.age.allowsCommunity))) return null;
  final confirmed = ref.watch(accountUserProvider.select((user) => user.value?.emailConfirmed ?? false));
  if (ref.watch(accountsAvailableProvider) && !confirmed) return null;
  ref.watch(accountProfileProvider.select((p) => (p.value?.locality.siruta, p.value?.ageGroup)));
  return ref.watch(moderationRepositoryProvider).mine();
});

/// Cele două liste din „Moderare”.
final moderationCasesProvider = FutureProvider.family<List<ModerationCase>, ModerationView>(
  (ref, view) => ref.watch(moderationRepositoryProvider).cases(view),
);

final moderationActionsProvider = Provider<ModerationActions>(ModerationActions.new);

/// „Ascunde” și „Restabilește”; după fiecare (și după un refuz), listele și numărul se iau din nou.
class ModerationActions {
  ModerationActions(this._ref);

  final Ref _ref;

  ModerationRepository get _repository => _ref.read(moderationRepositoryProvider);

  /// Aruncă [ModerationException].
  Future<void> apply(ModerationCase item, ModerationAction action) async {
    try {
      switch (action) {
        case ModerationAction.hide:
          await _repository.hide(item.messageId);
        case ModerationAction.restore:
          await _repository.restore(item.messageId);
      }
    } finally {
      _ref
        ..invalidate(moderationCasesProvider)
        ..invalidate(moderationSummaryProvider);
    }
  }
}

/// Ce anunță punctul de pe tabul Comunității.
enum CommunityNotice { messages, groupAnswer }

/// Răspunsul la cererea de grup are întâietate față de mesajele noi.
final communityNoticeProvider = Provider<CommunityNotice?>((ref) {
  final requests = ref.watch(groupRequestProvider).value;
  if (requests?.unseenAnswer != null || requests?.otherAnswer != null) return CommunityNotice.groupAnswer;
  return ref.watch(communityUnreadProvider) ? CommunityNotice.messages : null;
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
