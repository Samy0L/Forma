import 'dart:async';
import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/group_request.dart';

/// Cererile de grup pentru zona din profil. Aprobarea și respingerea le face un admin, din panou.
abstract interface class GroupRequestRepository {
  /// Starea zonei din profil; `null` fără acces la Comunitate.
  Future<GroupRequestState?> mine();

  /// „Cere grupul”. Aruncă [GroupRequestException].
  Future<void> request({required bool wantsModerator});

  /// „Retrage cererea”. Aruncă [GroupRequestException].
  Future<void> withdraw();

  /// Utilizatorul a văzut răspunsul.
  Future<void> markSeen();
}

/// Fără server (și în teste): zona are grupuri, deci nu e nimic de cerut, dacă testul nu spune altfel.
class InMemoryGroupRequestRepository implements GroupRequestRepository {
  InMemoryGroupRequestRepository({this.state = GroupRequestState.none, DateTime Function()? now})
    : _now = now ?? DateTime.now;

  GroupRequestState? state;
  final DateTime Function() _now;

  /// Următorul apel la [request] sau [withdraw] aruncă asta.
  GroupRequestException? failNext;

  final List<String> calls = [];
  int _next = 0;

  GroupRequestException? _takeFailure() {
    final failure = failNext;
    failNext = null;
    return failure;
  }

  @override
  Future<GroupRequestState?> mine() async => state;

  @override
  Future<void> request({required bool wantsModerator}) async {
    calls.add('request:$wantsModerator');
    if (_takeFailure() case final failure?) throw failure;
    final current = state ?? GroupRequestState.none;
    state = GroupRequestState(
      hasGroups: current.hasGroups,
      pendingByOther: false,
      mine: GroupRequest(
        id: 'r${_next++}',
        status: GroupRequestStatus.pending,
        wantsModerator: wantsModerator,
        createdAt: _now(),
      ),
    );
  }

  @override
  Future<void> withdraw() async {
    calls.add('withdraw');
    if (_takeFailure() case final failure?) throw failure;
    final current = state ?? GroupRequestState.none;
    state = GroupRequestState(hasGroups: current.hasGroups, pendingByOther: current.pendingByOther);
  }

  @override
  Future<void> markSeen() async {
    calls.add('markSeen');
    final current = state;
    final mine = current?.mine;
    if (current == null || mine == null || !mine.answered) return;
    state = GroupRequestState(
      hasGroups: current.hasGroups,
      pendingByOther: current.pendingByOther,
      mine: GroupRequest(
        id: mine.id,
        status: mine.status,
        wantsModerator: mine.wantsModerator,
        createdAt: mine.createdAt,
        decidedAt: mine.decidedAt,
        reason: mine.reason,
        seen: true,
      ),
    );
  }
}

/// Funcțiile `my_group_request`, `request_group`, `withdraw_group_request` și
/// `mark_group_request_seen` din migrarea `20261223100000_group_requests.sql`.
class SupabaseGroupRequestRepository implements GroupRequestRepository {
  SupabaseGroupRequestRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<GroupRequestState?> mine() async {
    final data = await _client.rpc<Object?>('my_group_request');
    return data is Map ? parse(data.cast<String, Object?>()) : null;
  }

  @override
  Future<void> request({required bool wantsModerator}) =>
      _guard(() => _client.rpc<Object?>('request_group', params: {'wants_moderator': wantsModerator}));

  @override
  Future<void> withdraw() => _guard(() => _client.rpc<Object?>('withdraw_group_request'));

  @override
  Future<void> markSeen() async => _client.rpc<Object?>('mark_group_request_seen');

  Future<void> _guard(Future<Object?> Function() call) async {
    try {
      await call();
    } on PostgrestException catch (e) {
      throw failure(e);
    } on SocketException {
      throw const GroupRequestException(GroupRequestFailure.network);
    } on TimeoutException {
      throw const GroupRequestException(GroupRequestFailure.network);
    } on Exception {
      // De ex. ClientException din `http`, fără rețea.
      throw const GroupRequestException(GroupRequestFailure.network);
    }
  }

  /// Refuzurile serverului, cu numele lor ca mesaj.
  static GroupRequestException failure(PostgrestException e) => switch (e.message) {
    'group_request_pending' => const GroupRequestException(GroupRequestFailure.pending),
    'group_exists' => const GroupRequestException(GroupRequestFailure.groupExists),
    'group_request_too_soon' => GroupRequestException(
      GroupRequestFailure.tooSoon,
      DateTime.tryParse('${e.details}')?.toLocal(),
    ),
    'group_request_limit' => const GroupRequestException(GroupRequestFailure.limit),
    _ => const GroupRequestException(GroupRequestFailure.rejected),
  };

  /// `{area_id, has_groups, pending_by_other, mine: {id, status, wants_moderator, created_at,
  /// decided_at, reason, seen} | null}`.
  static GroupRequestState parse(Map<String, Object?> data) {
    final raw = data['mine'];
    final mine = raw is Map ? raw.cast<String, Object?>() : null;
    final status = mine == null ? null : GroupRequestStatus.values.asNameMap()[mine['status']];
    return GroupRequestState(
      hasGroups: data['has_groups'] == true,
      pendingByOther: data['pending_by_other'] == true,
      mine: mine == null || status == null
          ? null
          : GroupRequest(
              id: '${mine['id']}',
              status: status,
              wantsModerator: mine['wants_moderator'] == true,
              createdAt: DateTime.parse(mine['created_at']! as String).toLocal(),
              decidedAt: switch (mine['decided_at']) {
                final String at => DateTime.parse(at).toLocal(),
                _ => null,
              },
              reason: mine['reason'] as String?,
              seen: mine['seen'] == true,
            ),
    );
  }
}
