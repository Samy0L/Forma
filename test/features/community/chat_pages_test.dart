import 'package:flutter_test/flutter_test.dart';
import 'package:forma/features/community/domain/chat_pages.dart';
import 'package:forma/features/community/domain/community.dart';

ChatMessage _message(int minute) => ChatMessage(
  id: 'm$minute',
  groupId: 'g',
  author: const CommunityMember(id: 'a', name: 'Ana'),
  sentAt: DateTime(2026, 12, 24, 10, minute),
  text: 'Mesajul $minute',
);

List<ChatItem> _range(int from, int to) => [for (var m = from; m < to; m++) _message(m)];

void main() {
  test('pagina nouă, apoi paginile vechi la cerere, fără dubluri', () {
    final pages = ChatPages(pageSize: 3)..replaceNewest(_range(7, 10));
    expect(pages.items.map((i) => i.id), ['m7', 'm8', 'm9']);
    expect(pages.mayHaveOlder, isTrue);
    expect(pages.olderThan, DateTime(2026, 12, 24, 10, 7));

    pages.addOlder(_range(4, 7));
    expect(pages.items.map((i) => i.id), ['m4', 'm5', 'm6', 'm7', 'm8', 'm9']);
    expect(pages.olderThan, DateTime(2026, 12, 24, 10, 4));

    // Un mesaj nou: pagina nouă se mută; m7 iese din ea, dar rămâne încărcat o singură dată.
    pages.replaceNewest(_range(8, 11));
    expect(pages.items.map((i) => i.id), ['m4', 'm5', 'm6', 'm7', 'm8', 'm9', 'm10']);

    // O pagină incompletă: nu mai sunt mesaje mai vechi.
    pages.addOlder(_range(2, 4));
    expect(pages.mayHaveOlder, isFalse);
    expect(pages.items.first.id, 'm2');
  });

  test('un grup cu mai puține mesaje decât o pagină n-are mesaje mai vechi', () {
    final pages = ChatPages(pageSize: 100)..replaceNewest(_range(0, 5));
    expect(pages.mayHaveOlder, isFalse);
    expect(ChatPages(pageSize: 100).olderThan, isNull);
  });

  test('un mesaj ascuns între timp apare în forma din pagina nouă', () {
    final pages = ChatPages(pageSize: 2)
      ..replaceNewest(_range(1, 3))
      ..addOlder(_range(0, 2));
    final hidden = ChatMessage(
      id: 'm1',
      groupId: 'g',
      author: const CommunityMember(id: 'a', name: 'Ana'),
      sentAt: DateTime(2026, 12, 24, 10, 1),
      text: 'Mesajul 1',
      hidden: true,
    );
    pages.replaceNewest([hidden, _message(2)]);
    expect(pages.items.map((i) => i.id), ['m0', 'm1', 'm2']);
    expect((pages.items[1] as ChatMessage).hidden, isTrue);
  });
}
