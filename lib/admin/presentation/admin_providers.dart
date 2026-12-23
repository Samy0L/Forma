import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/community/domain/moderation.dart';
import '../data/admin_auth.dart';
import '../data/admin_repository.dart';
import '../domain/admin_models.dart';

/// Date în `main.dart` (clientul Supabase al panoului) sau în teste.
final adminAuthProvider = Provider<AdminAuth>((ref) => throw UnimplementedError('adminAuthProvider'));
final adminRepositoryProvider = Provider<AdminRepository>((ref) => throw UnimplementedError('adminRepositoryProvider'));

/// Unde a ajuns adminul la intrare.
sealed class AdminStage {
  const AdminStage();
}

/// Emailul și parola. [idle]: panoul a închis singur sesiunea, după 30 de minute fără activitate.
class AdminSignedOut extends AdminStage {
  const AdminSignedOut({this.idle = false});

  final bool idle;
}

/// Contul nu are încă un factor TOTP: panoul cere înregistrarea lui.
class AdminEnroll extends AdminStage {
  const AdminEnroll();
}

/// Codul de 6 cifre pentru factorul [factorId].
class AdminVerify extends AdminStage {
  const AdminVerify(this.factorId);

  final String factorId;
}

/// Contul nu are rolul `admin`: panoul nu arată nimic.
class AdminNoAccess extends AdminStage {
  const AdminNoAccess();
}

/// Rol `admin` și sesiune `aal2`: secțiunile.
class AdminReady extends AdminStage {
  const AdminReady(this.identity);

  final AdminIdentity identity;
}

/// Intrarea în panou. Ce arată panoul decide serverul (`admin_me`): fără rol, „Contul nu are acces”;
/// fără al doilea pas, codul TOTP (sau înregistrarea lui); altfel, secțiunile.
class AdminSessionController extends Notifier<AdminStage> {
  @override
  AdminStage build() {
    final auth = ref.watch(adminAuthProvider);
    // Ieșirea cerută de panou e deja în stare (cu motivul ei); evenimentul de la server nu o rescrie.
    final subscription = auth.sessionEnded.listen((_) {
      if (state is! AdminSignedOut) state = const AdminSignedOut();
    });
    ref.onDispose(subscription.cancel);
    return const AdminSignedOut();
  }

  AdminAuth get _auth => ref.read(adminAuthProvider);

  /// Aruncă [AdminAuthException] (parolă greșită, fără rețea).
  Future<void> signIn(String email, String password) async {
    await _auth.signIn(email, password);
    await _advance();
  }

  Future<TotpSetup> startEnrollment() => _auth.enrollTotp();

  /// Aruncă [AdminAuthException] (cod greșit, fără rețea).
  Future<void> verify(String factorId, String code) async {
    await _auth.verifyTotp(factorId, code);
    await _advance();
  }

  /// [idle]: ieșirea automată ([AdminIdle]); ecranul de intrare spune de ce.
  Future<void> signOut({bool idle = false}) async {
    state = AdminSignedOut(idle: idle);
    try {
      await _auth.signOut();
    } on Object {
      // Fără rețea, sesiunea din pagină se închide oricum.
    }
  }

  /// O acțiune a fost refuzată pentru rol sau pentru al doilea pas (rol luat, sesiune schimbată):
  /// serverul decide din nou ce arată panoul.
  Future<void> recheck() async {
    try {
      await _advance();
    } on AdminAuthException {
      await signOut();
    }
  }

  Future<void> _advance() async {
    try {
      state = AdminReady(await ref.read(adminRepositoryProvider).me());
    } on AdminException catch (e) {
      switch (e.failure) {
        case AdminFailure.notAdmin:
          state = const AdminNoAccess();
        case AdminFailure.mfaRequired:
          final factor = await _auth.verifiedTotpFactor();
          state = factor == null ? const AdminEnroll() : AdminVerify(factor);
        default:
          // Fără rețea: panoul nu rămâne pe jumătate deschis.
          await _auth.signOut();
          state = const AdminSignedOut();
          throw const AdminAuthException(AdminAuthFailure.network);
      }
    }
  }
}

final adminSessionProvider = NotifierProvider<AdminSessionController, AdminStage>(AdminSessionController.new);

/// Secțiunile din meniu, în ordinea din design.
enum AdminSection { requests, reports, users, announcements, moderators, audit, version }

/// Secțiunea deschisă și căutarea din bara de sus (duce la „Utilizatori și suspendări”).
@immutable
class AdminNavigation {
  const AdminNavigation({this.section = AdminSection.requests, this.userQuery = '', this.searchId = 0});

  final AdminSection section;
  final String userQuery;

  /// Crește la fiecare căutare din bara de sus, ca aceeași căutare să ruleze din nou.
  final int searchId;
}

class AdminNavigationController extends Notifier<AdminNavigation> {
  @override
  AdminNavigation build() => const AdminNavigation();

  void open(AdminSection section) =>
      state = AdminNavigation(section: section, userQuery: state.userQuery, searchId: state.searchId);

  void searchUsers(String query) =>
      state = AdminNavigation(section: AdminSection.users, userQuery: query.trim(), searchId: state.searchId + 1);
}

final adminNavigationProvider = NotifierProvider<AdminNavigationController, AdminNavigation>(
  AdminNavigationController.new,
);

/// Cifrele din meniu.
final adminOverviewProvider = FutureProvider<AdminOverview>((ref) => ref.watch(adminRepositoryProvider).overview());

final adminRequestsProvider = FutureProvider<List<AdminGroupRequest>>(
  (ref) => ref.watch(adminRepositoryProvider).groupRequests(),
);

final adminRequestCountsProvider = FutureProvider<AdminRequestCounts>(
  (ref) => ref.watch(adminRepositoryProvider).requestCounts(),
);

final adminReportsProvider = FutureProvider.family<List<ModerationCase>, ModerationView>(
  (ref, view) => ref.watch(adminRepositoryProvider).reports(view),
);

/// Căutarea din „Utilizatori și suspendări” (cel puțin 2 litere, altfel serverul refuză).
final adminUserSearchProvider = FutureProvider.autoDispose.family<List<AdminUser>, String>(
  (ref, query) => ref.watch(adminRepositoryProvider).searchUsers(query),
);

/// Istoricul suspendărilor unui cont.
final adminSuspensionsProvider = FutureProvider.autoDispose.family<List<AdminSuspension>, String>(
  (ref, userId) => ref.watch(adminRepositoryProvider).suspensions(userId),
);

final adminAnnouncementsProvider = FutureProvider<List<AdminAnnouncement>>(
  (ref) => ref.watch(adminRepositoryProvider).announcements(),
);

final adminModeratorsProvider = FutureProvider<List<AdminLocalModerator>>(
  (ref) => ref.watch(adminRepositoryProvider).localModerators(),
);

final adminMinVersionsProvider = FutureProvider<AdminMinVersions>(
  (ref) => ref.watch(adminRepositoryProvider).minVersions(),
);

/// Rulează o acțiune din panou și reîncarcă tot ce s-ar fi putut schimba. Un refuz pentru rol sau
/// pentru al doilea pas trimite panoul înapoi la verificare. Aruncă [AdminException] mai departe,
/// pentru mesajul de sub acțiune.
Future<void> runAdminAction(WidgetRef ref, Future<void> Function(AdminRepository repository) action) async {
  try {
    await action(ref.read(adminRepositoryProvider));
  } on AdminException catch (e) {
    if (e.failure == AdminFailure.notAdmin || e.failure == AdminFailure.mfaRequired) {
      unawaited(ref.read(adminSessionProvider.notifier).recheck());
    }
    rethrow;
  } finally {
    ref
      ..invalidate(adminOverviewProvider)
      ..invalidate(adminRequestsProvider)
      ..invalidate(adminRequestCountsProvider)
      ..invalidate(adminReportsProvider)
      ..invalidate(adminUserSearchProvider)
      ..invalidate(adminSuspensionsProvider)
      ..invalidate(adminAnnouncementsProvider)
      ..invalidate(adminModeratorsProvider)
      ..invalidate(adminMinVersionsProvider);
  }
}
