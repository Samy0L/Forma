import '../../../core/storage/json_document_store.dart';
import '../domain/community_settings.dart';
import 'community_settings_codec.dart';

/// Setările Comunității de pe telefon.
abstract interface class CommunitySettingsRepository {
  /// `null` dacă nu există (sau documentul era stricat).
  Future<CommunitySettings?> load();
  Future<void> save(CommunitySettings settings);
}

/// Doar în memorie, cât rulează aplicația (teste).
class InMemoryCommunitySettingsRepository implements CommunitySettingsRepository {
  InMemoryCommunitySettingsRepository([this._settings]);

  CommunitySettings? _settings;

  @override
  Future<CommunitySettings?> load() async => _settings;

  @override
  Future<void> save(CommunitySettings settings) async => _settings = settings;
}

/// În `community.json`, în folderul aplicației.
class JsonCommunitySettingsRepository implements CommunitySettingsRepository {
  JsonCommunitySettingsRepository(this.store);

  final JsonDocumentStore store;

  @override
  Future<CommunitySettings?> load() => store.read(CommunitySettingsCodec.decode);

  @override
  Future<void> save(CommunitySettings settings) => store.write(CommunitySettingsCodec.encode(settings));
}
