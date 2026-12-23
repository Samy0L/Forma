import 'package:flutter/foundation.dart';

/// De ce n-a mers o acțiune din panou. Serverul refuză cu numele erorii ca mesaj
/// (`private.assert_admin`, `admin_*`); restul e lipsa rețelei sau o eroare necunoscută.
enum AdminFailure {
  /// Contul nu are rolul `admin`.
  notAdmin,

  /// Sesiunea nu a trecut de al doilea pas (TOTP).
  mfaRequired,

  /// Ceva s-a schimbat între timp (alt admin a decis, mesajul a dispărut).
  stale,
  reasonRequired,
  reasonTooLong,
  invalidUntil,
  cannotSuspendSelf,
  cannotSuspendAdmin,
  alreadySuspended,
  suspensionNotFound,
  userNotFound,
  queryTooShort,
  titleRequired,
  titleTooLong,
  bodyRequired,
  bodyTooLong,
  areaNotFound,
  announcementAlreadyEnded,
  invalidVersion,
  moderatorRequiresAdult,
  moderatorOutsideArea,
  groupMissing,
  alreadyLocalModerator,
  network;

  /// Numele erorilor de pe server.
  static AdminFailure fromServer(String message) => switch (message) {
    'admin_required' => notAdmin,
    'admin_mfa_required' => mfaRequired,
    'reason_required' => reasonRequired,
    'reason_too_long' => reasonTooLong,
    'invalid_until' => invalidUntil,
    'cannot_suspend_self' => cannotSuspendSelf,
    'cannot_suspend_admin' => cannotSuspendAdmin,
    'already_suspended' => alreadySuspended,
    'suspension_not_found' => suspensionNotFound,
    'user_not_found' => userNotFound,
    'query_too_short' => queryTooShort,
    'title_required' => titleRequired,
    'title_too_long' => titleTooLong,
    'body_required' => bodyRequired,
    'body_too_long' => bodyTooLong,
    'area_not_found' => areaNotFound,
    'announcement_already_ended' => announcementAlreadyEnded,
    'invalid_version' || 'invalid_platform' => invalidVersion,
    'moderator_requires_adult' => moderatorRequiresAdult,
    'moderator_outside_area' => moderatorOutsideArea,
    'group_missing' => groupMissing,
    'already_local_moderator' => alreadyLocalModerator,
    'group_request_not_found' ||
    'group_request_not_pending' ||
    'announcement_not_found' ||
    'local_moderator_not_found' ||
    'message_not_found' ||
    'message_already_hidden' ||
    'message_not_reported' ||
    'message_author_deleted' => stale,
    _ => network,
  };
}

class AdminException implements Exception {
  const AdminException(this.failure);

  final AdminFailure failure;

  @override
  String toString() => 'AdminException($failure)';
}

/// Adminul conectat („Sami · Admin”).
@immutable
class AdminIdentity {
  const AdminIdentity({required this.userId, required this.displayName});

  final String userId;
  final String displayName;
}

/// Cifrele din meniu.
@immutable
class AdminOverview {
  const AdminOverview({required this.pendingRequests, required this.openReports});

  final int pendingRequests;
  final int openReports;
}

enum AdminRequestStatus { pending, approved, rejected, withdrawn }

/// O cerere de grup, în tabelul „Cereri de grupuri”.
@immutable
class AdminGroupRequest {
  const AdminGroupRequest({
    required this.id,
    required this.areaName,
    required this.county,
    required this.requesterName,
    required this.requesterSince,
    required this.createdAt,
    required this.wantsModerator,
    this.status = AdminRequestStatus.pending,
  });

  final String id;
  final String areaName;
  final String county;

  /// `null` dacă cel care a cerut și-a șters contul.
  final String? requesterName;
  final DateTime? requesterSince;
  final DateTime createdAt;
  final bool wantsModerator;
  final AdminRequestStatus status;
}

/// „în așteptare”, „aprobate în luna aceasta”, „respinse” (tot luna curentă).
@immutable
class AdminRequestCounts {
  const AdminRequestCounts({required this.pending, required this.approvedThisMonth, required this.rejectedThisMonth});

  final int pending;
  final int approvedThisMonth;
  final int rejectedThisMonth;
}

/// Un rezultat din căutarea utilizatorilor: fără email și fără telefon.
@immutable
class AdminUser {
  const AdminUser({
    required this.userId,
    required this.displayName,
    required this.memberSince,
    this.locality,
    this.county,
    this.ageGroup,
    this.suspended = false,
    this.suspendedUntil,
    this.isAdmin = false,
    this.moderatorAreas = const [],
  });

  final String userId;
  final String displayName;
  final DateTime memberSince;
  final String? locality;
  final String? county;

  /// `under_16`, `16_17`, `18_plus` sau `null` (nu a răspuns).
  final String? ageGroup;
  final bool suspended;

  /// `null` cu [suspended] = definitiv.
  final DateTime? suspendedUntil;
  final bool isAdmin;
  final List<String> moderatorAreas;
}

/// O suspendare din istoricul unui cont.
@immutable
class AdminSuspension {
  const AdminSuspension({
    required this.id,
    required this.reason,
    required this.startsAt,
    required this.active,
    this.endsAt,
    this.createdByName,
    this.liftedAt,
    this.liftReason,
  });

  final String id;
  final String reason;
  final DateTime startsAt;

  /// `null` = definitivă.
  final DateTime? endsAt;
  final String? createdByName;
  final DateTime? liftedAt;
  final String? liftReason;
  final bool active;
}

/// O zonă (localitate sau sector), pentru anunțuri și moderatori.
@immutable
class AdminArea {
  const AdminArea({required this.id, required this.name, required this.county, this.hasGroups = false});

  final String id;
  final String name;
  final String county;
  final bool hasGroups;
}

@immutable
class AdminAnnouncement {
  const AdminAnnouncement({
    required this.id,
    required this.title,
    required this.body,
    required this.startsAt,
    required this.active,
    this.areaName,
    this.county,
    this.endsAt,
    this.createdByName,
  });

  final String id;
  final String title;
  final String body;
  final DateTime startsAt;
  final bool active;

  /// `null` = toate zonele.
  final String? areaName;
  final String? county;
  final DateTime? endsAt;
  final String? createdByName;
}

@immutable
class AdminLocalModerator {
  const AdminLocalModerator({
    required this.userId,
    required this.displayName,
    required this.areaId,
    required this.areaName,
    required this.county,
    required this.grantedAt,
    required this.active,
  });

  final String userId;
  final String displayName;
  final String areaId;
  final String areaName;
  final String county;
  final DateTime grantedAt;

  /// Rolul se aplică acum (adult, locuiește în zonă, nesuspendat).
  final bool active;
}

/// Un rând din jurnalul acțiunilor (doar de citit).
@immutable
class AuditEntry {
  const AuditEntry({
    required this.id,
    required this.at,
    required this.action,
    this.actorName,
    this.targetName,
    this.details = const {},
  });

  final int id;
  final DateTime at;
  final String action;
  final String? actorName;
  final String? targetName;
  final Map<String, Object?> details;
}

/// Versiunile minime ale aplicației (`null` = fără minim).
@immutable
class AdminMinVersions {
  const AdminMinVersions({this.android, this.ios});

  final String? android;
  final String? ios;
}

/// Versiunea scrisă în panou: trei numere („1.3.0”), ca pe server.
abstract final class AdminVersionInput {
  static final RegExp _pattern = RegExp(r'^\d{1,4}\.\d{1,4}\.\d{1,4}$');

  static bool isValid(String text) => _pattern.hasMatch(text.trim());
}

/// Acțiunile din jurnal (`private.audit_log.action`). Una necunoscută (o migrare nouă) rămâne
/// [other], cu numele de pe server.
enum AuditAction {
  roleSet('role.set'),
  accountDeleted('account.deleted'),
  groupsCreated('groups.created'),
  termAdded('filter.term_added'),
  termRemoved('filter.term_removed'),
  requestApproved('group_request.approved'),
  requestRejected('group_request.rejected'),
  moderatorGranted('local_moderator.granted'),
  moderatorRevoked('local_moderator.revoked'),
  messageHidden('moderation.hidden'),
  messageRestored('moderation.restored'),
  userSuspended('user.suspended'),
  userUnsuspended('user.unsuspended'),
  announcementCreated('announcement.created'),
  announcementEnded('announcement.ended'),
  minVersion('app.min_version'),

  /// Curățarea zilnică (`private.purge_retention`), doar cu numerele.
  retentionPurged('retention.purged'),
  other('');

  const AuditAction(this.serverName);

  final String serverName;

  static AuditAction fromServer(String name) =>
      values.firstWhere((a) => a != other && a.serverName == name, orElse: () => other);
}

/// Cât stă un anunț: 7 sau 30 de zile, ori până îl oprește un admin.
enum AnnouncementLength {
  week(7),
  month(30),
  open(null);

  const AnnouncementLength(this.days);

  final int? days;

  /// Finalul anunțului, de la [now]; `null` = până la oprire.
  DateTime? until(DateTime now) => switch (days) {
    final days? => now.add(Duration(days: days)),
    null => null,
  };
}

/// Ce se scrie în formularul unui anunț, verificat ca pe server (titlul 1–80, textul 1–500).
abstract final class AnnouncementInput {
  static const int titleMax = 80;
  static const int bodyMax = 500;

  /// Prima problemă, în ordinea câmpurilor, sau `null` dacă se poate trimite.
  static AdminFailure? check({required String title, required String body}) {
    final t = title.trim();
    final b = body.trim();
    if (t.isEmpty) return AdminFailure.titleRequired;
    // `runes`: ca `char_length` pe server (un emoji = un caracter).
    if (t.runes.length > titleMax) return AdminFailure.titleTooLong;
    if (b.isEmpty) return AdminFailure.bodyRequired;
    if (b.runes.length > bodyMax) return AdminFailure.bodyTooLong;
    return null;
  }
}
