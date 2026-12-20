import 'dart:async';

import '../domain/community.dart';
import 'community_test_data.dart';

/// Chatul grupurilor. Raportările și blocările se aplică imediat pe telefon (vezi
/// `ChatFilter`); aici doar se transmit, pentru moderarea de pe server (Etapa 5).
abstract interface class ChatRepository {
  /// Mesajele grupului, de la cel mai vechi; un nou eveniment la fiecare schimbare.
  Stream<List<ChatItem>> watch(String groupId);

  /// [text] trebuie să treacă de `ChatText.normalize`, altfel [ArgumentError].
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

  Future<void> block(String memberId);

  Future<void> unblock(String memberId);
}

/// Chatul în memorie, pornit cu datele de test. Nimeni nu răspunde și nimeni nu citește
/// mesajele noi (rămân fără „Văzut”).
class InMemoryChatRepository implements ChatRepository {
  InMemoryChatRepository({DateTime Function()? now}) : _now = now ?? DateTime.now;

  final DateTime Function() _now;
  final Map<String, List<ChatItem>> _groups = {};
  final StreamController<String> _changes = StreamController<String>.broadcast(sync: true);
  int _next = 0;

  /// Ce s-ar trimite la moderare.
  final List<({String itemId, ReportReason reason})> reports = [];
  final Set<String> blocked = {};

  List<ChatItem> _items(String groupId) => _groups.putIfAbsent(groupId, () => CommunityTestData.seed(groupId, _now()));

  @override
  Stream<List<ChatItem>> watch(String groupId) {
    late final StreamController<List<ChatItem>> controller;
    StreamSubscription<String>? subscription;
    controller = StreamController<List<ChatItem>>(
      onListen: () {
        controller.add(List.unmodifiable(_items(groupId)));
        subscription = _changes.stream
            .where((changed) => changed == groupId)
            .listen((_) => controller.add(List.unmodifiable(_items(groupId))));
      },
      onCancel: () => subscription?.cancel(),
    );
    return controller.stream;
  }

  void _add(ChatItem item) {
    _items(item.groupId).add(item);
    _changes.add(item.groupId);
  }

  String _id(String groupId) => '$groupId-me-${_next++}';

  @override
  Future<ChatMessage> send(String groupId, String text) async {
    final normalized = ChatText.normalize(text);
    if (normalized == null) throw ArgumentError.value(text, 'text', 'mesajul e gol sau prea lung');
    final message = ChatMessage(
      id: _id(groupId),
      groupId: groupId,
      author: CommunityTestData.me,
      mine: true,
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
  Future<void> block(String memberId) async => blocked.add(memberId);

  @override
  Future<void> unblock(String memberId) async => blocked.remove(memberId);
}
