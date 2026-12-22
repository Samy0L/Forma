import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:forma/core/backend/backend_config.dart';

/// O cheie veche Supabase (JWT) cu [role]; semnătura nu contează pe telefon.
String legacyKey(String role) {
  String part(Map<String, Object> json) => base64Url.encode(utf8.encode(jsonEncode(json))).replaceAll('=', '');
  return '${part({'alg': 'HS256', 'typ': 'JWT'})}.${part({'iss': 'supabase', 'ref': 'abc', 'role': role})}.c2lnbmF0dXJl';
}

void main() {
  const url = 'https://abcdefgh.supabase.co';
  const publishable = 'sb_publishable_AbC123';

  BackendSetup parse(String url, String key, {bool allowLocal = false}) =>
      BackendSetup.parse(url: url, key: key, allowLocal: allowLocal);

  BackendProblem? problemOf(BackendSetup setup) => setup is BackendRejected ? setup.problem : null;

  test('fără configurare, aplicația merge doar pe telefon', () {
    expect(parse('', ''), isA<BackendOff>());
    expect(parse('  ', '\n'), isA<BackendOff>());
  });

  test('o build fără --dart-define-from-file nu are server', () {
    expect(BackendSetup.fromEnvironment(allowLocal: true), isA<BackendOff>());
  });

  test('URL-ul și cheia publishable sunt acceptate și curățate', () {
    final setup = parse(' $url/ ', ' $publishable ');
    expect(setup, isA<BackendReady>());
    setup as BackendReady;
    expect(setup.url.toString(), url);
    expect(setup.publishableKey, publishable);
    expect(setup.isLocal, isFalse);
  });

  test('cheia veche anon e acceptată', () {
    expect(parse(url, legacyKey('anon')), isA<BackendReady>());
  });

  test('cheile secrete sunt refuzate, oricare ar fi formatul', () {
    expect(problemOf(parse(url, 'sb_secret_AbC123')), BackendProblem.secretKey);
    expect(problemOf(parse(url, legacyKey('service_role'))), BackendProblem.secretKey);
  });

  test('o cheie necunoscută e refuzată', () {
    expect(problemOf(parse(url, 'parola-mea')), BackendProblem.unknownKey);
    expect(problemOf(parse(url, legacyKey('authenticated'))), BackendProblem.unknownKey);
    expect(problemOf(parse(url, 'a.!!!.c')), BackendProblem.unknownKey);
  });

  test('doar URL-ul sau doar cheia e o configurare incompletă', () {
    expect(problemOf(parse(url, '')), BackendProblem.incomplete);
    expect(problemOf(parse('', publishable)), BackendProblem.incomplete);
  });

  test('URL-ul trebuie să fie doar adresa serverului', () {
    for (final bad in [
      'abcdefgh.supabase.co',
      'https://abcdefgh.supabase.co/rest/v1',
      'https://abcdefgh.supabase.co?x=1',
      'https://user:pass@abcdefgh.supabase.co',
      'ftp://abcdefgh.supabase.co',
      'https://',
    ]) {
      expect(problemOf(parse(bad, publishable)), BackendProblem.invalidUrl, reason: bad);
    }
  });

  test('http e acceptat doar pentru serverul local și doar în debug', () {
    for (final local in [
      'http://127.0.0.1:54321',
      'http://localhost:54321',
      'http://10.0.2.2:54321',
      'http://192.168.1.20:54321',
      'http://172.20.0.5:54321',
    ]) {
      final setup = parse(local, publishable, allowLocal: true);
      expect(setup, isA<BackendReady>(), reason: local);
      expect((setup as BackendReady).isLocal, isTrue);
      expect(problemOf(parse(local, publishable)), BackendProblem.insecureUrl, reason: '$local în release');
    }
    expect(problemOf(parse('http://abcdefgh.supabase.co', publishable, allowLocal: true)), BackendProblem.insecureUrl);
    expect(problemOf(parse('http://172.32.0.1', publishable, allowLocal: true)), BackendProblem.insecureUrl);
    expect(problemOf(parse('http://8.8.8.8', publishable, allowLocal: true)), BackendProblem.insecureUrl);
  });

  test('portul rămâne în URL', () {
    final setup = parse('http://127.0.0.1:54321', publishable, allowLocal: true) as BackendReady;
    expect(setup.url.toString(), 'http://127.0.0.1:54321');
  });
}
