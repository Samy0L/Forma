import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/core/backend/backend.dart';
import 'package:forma/core/backend/secure_session_storage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('fără server, clientul e null', () async {
    expect(await Backend.start(const BackendOff()), isEmpty);
    final container = ProviderContainer();
    addTearDown(container.dispose);
    expect(container.read(supabaseClientProvider), isNull);
  });

  test('o configurare greșită oprește pornirea în debug', () async {
    expect(
      () => Backend.start(const BackendRejected(BackendProblem.secretKey)),
      throwsA(isA<StateError>().having((e) => e.message, 'message', contains('secretKey'))),
    );
  });

  test('cu o configurare validă, clientul pornește fără rețea și fără sesiune salvată', () async {
    final secrets = InMemorySecretStore();
    final overrides = await Backend.start(
      BackendReady(url: Uri.parse('http://127.0.0.1:54321'), publishableKey: 'sb_publishable_test', isLocal: true),
      secrets: secrets,
    );
    final container = ProviderContainer(overrides: overrides);
    addTearDown(container.dispose);
    final client = container.read(supabaseClientProvider);
    expect(client, isNotNull);
    expect(client!.auth.currentSession, isNull);
    expect(client.rest.url, 'http://127.0.0.1:54321/rest/v1');
    expect(secrets.values, isEmpty);
  });
}
