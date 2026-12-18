import '../../../core/storage/json_document_store.dart';
import '../../../core/storage/json_read.dart';
import '../domain/session_key.dart';
import '../domain/split_planner.dart';

/// [SessionKey] ↔ JSON (`{"kind": "fullBody", "variant": "b"}`; fără `variant` dacă nu are).
abstract final class SessionKeyCodec {
  static JsonMap encode(SessionKey key) => {
    'kind': key.kind.name,
    if (key.variant != null) 'variant': key.variant!.name,
  };

  static SessionKey decode(JsonMap json) => SessionKey(
    json.enumValue('kind', SessionKind.values),
    json.enumOrNull('variant', SessionVariant.values),
  );
}
