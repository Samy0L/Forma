import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/chat_pages.dart';
import '../domain/community.dart';
import '../domain/community_settings.dart';
import 'community_test_data.dart';

/// Chatul grupurilor. Raportările și blocările se aplică imediat pe telefon (vezi `ChatFilter`)
/// și se transmit serverului, care le aplică și el (mesajele raportate și cele ale oamenilor
/// blocați nu mai ajung la utilizator).
abstract interface class ChatRepository {
  /// Mesajele grupului, de la cel mai vechi; un nou eveniment la fiecare schimbare. La început, doar
  /// cele mai noi; cele dinainte vin cu [loadOlder].
  Stream<List<ChatItem>> watch(String groupId);

  /// Adaugă în lista urmărită ([watch]) mesajele dinaintea celor încărcate. `false` când nu mai sunt.
  Future<bool> loadOlder(String groupId);

  /// [text] trebuie să treacă de `ChatText.normalize`, altfel [ArgumentError]. Dacă serverul nu-l
  /// primește, [ChatSendException].
  Future<ChatMessage> send(String groupId, String text);

  /// „Partajează ultimul antrenament”: singurul atașament posibil (fără poze, fără locație).
  Future<ActivityPost> shareWorkout(
    String groupId, {
    required String title,
    required int exerciseCount,
    required int newRecords,
  });

  /// Dă sau retrage „Bravo” pe un card de activitate.
  Future<void> toggleBravo(String itemId);

  Future<void> report(String itemId, ReportReason reason);

  /// „Blochează pe …” dintr-un mesaj: mesajul ajunge la moderare (motivul „blocat”), apoi autorul e
  /// blocat. O persoană contează o singură dată pentru același mesaj.
  Future<void> blockAuthor(String itemId, String memberId);

  Future<void> block(String memberId);

  Future<void> unblock(String memberId);

  /// Oamenii blocați, așa cum îi știe serverul (de ex. pe un telefon nou); `null` fără server,
  /// când lista de pe telefon e singura.
  Future<List<BlockedMember>?> blockedMembers();

  /// Ora celui mai nou mesaj de la altcineva din grupurile zonei, apoi a fiecărui mesaj nou de la
  /// altcineva, cât timp aplicația e deschisă (punctul de pe tabul Comunității). Mesajele pe care
  /// utilizatorul nu le vede (ascunse, ale oamenilor blocați, raportate) nu contează.
  Stream<DateTime> latestFromOthers();
}

/// Chatul în memorie, pornit cu datele de test. Nimeni nu răspunde. [rejects] și [hides]
/// simulează regulile serverului (limitele, filtrul de cuvinte).
class InMemoryChatRepository implements ChatRepository {
  InMemoryChatRepository({DateTime Function()? now, this.rejects, this.hides, this.pageSize})
    : _now = now ?? DateTime.now;

  /// Câte mesaje arată [watch] la început (`null`: toate), ca pe server; restul vin cu [loadOlder].
  final int? pageSize;
  final Map<String, int> _shown = {};

  final DateTime Function() _now;

  /// Eroarea cu care serverul ar refuza textul (`null`: îl primește).
  final ChatSendException? Function(String text)? rejects;

  /// Textul intră ascuns, la moderare (ca la un cuvânt din lista de filtrare).
  final bool Function(String text)? hides;

  final Map<String, List<ChatItem>> _groups = {};
  final StreamController<String> _changes = StreamController<String>.broadcast(sync: true);
  final StreamController<DateTime> _fromOthers = StreamController<DateTime>.broadcast(sync: true);
  int _next = 0;

  /// Ce s-ar trimite la moderare.
  final List<({String itemId, ReportReason reason})> reports = [];

  /// Mesajele trimise la moderare prin „Blochează” (motivul „blocat”).
  final List<String> blockReports = [];
  final Set<String> blocked = {};

  List<ChatItem> _items(String groupId) => _groups.putIfAbsent(groupId, () => CommunityTestData.seed(groupId, _now()));

  /// Ce vede [watch]: cele mai noi [pageSize] (plus paginile cerute cu [loadOlder]) și tot ce a venit după.
  List<ChatItem> _visible(String groupId) {
    final all = _items(groupId);
    final size = pageSize;
    if (size == null) return List.unmodifiable(all);
    final shown = _shown.putIfAbsent(groupId, () => size);
    return List.unmodifiable(all.length <= shown ? all : all.sublist(all.length - shown));
  }

  /// Mesaje vechi pentru teste (înaintea celor din datele de test).
  void seedOlder(String groupId, List<ChatItem> items) {
    _items(groupId).insertAll(0, items);
    _changes.add(groupId);
  }

  @override
  Future<bool> loadOlder(String groupId) async {
    final size = pageSize;
    if (size == null) return false;
    final all = _items(groupId);
    final shown = (_shown[groupId] ?? size) + size;
    _shown[groupId] = shown;
    _changes.add(groupId);
    return all.length > shown;
  }

  @override
  Stream<List<ChatItem>> watch(String groupId) {
    late final StreamController<List<ChatItem>> controller;
    StreamSubscription<String>? subscription;
    controller = StreamController<List<ChatItem>>(
      onListen: () {
        controller.add(_visible(groupId));
        subscription = _changes.stream
            .where((changed) => changed == groupId)
            .listen((_) => controller.add(_visible(groupId)));
      },
      onCancel: () => subscription?.cancel(),
    );
    return controller.stream;
  }

  void _add(ChatItem item) {
    _items(item.groupId).add(item);
    // Mesajele noi se văd mereu, ca pe server (pagina cea mai nouă se mută odată cu ele).
    if (_shown[item.groupId] case final shown?) _shown[item.groupId] = shown + 1;
    _changes.add(item.groupId);
  }

  String _id(String groupId) => '$groupId-me-${_next++}';

  @override
  Future<ChatMessage> send(String groupId, String text) async {
    final normalized = ChatText.normalize(text);
    if (normalized == null) throw ArgumentError.value(text, 'text', 'mesajul e gol sau prea lung');
    final rejection = rejects?.call(normalized);
    if (rejection != null) throw rejection;
    final message = ChatMessage(
      id: _id(groupId),
      groupId: groupId,
      author: CommunityTestData.me,
      mine: true,
      hidden: hides?.call(normalized) ?? false,
      sentAt: _now(),
      text: normalized,
    );
    _add(message);
    return message;
  }

  @override
  Future<ActivityPost> shareWorkout(
    String groupId, {
    required String title,
    required int exerciseCount,
    required int newRecords,
  }) async {
    final post = ActivityPost(
      id: _id(groupId),
      groupId: groupId,
      author: CommunityTestData.me,
      mine: true,
      sentAt: _now(),
      workoutTitle: title,
      exerciseCount: exerciseCount,
      newRecords: newRecords,
    );
    _add(post);
    return post;
  }

  @override
  Future<void> toggleBravo(String itemId) async {
    for (final entry in _groups.entries) {
      final items = entry.value;
      final i = items.indexWhere((item) => item.id == itemId);
      if (i < 0) continue;
      final item = items[i];
      if (item is! ActivityPost || item.mine) return;
      items[i] = item.toggleBravo();
      _changes.add(entry.key);
      return;
    }
  }

  @override
  Future<void> report(String itemId, ReportReason reason) async => reports.add((itemId: itemId, reason: reason));

  @override
  Future<void> blockAuthor(String itemId, String memberId) async {
    if (!reports.any((r) => r.itemId == itemId) && !blockReports.contains(itemId)) blockReports.add(itemId);
    blocked.add(memberId);
  }

  @override
  Future<void> block(String memberId) async => blocked.add(memberId);

  @override
  Future<void> unblock(String memberId) async => blocked.remove(memberId);

  @override
  Future<List<BlockedMember>?> blockedMembers() async => null;

  /// Un mesaj de la alt membru, ca venit de pe server (testele: punctul de pe tab).
  void receive(ChatItem item) {
    _add(item);
    _fromOthers.add(item.sentAt);
  }

  /// Datele de test nu primesc mesaje noi singure: doar cele din [receive].
  @override
  Stream<DateTime> latestFromOthers() => _fromOthers.stream;
}

/// Chatul pe server: mesajele din `group_messages` (regulile de acces ale tabelelor se aplică),
/// numele din `community_profiles`, iar schimbările vin prin Realtime. La fiecare eveniment
/// lista se reîncarcă de pe server, ca regulile (blocări, raportări, ascunderi) să rămână ale lui.
class SupabaseChatRepository implements ChatRepository {
  SupabaseChatRepository(this._client);

  final SupabaseClient _client;

  /// Câte mesaje are o pagină: întâi cele mai noi, apoi câte o pagină la [loadOlder].
  static const int pageSize = 100;

  /// Evenimentele apropiate (de ex. un mesaj și „Bravo”-ul lui) dau o singură reîncărcare.
  static const Duration refreshDelay = Duration(milliseconds: 250);

  final Map<String, ({String name, String avatar})> _names = {};
  final Set<_GroupFeed> _feeds = {};

  String get _me => _client.auth.currentUser?.id ?? '';

  @override
  Stream<List<ChatItem>> watch(String groupId) {
    late final _GroupFeed feed;
    late final StreamController<List<ChatItem>> controller;
    controller = StreamController<List<ChatItem>>(
      onListen: () {
        feed = _GroupFeed(groupId, ({olderThan}) => _load(groupId, olderThan: olderThan), controller);
        _feeds.add(feed);
        feed.channel = _client
            .channel('forma-group-$groupId-${identityHashCode(feed)}')
            .onPostgresChanges(
              event: PostgresChangeEvent.all,
              schema: 'public',
              table: 'messages',
              filter: PostgresChangeFilter(type: PostgresChangeFilterType.eq, column: 'group_id', value: groupId),
              callback: (_) => feed.refreshSoon(),
            )
            .onPostgresChanges(
              event: PostgresChangeEvent.all,
              schema: 'public',
              table: 'message_reactions',
              callback: (_) => feed.refreshSoon(),
            )
            // La (re)conectare, ce s-a pierdut între timp vine cu o reîncărcare.
            .subscribe((status, _) {
              if (status == RealtimeSubscribeStatus.subscribed) feed.refreshSoon();
            });
        unawaited(feed.refresh());
      },
      onCancel: () async {
        _feeds.remove(feed);
        feed.dispose();
        final channel = feed.channel;
        if (channel != null) await _client.removeChannel(channel);
      },
    );
    return controller.stream;
  }

  /// Reîncarcă grupurile deschise ([groupId] `null`: toate, de ex. după o blocare).
  void _refresh([String? groupId]) {
    for (final feed in _feeds) {
      if (groupId == null || feed.groupId == groupId) unawaited(feed.refresh());
    }
  }

  @override
  Future<bool> loadOlder(String groupId) async {
    var more = false;
    for (final feed in _feeds.toList()) {
      if (feed.groupId == groupId && await feed.loadOlder()) more = true;
    }
    return more;
  }

  Future<List<ChatItem>> _load(String groupId, {DateTime? olderThan}) async {
    final rows = await _client.rpc<List<dynamic>>(
      'group_messages',
      params: {
        'target_group': int.parse(groupId),
        'older_than': olderThan?.toUtc().toIso8601String(),
        'max_results': pageSize,
      },
    );
    final me = _me;
    final unknown = {
      for (final row in rows)
        if ((row as Map)['author_id'] case final String id when id != me && !_names.containsKey(id)) id,
    };
    if (unknown.isNotEmpty) await _loadNames(unknown);
    return [
      for (final row in rows.reversed)
        itemFrom((row as Map).cast<String, Object?>(), groupId: groupId, me: me, names: _names),
    ];
  }

  Future<void> _loadNames(Set<String> ids) async {
    final rows = await _client.rpc<List<dynamic>>('community_profiles', params: {'ids': ids.toList()});
    for (final row in rows) {
      final map = row as Map;
      _names[map['id'] as String] = (name: map['display_name'] as String, avatar: map['avatar'] as String);
    }
  }

  /// Un rând din `group_messages`.
  static ChatItem itemFrom(
    Map<String, Object?> row, {
    required String groupId,
    required String me,
    required Map<String, ({String name, String avatar})> names,
  }) {
    final authorId = row['author_id'] as String? ?? '';
    final mine = authorId.isNotEmpty && authorId == me;
    final author = CommunityMember(id: authorId, name: mine ? '' : names[authorId]?.name ?? '');
    final id = row['id']! as String;
    final sentAt = DateTime.parse(row['created_at']! as String).toLocal();
    final hidden = row['hidden'] == true;
    if (row['kind'] == 'workout') {
      return ActivityPost(
        id: id,
        groupId: groupId,
        author: author,
        sentAt: sentAt,
        mine: mine,
        hidden: hidden,
        workoutTitle: row['workout_title'] as String? ?? '',
        exerciseCount: (row['exercise_count'] as num?)?.toInt() ?? 0,
        newRecords: (row['new_records'] as num?)?.toInt() ?? 0,
        bravoCount: (row['bravo_count'] as num?)?.toInt() ?? 0,
        bravoByMe: row['bravo_by_me'] == true,
      );
    }
    return ChatMessage(
      id: id,
      groupId: groupId,
      author: author,
      sentAt: sentAt,
      mine: mine,
      hidden: hidden,
      text: row['body'] as String? ?? '',
    );
  }

  @override
  Future<ChatMessage> send(String groupId, String text) async {
    final normalized = ChatText.normalize(text);
    if (normalized == null) throw ArgumentError.value(text, 'text', 'mesajul e gol sau prea lung');
    final row = await _insert({'group_id': int.parse(groupId), 'kind': 'text', 'body': normalized});
    _refresh(groupId);
    return ChatMessage(
      id: row['id']! as String,
      groupId: groupId,
      author: const CommunityMember(id: '', name: ''),
      mine: true,
      hidden: row['hidden_at'] != null,
      sentAt: DateTime.parse(row['created_at']! as String).toLocal(),
      text: normalized,
    );
  }

  @override
  Future<ActivityPost> shareWorkout(
    String groupId, {
    required String title,
    required int exerciseCount,
    required int newRecords,
  }) async {
    final row = await _insert({
      'group_id': int.parse(groupId),
      'kind': 'workout',
      'workout_title': title,
      'exercise_count': exerciseCount,
      'new_records': newRecords,
    });
    _refresh(groupId);
    return ActivityPost(
      id: row['id']! as String,
      groupId: groupId,
      author: const CommunityMember(id: '', name: ''),
      mine: true,
      hidden: row['hidden_at'] != null,
      sentAt: DateTime.parse(row['created_at']! as String).toLocal(),
      workoutTitle: title,
      exerciseCount: exerciseCount,
      newRecords: newRecords,
    );
  }

  Future<Map<String, dynamic>> _insert(Map<String, Object?> values) async {
    try {
      return await _client.from('messages').insert(values).select('id, created_at, hidden_at').single();
    } on PostgrestException catch (e) {
      throw sendFailure(e);
    } on SocketException {
      throw const ChatSendException(ChatSendFailure.network);
    } on TimeoutException {
      throw const ChatSendException(ChatSendFailure.network);
    } on Exception {
      // De ex. ClientException din `http`, fără rețea.
      throw const ChatSendException(ChatSendFailure.network);
    }
  }

  /// Erorile din `private.check_new_message`, cu numele lor ca mesaj.
  static ChatSendException sendFailure(PostgrestException e) => switch (e.message) {
    'community_rate_limited' => ChatSendException(
      ChatSendFailure.rateLimited,
      DateTime.tryParse('${e.details}')?.toLocal(),
    ),
    'community_links_not_allowed' => const ChatSendException(ChatSendFailure.linksNotAllowed),
    'community_duplicate_message' => const ChatSendException(ChatSendFailure.duplicate),
    _ => const ChatSendException(ChatSendFailure.rejected),
  };

  @override
  Future<void> toggleBravo(String itemId) async {
    final removed = await _client
        .from('message_reactions')
        .delete()
        .eq('message_id', itemId)
        .eq('user_id', _me)
        .select();
    if (removed.isEmpty) await _client.from('message_reactions').insert({'message_id': itemId});
    _refresh();
  }

  /// Valorile `public.report_reason`.
  static String reasonWire(ReportReason reason) => switch (reason) {
    ReportReason.spam => 'spam',
    ReportReason.harassment => 'harassment',
    ReportReason.inappropriate => 'inappropriate',
    ReportReason.dangerousAdvice => 'dangerous_advice',
    ReportReason.other => 'other',
  };

  @override
  Future<void> report(String itemId, ReportReason reason) async {
    await _client.from('message_reports').insert({'message_id': itemId, 'reason': reasonWire(reason)});
    _refresh();
  }

  /// Erorile după care „Blochează” se face fără raportare.
  static bool blockFallsBack(PostgrestException e) =>
      e.code == 'P0002' || e.code == 'PGRST202' || e.message == 'message_author_deleted';

  @override
  Future<void> blockAuthor(String itemId, String memberId) async {
    try {
      await _client.rpc<void>('block_message_author', params: {'message_id': itemId});
    } on PostgrestException catch (e) {
      // Rămâne blocarea simplă dacă mesajul nu mai poate fi raportat (nu mai e vizibil, autorul și-a
      // șters contul) sau dacă serverul nu are încă funcția (migrarea din Etapa 6, `PGRST202`).
      if (!blockFallsBack(e)) rethrow;
      await block(memberId);
      return;
    }
    _refresh();
  }

  @override
  Future<void> block(String memberId) async {
    try {
      await _client.from('blocks').insert({'blocked_id': memberId});
    } on PostgrestException catch (e) {
      // Deja blocat (de ex. de pe alt telefon): nimic de făcut.
      if (e.code != '23505') rethrow;
    }
    _refresh();
  }

  @override
  Future<void> unblock(String memberId) async {
    await _client.from('blocks').delete().eq('blocked_id', memberId);
    _refresh();
  }

  @override
  Future<List<BlockedMember>?> blockedMembers() async {
    final rows = await _client.from('blocks').select('blocked_id').order('created_at');
    final ids = [for (final row in rows) row['blocked_id'] as String];
    final missing = {
      for (final id in ids)
        if (!_names.containsKey(id)) id,
    };
    if (missing.isNotEmpty) await _loadNames(missing);
    return [for (final id in ids) BlockedMember(id: id, name: _names[id]?.name ?? '')];
  }

  @override
  Stream<DateTime> latestFromOthers() => _latestFromOthers();
}

/// Punctul de pe tab e doar o noutate: o eroare de rețea nu oprește aplicația, iar la
/// reconectare se întreabă din nou serverul.
extension on SupabaseChatRepository {
  Stream<DateTime> _latestFromOthers() {
    late final StreamController<DateTime> controller;
    RealtimeChannel? channel;
    Future<void> latest() async {
      try {
        final rows = await _client
            .from('messages')
            .select('created_at')
            .neq('author_id', _me)
            .order('created_at', ascending: false)
            .limit(1);
        if (rows.isNotEmpty && !controller.isClosed) controller.add(DateTime.parse(rows.first['created_at'] as String));
      } on Object catch (error) {
        debugPrint('Forma: noutățile din Comunitate nu s-au putut afla ($error)');
      }
    }

    controller = StreamController<DateTime>(
      onListen: () {
        channel = _client
            .channel('forma-community-latest-${identityHashCode(controller)}')
            .onPostgresChanges(
              event: PostgresChangeEvent.insert,
              schema: 'public',
              table: 'messages',
              callback: (payload) {
                final record = payload.newRecord;
                final at = record['created_at'];
                if (record['author_id'] != _me && at is String && !controller.isClosed) {
                  controller.add(DateTime.parse(at));
                }
              },
            )
            .subscribe((status, _) {
              if (status == RealtimeSubscribeStatus.subscribed) unawaited(latest());
            });
      },
      onCancel: () async {
        final open = channel;
        if (open != null) await _client.removeChannel(open);
      },
    );
    return controller.stream;
  }
}

/// Un grup deschis: reîncărcarea lui și canalul Realtime.
class _GroupFeed {
  _GroupFeed(this.groupId, this._load, this._controller);

  final String groupId;
  final Future<List<ChatItem>> Function({DateTime? olderThan}) _load;
  final StreamController<List<ChatItem>> _controller;
  final ChatPages _pages = ChatPages(pageSize: SupabaseChatRepository.pageSize);
  RealtimeChannel? channel;
  Timer? _timer;
  bool _closed = false;
  Future<bool>? _loadingOlder;

  /// O pagină mai veche (una singură odată); `false` când nu mai sunt mesaje mai vechi.
  Future<bool> loadOlder() => _loadingOlder ??= _fetchOlder().whenComplete(() => _loadingOlder = null);

  Future<bool> _fetchOlder() async {
    final cursor = _pages.olderThan;
    if (!_pages.mayHaveOlder || cursor == null) return false;
    final page = await _load(olderThan: cursor);
    if (_closed) return false;
    _pages.addOlder(page);
    _controller.add(_pages.items);
    return _pages.mayHaveOlder;
  }

  void refreshSoon() {
    _timer?.cancel();
    _timer = Timer(SupabaseChatRepository.refreshDelay, () => unawaited(refresh()));
  }

  Future<void> refresh() async {
    try {
      final items = await _load();
      if (_closed) return;
      _pages.replaceNewest(items);
      _controller.add(_pages.items);
    } on Object catch (error, stack) {
      if (!_closed) _controller.addError(error, stack);
    }
  }

  void dispose() {
    _closed = true;
    _timer?.cancel();
  }
}
