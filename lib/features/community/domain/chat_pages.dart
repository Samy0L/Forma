import 'community.dart';

/// Mesajele unui grup încărcate pe pagini: cea mai nouă pagină se reîncarcă de pe server la fiecare
/// schimbare (ca regulile serverului să rămână ale lui), iar paginile mai vechi se adaugă la cerere,
/// când utilizatorul ajunge sus în chat.
class ChatPages {
  ChatPages({required this.pageSize});

  /// Câte mesaje are o pagină (ca `max_results` din `group_messages`).
  final int pageSize;

  List<ChatItem> _newest = const [];
  List<ChatItem> _older = const [];
  bool _noMoreOlder = false;

  /// Toate mesajele încărcate, de la cel mai vechi. Un mesaj aflat și în pagina nouă și într-una
  /// veche apare o singură dată, în forma din pagina nouă.
  List<ChatItem> get items {
    final newestIds = {for (final item in _newest) item.id};
    return List.unmodifiable([
      for (final item in _older)
        if (!newestIds.contains(item.id)) item,
      ..._newest,
    ]);
  }

  /// Pot exista mesaje mai vechi decât cele încărcate.
  bool get mayHaveOlder => !_noMoreOlder && items.length >= pageSize;

  /// Pagina cea mai nouă, de la cel mai vechi mesaj din ea. O pagină incompletă înseamnă că nu
  /// există mesaje mai vechi.
  void replaceNewest(List<ChatItem> page) {
    // Mesajele care au ieșit din pagina nouă doar pentru că au venit altele mai noi rămân încărcate.
    // Cele care lipsesc din mijlocul paginii au fost scoase de server (șterse, blocate): pleacă.
    if (page.isNotEmpty) {
      final ids = {for (final item in page) item.id};
      final first = page.first.sentAt;
      final slid = [
        for (final item in _newest)
          if (!ids.contains(item.id) && item.sentAt.isBefore(first)) item,
      ];
      if (slid.isNotEmpty) _older = List.unmodifiable([..._older, ...slid]);
    }
    _newest = List.unmodifiable(page);
    if (_older.isEmpty && page.length < pageSize) _noMoreOlder = true;
  }

  /// Ora de dinaintea căreia se cere pagina următoare (`older_than`); `null` dacă nu e nimic încărcat.
  DateTime? get olderThan {
    final all = items;
    return all.isEmpty ? null : all.first.sentAt;
  }

  /// O pagină mai veche, de la cel mai vechi mesaj din ea.
  void addOlder(List<ChatItem> page) {
    _older = List.unmodifiable([...page, ..._older]);
    if (page.length < pageSize) _noMoreOlder = true;
  }
}
