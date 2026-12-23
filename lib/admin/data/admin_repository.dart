import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../features/community/data/moderation_repository.dart';
import '../../features/community/domain/moderation.dart';
import '../domain/admin_models.dart';

/// Acțiunile panoului. Toate trec prin funcțiile de pe server (`admin_*`, `moderation_cases`,
/// `moderate_*`), care verifică rolul și sesiunea în doi pași și scriu în jurnal. Panoul nu are
/// cheia `service_role`. Toate metodele aruncă [AdminException].
abstract interface class AdminRepository {
  Future<AdminIdentity> me();
  Future<AdminOverview> overview();

  Future<List<AdminGroupRequest>> groupRequests();
  Future<AdminRequestCounts> requestCounts();
  Future<void> approveRequest(String id);
  Future<void> rejectRequest(String id, String reason);

  /// Raportările din toate zonele ([ModerationView.open]) sau mesajele ascunse de moderare.
  Future<List<ModerationCase>> reports(ModerationView view);
  Future<void> hideMessage(String messageId);

  /// „Restabilește” (mesaj ascuns) sau „Respinge raportul” (mesaj încă vizibil).
  Future<void> restoreMessage(String messageId);

  Future<List<AdminUser>> searchUsers(String query);
  Future<List<AdminSuspension>> suspensions(String userId);

  /// [until] `null` = definitivă.
  Future<void> suspend(String userId, {required String reason, DateTime? until});
  Future<void> liftSuspension(String userId, {required String reason});

  Future<List<AdminArea>> searchAreas(String query);
  Future<List<AdminAnnouncement>> announcements({bool includeEnded = true});

  /// [areaId] `null` = toate zonele; [until] `null` = până la oprire.
  Future<void> createAnnouncement({String? areaId, required String title, required String body, DateTime? until});
  Future<void> endAnnouncement(String id);

  Future<List<AdminLocalModerator>> localModerators();
  Future<void> grantModerator(String userId, String areaId);
  Future<void> revokeModerator(String userId, String areaId);

  /// Cele mai noi întâi; [beforeId] pentru pagina următoare.
  Future<List<AuditEntry>> auditLog({int? beforeId, int limit = 50});

  Future<AdminMinVersions> minVersions();

  /// [version] `null` = fără minim.
  Future<void> setMinVersion(String platform, String? version);
}

class SupabaseAdminRepository implements AdminRepository {
  SupabaseAdminRepository(this._client);

  final SupabaseClient _client;

  Future<T> _call<T>(String function, [Map<String, Object?>? params]) async {
    try {
      return await _client.rpc<T>(function, params: params);
    } on PostgrestException catch (e) {
      throw AdminException(
        e.message == 'moderator_required' ? AdminFailure.notAdmin : AdminFailure.fromServer(e.message),
      );
    } on AuthException {
      throw const AdminException(AdminFailure.mfaRequired);
    } on Exception {
      // Fără rețea: ClientException, SocketException, TimeoutException.
      throw const AdminException(AdminFailure.network);
    }
  }

  Future<List<Map<String, Object?>>> _rows(String function, [Map<String, Object?>? params]) async {
    final rows = await _call<Object?>(function, params);
    return [
      for (final row in rows is List ? rows : const [])
        if (row is Map) row.cast<String, Object?>(),
    ];
  }

  Future<Map<String, Object?>> _object(String function) async {
    final data = await _call<Object?>(function);
    return data is Map ? data.cast<String, Object?>() : const {};
  }

  static DateTime _date(Object? value) => DateTime.parse(value! as String).toLocal();

  static DateTime? _dateOrNull(Object? value) => value is String ? DateTime.parse(value).toLocal() : null;

  static int _int(Object? value) => (value as num?)?.toInt() ?? 0;

  @override
  Future<AdminIdentity> me() async {
    final data = await _object('admin_me');
    return AdminIdentity(userId: '${data['user_id']}', displayName: '${data['display_name'] ?? ''}');
  }

  @override
  Future<AdminOverview> overview() async {
    final data = await _object('admin_overview');
    return AdminOverview(pendingRequests: _int(data['pending_requests']), openReports: _int(data['open_reports']));
  }

  @override
  Future<List<AdminGroupRequest>> groupRequests() async => [
    for (final row in await _rows('admin_group_requests', {'status_filter': 'pending'})) parseRequest(row),
  ];

  static AdminGroupRequest parseRequest(Map<String, Object?> row) => AdminGroupRequest(
    id: '${row['id']}',
    areaName: '${row['area_name']}',
    county: '${row['county']}',
    requesterName: row['requester_name'] as String?,
    requesterSince: _dateOrNull(row['requester_since']),
    createdAt: _date(row['created_at']),
    wantsModerator: row['wants_moderator'] == true,
    status: AdminRequestStatus.values.asNameMap()[row['status']] ?? AdminRequestStatus.pending,
  );

  @override
  Future<AdminRequestCounts> requestCounts() async {
    final data = await _object('admin_group_request_counts');
    return AdminRequestCounts(
      pending: _int(data['pending']),
      approvedThisMonth: _int(data['approved_this_month']),
      rejectedThisMonth: _int(data['rejected_this_month']),
    );
  }

  @override
  Future<void> approveRequest(String id) =>
      _call<Object?>('admin_approve_group_request', {'request_id': int.parse(id)});

  @override
  Future<void> rejectRequest(String id, String reason) =>
      _call<Object?>('admin_reject_group_request', {'request_id': int.parse(id), 'reason': reason});

  @override
  Future<List<ModerationCase>> reports(ModerationView view) async => [
    for (final row in await _rows('moderation_cases', {'view': view.name}))
      ?SupabaseModerationRepository.parseCase(row),
  ];

  @override
  Future<void> hideMessage(String messageId) => _call<Object?>('moderate_hide_message', {'message_id': messageId});

  @override
  Future<void> restoreMessage(String messageId) =>
      _call<Object?>('moderate_restore_message', {'message_id': messageId});

  @override
  Future<List<AdminUser>> searchUsers(String query) async => [
    for (final row in await _rows('admin_search_users', {'query': query})) parseUser(row),
  ];

  static AdminUser parseUser(Map<String, Object?> row) => AdminUser(
    userId: '${row['user_id']}',
    displayName: '${row['display_name']}',
    memberSince: _date(row['member_since']),
    locality: row['locality'] as String?,
    county: row['county'] as String?,
    ageGroup: row['age_group'] as String?,
    suspended: row['suspended'] == true,
    suspendedUntil: _dateOrNull(row['suspended_until']),
    isAdmin: row['is_admin'] == true,
    moderatorAreas: [
      for (final area in row['moderator_areas'] is List ? row['moderator_areas']! as List : const []) '$area',
    ],
  );

  @override
  Future<List<AdminSuspension>> suspensions(String userId) async => [
    for (final row in await _rows('admin_user_suspensions', {'target_user': userId}))
      AdminSuspension(
        id: '${row['id']}',
        reason: '${row['reason']}',
        startsAt: _date(row['starts_at']),
        endsAt: _dateOrNull(row['ends_at']),
        createdByName: row['created_by_name'] as String?,
        liftedAt: _dateOrNull(row['lifted_at']),
        liftReason: row['lift_reason'] as String?,
        active: row['active'] == true,
      ),
  ];

  @override
  Future<void> suspend(String userId, {required String reason, DateTime? until}) => _call<Object?>(
    'admin_suspend_user',
    {'target_user': userId, 'reason': reason, 'until': until?.toUtc().toIso8601String()},
  );

  @override
  Future<void> liftSuspension(String userId, {required String reason}) =>
      _call<Object?>('admin_lift_suspension', {'target_user': userId, 'reason': reason});

  @override
  Future<List<AdminArea>> searchAreas(String query) async => [
    for (final row in await _rows('admin_search_areas', {'query': query}))
      AdminArea(
        id: '${row['area_id']}',
        name: '${row['name']}',
        county: '${row['county']}',
        hasGroups: row['has_groups'] == true,
      ),
  ];

  @override
  Future<List<AdminAnnouncement>> announcements({bool includeEnded = true}) async => [
    for (final row in await _rows('admin_announcements', {'include_ended': includeEnded}))
      AdminAnnouncement(
        id: '${row['id']}',
        title: '${row['title']}',
        body: '${row['body']}',
        startsAt: _date(row['starts_at']),
        active: row['active'] == true,
        areaName: row['area_name'] as String?,
        county: row['county'] as String?,
        endsAt: _dateOrNull(row['ends_at']),
        createdByName: row['created_by_name'] as String?,
      ),
  ];

  @override
  Future<void> createAnnouncement({String? areaId, required String title, required String body, DateTime? until}) =>
      _call<Object?>('admin_create_announcement', {
        'area': areaId == null ? null : int.parse(areaId),
        'title': title,
        'body': body,
        'until': until?.toUtc().toIso8601String(),
      });

  @override
  Future<void> endAnnouncement(String id) =>
      _call<Object?>('admin_end_announcement', {'announcement_id': int.parse(id)});

  @override
  Future<List<AdminLocalModerator>> localModerators() async => [
    for (final row in await _rows('admin_local_moderators'))
      AdminLocalModerator(
        userId: '${row['user_id']}',
        displayName: '${row['display_name']}',
        areaId: '${row['area_id']}',
        areaName: '${row['area_name']}',
        county: '${row['county']}',
        grantedAt: _date(row['granted_at']),
        active: row['active'] == true,
      ),
  ];

  @override
  Future<void> grantModerator(String userId, String areaId) =>
      _call<Object?>('admin_grant_local_moderator', {'target_user': userId, 'area': int.parse(areaId)});

  @override
  Future<void> revokeModerator(String userId, String areaId) =>
      _call<Object?>('admin_revoke_local_moderator', {'target_user': userId, 'area': int.parse(areaId)});

  @override
  Future<List<AuditEntry>> auditLog({int? beforeId, int limit = 50}) async => [
    for (final row in await _rows('admin_audit_log', {'before_id': beforeId, 'max_results': limit}))
      AuditEntry(
        id: _int(row['id']),
        at: _date(row['at']),
        action: '${row['action']}',
        actorName: row['actor_name'] as String?,
        targetName: row['target_name'] as String?,
        details: row['details'] is Map ? (row['details']! as Map).cast<String, Object?>() : const {},
      ),
  ];

  @override
  Future<AdminMinVersions> minVersions() async {
    final data = await _object('app_requirements');
    return AdminMinVersions(android: data['android'] as String?, ios: data['ios'] as String?);
  }

  @override
  Future<void> setMinVersion(String platform, String? version) =>
      _call<Object?>('admin_set_min_version', {'platform': platform, 'version': version});
}
