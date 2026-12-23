import '../../features/community/domain/moderation.dart';
import '../domain/admin_models.dart';
import 'admin_repository.dart';

/// Panoul fără server (teste de widget): datele de mai jos, cu efectele acțiunilor.
class InMemoryAdminRepository implements AdminRepository {
  InMemoryAdminRepository({
    this.identity = const AdminIdentity(userId: 'admin', displayName: 'Sami P.'),
    List<AdminGroupRequest> requests = const [],
    List<ModerationCase> reports = const [],
    List<ModerationCase> hidden = const [],
    List<AdminUser> users = const [],
    List<AdminArea> areas = const [],
    List<AdminAnnouncement> announcements = const [],
    List<AdminLocalModerator> moderators = const [],
    List<AuditEntry> audit = const [],
    this.versions = const AdminMinVersions(),
    this.now,
  }) : requests = [...requests],
       openReports = [...reports],
       hiddenReports = [...hidden],
       users = [...users],
       areas = [...areas],
       announcementList = [...announcements],
       moderators = [...moderators],
       audit = [...audit];

  AdminIdentity identity;
  final List<AdminGroupRequest> requests;
  final List<ModerationCase> openReports;
  final List<ModerationCase> hiddenReports;
  final List<AdminUser> users;
  final List<AdminArea> areas;
  final List<AdminAnnouncement> announcementList;
  final List<AdminLocalModerator> moderators;
  final List<AuditEntry> audit;
  final Map<String, List<AdminSuspension>> suspensionHistory = {};
  AdminMinVersions versions;
  final DateTime Function()? now;

  /// Următorul apel aruncă asta.
  AdminException? failNext;

  /// Contul are rolul `admin` (altfel `me` refuză cu [AdminFailure.notAdmin], ca serverul).
  bool isAdmin = true;

  /// Cu `InMemoryAdminAuth`: fără al doilea pas, `me` refuză cu [AdminFailure.mfaRequired].
  bool Function()? secondStepDone;

  /// Apelurile care schimbă ceva, ca text („approve:1”, „suspend:u1:Spam:null”).
  final List<String> calls = [];

  int approvedThisMonth = 0;
  int rejectedThisMonth = 0;

  DateTime get _now => now?.call() ?? DateTime.now();

  void _check() {
    if (failNext case final failure?) {
      failNext = null;
      throw failure;
    }
  }

  @override
  Future<AdminIdentity> me() async {
    _check();
    if (!isAdmin) throw const AdminException(AdminFailure.notAdmin);
    if (secondStepDone?.call() == false) throw const AdminException(AdminFailure.mfaRequired);
    return identity;
  }

  @override
  Future<AdminOverview> overview() async =>
      AdminOverview(pendingRequests: requests.length, openReports: openReports.length);

  @override
  Future<List<AdminGroupRequest>> groupRequests() async {
    _check();
    return [...requests];
  }

  @override
  Future<AdminRequestCounts> requestCounts() async => AdminRequestCounts(
    pending: requests.length,
    approvedThisMonth: approvedThisMonth,
    rejectedThisMonth: rejectedThisMonth,
  );

  AdminGroupRequest _takeRequest(String id) {
    final index = requests.indexWhere((r) => r.id == id);
    if (index < 0) throw const AdminException(AdminFailure.stale);
    return requests.removeAt(index);
  }

  @override
  Future<void> approveRequest(String id) async {
    calls.add('approve:$id');
    _check();
    _takeRequest(id);
    approvedThisMonth++;
  }

  @override
  Future<void> rejectRequest(String id, String reason) async {
    calls.add('reject:$id:$reason');
    _check();
    if (reason.trim().isEmpty) throw const AdminException(AdminFailure.reasonRequired);
    _takeRequest(id);
    rejectedThisMonth++;
  }

  @override
  Future<List<ModerationCase>> reports(ModerationView view) async {
    _check();
    return [
      ...switch (view) {
        ModerationView.open => openReports,
        ModerationView.hidden => hiddenReports,
      },
    ];
  }

  ModerationCase _takeCase(String messageId) {
    for (final list in [openReports, hiddenReports]) {
      final index = list.indexWhere((c) => c.messageId == messageId);
      if (index >= 0) return list.removeAt(index);
    }
    throw const AdminException(AdminFailure.stale);
  }

  @override
  Future<void> hideMessage(String messageId) async {
    calls.add('hide:$messageId');
    _check();
    final item = _takeCase(messageId);
    hiddenReports.insert(
      0,
      ModerationCase(
        messageId: item.messageId,
        groupKind: item.groupKind,
        areaName: item.areaName,
        createdAt: item.createdAt,
        status: ModerationStatus.hiddenByModerator,
        text: item.text,
        authorName: item.authorName,
        authorId: item.authorId,
        reasons: item.reasons,
        filtered: item.filtered,
        blocked: item.blocked,
      ),
    );
  }

  @override
  Future<void> restoreMessage(String messageId) async {
    calls.add('restore:$messageId');
    _check();
    _takeCase(messageId);
  }

  @override
  Future<List<AdminUser>> searchUsers(String query) async {
    _check();
    final q = query.trim().toLowerCase();
    if (q.length < 2) throw const AdminException(AdminFailure.queryTooShort);
    return [
      for (final user in users)
        if (user.displayName.toLowerCase().startsWith(q)) user,
    ];
  }

  @override
  Future<List<AdminSuspension>> suspensions(String userId) async => [...?suspensionHistory[userId]];

  int _replaceUser(String userId) {
    final index = users.indexWhere((u) => u.userId == userId);
    if (index < 0) throw const AdminException(AdminFailure.userNotFound);
    return index;
  }

  AdminUser _withSuspension(AdminUser user, {required bool suspended, DateTime? until}) => AdminUser(
    userId: user.userId,
    displayName: user.displayName,
    memberSince: user.memberSince,
    locality: user.locality,
    county: user.county,
    ageGroup: user.ageGroup,
    suspended: suspended,
    suspendedUntil: until,
    isAdmin: user.isAdmin,
    moderatorAreas: user.moderatorAreas,
  );

  @override
  Future<void> suspend(String userId, {required String reason, DateTime? until}) async {
    calls.add('suspend:$userId:$reason:${until?.toIso8601String()}');
    _check();
    if (reason.trim().isEmpty) throw const AdminException(AdminFailure.reasonRequired);
    final index = _replaceUser(userId);
    final user = users[index];
    if (user.userId == identity.userId) throw const AdminException(AdminFailure.cannotSuspendSelf);
    if (user.isAdmin) throw const AdminException(AdminFailure.cannotSuspendAdmin);
    if (user.suspended) throw const AdminException(AdminFailure.alreadySuspended);
    users[index] = _withSuspension(user, suspended: true, until: until);
    suspensionHistory
        .putIfAbsent(userId, () => [])
        .insert(
          0,
          AdminSuspension(
            id: '${suspensionHistory.values.fold(0, (n, list) => n + list.length) + 1}',
            reason: reason.trim(),
            startsAt: _now,
            endsAt: until,
            createdByName: identity.displayName,
            active: true,
          ),
        );
  }

  @override
  Future<void> liftSuspension(String userId, {required String reason}) async {
    calls.add('lift:$userId:$reason');
    _check();
    if (reason.trim().isEmpty) throw const AdminException(AdminFailure.reasonRequired);
    final index = _replaceUser(userId);
    if (!users[index].suspended) throw const AdminException(AdminFailure.suspensionNotFound);
    users[index] = _withSuspension(users[index], suspended: false);
    final history = suspensionHistory[userId];
    if (history != null && history.isNotEmpty) {
      final s = history.first;
      history[0] = AdminSuspension(
        id: s.id,
        reason: s.reason,
        startsAt: s.startsAt,
        endsAt: s.endsAt,
        createdByName: s.createdByName,
        liftedAt: _now,
        liftReason: reason.trim(),
        active: false,
      );
    }
  }

  @override
  Future<List<AdminArea>> searchAreas(String query) async {
    final q = query.trim().toLowerCase();
    if (q.length < 2) throw const AdminException(AdminFailure.queryTooShort);
    return [
      for (final area in areas)
        if (area.name.toLowerCase().startsWith(q)) area,
    ];
  }

  @override
  Future<List<AdminAnnouncement>> announcements({bool includeEnded = true}) async {
    _check();
    return [
      for (final a in announcementList)
        if (includeEnded || a.active) a,
    ];
  }

  @override
  Future<void> createAnnouncement({
    String? areaId,
    required String title,
    required String body,
    DateTime? until,
  }) async {
    calls.add('announce:${areaId ?? 'all'}:$title');
    _check();
    if (title.trim().isEmpty) throw const AdminException(AdminFailure.titleRequired);
    if (body.trim().isEmpty) throw const AdminException(AdminFailure.bodyRequired);
    final area = areaId == null ? null : areas.firstWhere((a) => a.id == areaId);
    announcementList.insert(
      0,
      AdminAnnouncement(
        id: '${announcementList.length + 1}',
        title: title.trim(),
        body: body.trim(),
        startsAt: _now,
        active: true,
        areaName: area?.name,
        county: area?.county,
        endsAt: until,
        createdByName: identity.displayName,
      ),
    );
  }

  @override
  Future<void> endAnnouncement(String id) async {
    calls.add('end:$id');
    _check();
    final index = announcementList.indexWhere((a) => a.id == id);
    if (index < 0) throw const AdminException(AdminFailure.stale);
    final a = announcementList[index];
    if (!a.active) throw const AdminException(AdminFailure.announcementAlreadyEnded);
    announcementList[index] = AdminAnnouncement(
      id: a.id,
      title: a.title,
      body: a.body,
      startsAt: a.startsAt,
      active: false,
      areaName: a.areaName,
      county: a.county,
      endsAt: _now,
      createdByName: a.createdByName,
    );
  }

  @override
  Future<List<AdminLocalModerator>> localModerators() async {
    _check();
    return [...moderators];
  }

  @override
  Future<void> grantModerator(String userId, String areaId) async {
    calls.add('grant:$userId:$areaId');
    _check();
    final user = users[_replaceUser(userId)];
    final area = areas.firstWhere((a) => a.id == areaId);
    if (moderators.any((m) => m.userId == userId && m.areaId == areaId)) {
      throw const AdminException(AdminFailure.alreadyLocalModerator);
    }
    moderators.add(
      AdminLocalModerator(
        userId: userId,
        displayName: user.displayName,
        areaId: areaId,
        areaName: area.name,
        county: area.county,
        grantedAt: _now,
        active: true,
      ),
    );
  }

  @override
  Future<void> revokeModerator(String userId, String areaId) async {
    calls.add('revoke:$userId:$areaId');
    _check();
    final before = moderators.length;
    moderators.removeWhere((m) => m.userId == userId && m.areaId == areaId);
    if (moderators.length == before) throw const AdminException(AdminFailure.stale);
  }

  @override
  Future<List<AuditEntry>> auditLog({int? beforeId, int limit = 50}) async {
    _check();
    final sorted = [...audit]..sort((a, b) => b.id.compareTo(a.id));
    return [
      for (final entry in sorted)
        if (beforeId == null || entry.id < beforeId) entry,
    ].take(limit).toList();
  }

  @override
  Future<AdminMinVersions> minVersions() async => versions;

  @override
  Future<void> setMinVersion(String platform, String? version) async {
    calls.add('version:$platform:$version');
    _check();
    if (version != null && !AdminVersionInput.isValid(version)) throw const AdminException(AdminFailure.invalidVersion);
    versions = platform == 'ios'
        ? AdminMinVersions(android: versions.android, ios: version)
        : AdminMinVersions(android: version, ios: versions.ios);
  }
}
