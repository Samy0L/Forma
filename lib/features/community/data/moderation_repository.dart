import 'dart:async';
import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/community.dart';
import '../domain/moderation.dart';

/// Moderarea pentru moderatorii locali (funcțiile din `20261223110000_local_moderators.sql`).
abstract interface class ModerationRepository {
  /// `null` pentru cine nu e moderator local (sau nu mai e: rol luat, mutare, vârstă).
  Future<ModerationSummary?> mine();

  Future<List<ModerationCase>> cases(ModerationView view);

  /// Aruncă [ModerationException].
  Future<void> hide(String messageId);

  /// Aruncă [ModerationException].
  Future<void> restore(String messageId);
}

/// Pentru teste și pentru aplicația fără server (acolo nu există moderatori: [summary] e `null`).
class InMemoryModerationRepository implements ModerationRepository {
  InMemoryModerationRepository({
    this.summary,
    List<ModerationCase> open = const [],
    List<ModerationCase> hidden = const [],
  }) : open = [...open],
       hidden = [...hidden];

  ModerationSummary? summary;
  final List<ModerationCase> open;
  final List<ModerationCase> hidden;

  /// Următoarea decizie aruncă asta.
  ModerationException? failNext;
  final List<String> calls = [];

  @override
  Future<ModerationSummary?> mine() async {
    final current = summary;
    return current == null ? null : ModerationSummary(areas: current.areas, open: open.length);
  }

  @override
  Future<List<ModerationCase>> cases(ModerationView view) async => summary == null
      ? throw const ModerationException(ModerationFailure.notAllowed)
      : [
          ...switch (view) {
            ModerationView.open => open,
            ModerationView.hidden => hidden,
          },
        ];

  ModerationCase _take(String messageId) {
    if (failNext case final failure?) {
      failNext = null;
      throw failure;
    }
    final index = open.indexWhere((c) => c.messageId == messageId);
    if (index >= 0) return open.removeAt(index);
    final hiddenIndex = hidden.indexWhere((c) => c.messageId == messageId);
    if (hiddenIndex >= 0) return hidden.removeAt(hiddenIndex);
    throw const ModerationException(ModerationFailure.stale);
  }

  @override
  Future<void> hide(String messageId) async {
    calls.add('hide:$messageId');
    final item = _take(messageId);
    if (item.authorDeleted) return;
    hidden.insert(
      0,
      ModerationCase(
        messageId: item.messageId,
        groupKind: item.groupKind,
        areaName: item.areaName,
        createdAt: item.createdAt,
        status: ModerationStatus.hiddenByModerator,
        text: item.text,
        workoutTitle: item.workoutTitle,
        exerciseCount: item.exerciseCount,
        newRecords: item.newRecords,
        authorName: item.authorName,
        authorId: item.authorId,
        reasons: item.reasons,
        filtered: item.filtered,
        blocked: item.blocked,
        lastReportedAt: item.lastReportedAt,
      ),
    );
  }

  @override
  Future<void> restore(String messageId) async {
    calls.add('restore:$messageId');
    _take(messageId);
  }
}

class SupabaseModerationRepository implements ModerationRepository {
  SupabaseModerationRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<ModerationSummary?> mine() async {
    final data = await _client.rpc<Object?>('my_moderation');
    return data is Map ? parseSummary(data.cast<String, Object?>()) : null;
  }

  @override
  Future<List<ModerationCase>> cases(ModerationView view) async {
    final rows = await _guard(() => _client.rpc<Object?>('moderation_cases', params: {'view': view.name}));
    return [
      for (final row in rows is List ? rows : const [])
        if (row is Map) ?parseCase(row.cast<String, Object?>()),
    ];
  }

  @override
  Future<void> hide(String messageId) =>
      _guard(() => _client.rpc<Object?>('moderate_hide_message', params: {'message_id': messageId}));

  @override
  Future<void> restore(String messageId) =>
      _guard(() => _client.rpc<Object?>('moderate_restore_message', params: {'message_id': messageId}));

  Future<Object?> _guard(Future<Object?> Function() call) async {
    try {
      return await call();
    } on PostgrestException catch (e) {
      throw failure(e);
    } on SocketException {
      throw const ModerationException(ModerationFailure.network);
    } on TimeoutException {
      throw const ModerationException(ModerationFailure.network);
    } on Exception {
      // De ex. ClientException din `http`, fără rețea.
      throw const ModerationException(ModerationFailure.network);
    }
  }

  /// Refuzurile serverului, cu numele lor ca mesaj.
  static ModerationException failure(PostgrestException e) => switch (e.message) {
    'moderator_required' => const ModerationException(ModerationFailure.notAllowed),
    'message_not_found' ||
    'message_already_hidden' ||
    'message_not_reported' ||
    'message_author_deleted' => const ModerationException(ModerationFailure.stale),
    _ => const ModerationException(ModerationFailure.network),
  };

  /// `{areas: [{id, name, county}], open}`.
  static ModerationSummary parseSummary(Map<String, Object?> data) => ModerationSummary(
    areas: [
      for (final area in data['areas'] is List ? data['areas']! as List : const [])
        if (area is Map) ModerationArea(id: '${area['id']}', name: '${area['name']}', county: '${area['county']}'),
    ],
    open: (data['open'] as num?)?.toInt() ?? 0,
  );

  static const _reasons = {
    'spam': ReportReason.spam,
    'harassment': ReportReason.harassment,
    'inappropriate': ReportReason.inappropriate,
    'dangerous_advice': ReportReason.dangerousAdvice,
    'other': ReportReason.other,
  };

  static const _statuses = {
    'in_review': ModerationStatus.inReview,
    'auto_hidden': ModerationStatus.autoHidden,
    'hidden_by_moderator': ModerationStatus.hiddenByModerator,
  };

  /// Un rând din `moderation_cases`; `null` dacă grupul sau starea sunt necunoscute (server mai nou).
  static ModerationCase? parseCase(Map<String, Object?> row) {
    final kind = GroupKind.values.asNameMap()[row['group_kind']];
    final status = _statuses[row['status']];
    if (kind == null || status == null) return null;
    final reasons = row['reasons'] is List ? (row['reasons']! as List).map((r) => '$r').toList() : const <String>[];
    return ModerationCase(
      messageId: '${row['message_id']}',
      groupKind: kind,
      areaName: '${row['area_name']}',
      createdAt: DateTime.parse(row['created_at']! as String).toLocal(),
      status: status,
      text: row['body'] as String?,
      workoutTitle: row['workout_title'] as String?,
      exerciseCount: (row['exercise_count'] as num?)?.toInt(),
      newRecords: (row['new_records'] as num?)?.toInt(),
      authorName: row['author_name'] as String?,
      authorId: row['author_id'] as String?,
      openReports: (row['open_reports'] as num?)?.toInt() ?? 0,
      reasons: [for (final r in reasons) ?_reasons[r]],
      filtered: reasons.contains('word_filter'),
      blocked: reasons.contains('blocked'),
      lastReportedAt: switch (row['last_reported_at']) {
        final String at => DateTime.parse(at).toLocal(),
        _ => null,
      },
    );
  }
}
