import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Textele pentru magazine (`design/magazine/*.md`, Etapa 10F): fiecare câmp e un bloc `text` sub un
/// titlu care se termină cu „(max N)”. Testul verifică limitele magazinelor și cuvintele care ar suna
/// a promisiune medicală sau a „rezultate garantate”.
void main() {
  final field = RegExp(r'^### (.+?) \(max (\d+)\)\n(?:.*\n)*?```text\n([\s\S]*?)\n```', multiLine: true);

  /// Rădăcini interzise (fără diacritice sau cu, după caz), căutate fără să conteze literele mari.
  final banned = [
    RegExp(r'garant', caseSensitive: false),
    RegExp(r'vindec', caseSensitive: false),
    RegExp(r'terapi', caseSensitive: false),
    RegExp(r'diagnos', caseSensitive: false),
    RegExp(r'tratea', caseSensitive: false),
    RegExp(r'slăbe|slabe', caseSensitive: false),
    RegExp(r'\d+\s*kg\s+(în|in)\b', caseSensitive: false),
    RegExp(r'\bcure[sd]?\b', caseSensitive: false),
    RegExp(r'\bheal\b|\bhealing\b', caseSensitive: false),
    RegExp(r'\btreat(s|ment)?\b', caseSensitive: false),
    RegExp(r'therap', caseSensitive: false),
    RegExp(r'lose weight|weight loss|burn fat|fat burn', caseSensitive: false),
    RegExp(r'\bproven\b|\bclinically\b|\bdoctor[- ]approved\b', caseSensitive: false),
  ];

  /// Numele hotărâte de tine (25.12.2026), la fel în App Store și în Google Play.
  const names = {'ro': 'Forma: plan de antrenament', 'en': 'Forma: Workout Planner'};

  for (final language in ['ro', 'en']) {
    group('design/magazine/$language.md', () {
      final text = File('design/magazine/$language.md').readAsStringSync().replaceAll('\r\n', '\n');
      final fields = field.allMatches(text).toList();

      test('are toate câmpurile', () {
        expect(
          fields.length,
          8,
          reason:
              'nume, subtitlu, descriere scurtă, promoțional, cuvinte cheie, '
              'descriere lungă, ce e nou, note pentru reviewer',
        );
      });

      for (final match in fields) {
        final (title, max, value) = (match.group(1)!, int.parse(match.group(2)!), match.group(3)!);
        test('„$title” încape în $max caractere', () {
          final length = value.runes.length;
          expect(value.trim(), isNotEmpty);
          expect(length, lessThanOrEqualTo(max), reason: '$length caractere');
        });
      }

      test('numele e cel hotărât și încape în 30 de caractere', () {
        final name = fields.firstWhere((m) => m.group(1)!.startsWith(language == 'ro' ? 'Numele' : 'App name'));
        expect(name.group(3), names[language]);
        expect(names[language]!.runes.length, lessThanOrEqualTo(30));
        expect(name.group(2), '30');
      });

      test('cuvintele cheie nu repetă cuvintele din nume', () {
        final keywords = fields.firstWhere((m) => m.group(1)!.contains(language == 'ro' ? 'Cuvintele' : 'Keywords'));
        final nameWords = names[language]!.toLowerCase().split(RegExp(r'[^\p{L}]+', unicode: true)).toSet();
        final repeated = keywords.group(3)!.split(',').where((w) => nameWords.contains(w.toLowerCase()));
        expect(repeated, isEmpty);
      });

      test('cuvintele cheie: separate prin virgulă, fără spații și fără repetări', () {
        final keywords = fields.firstWhere((m) => m.group(1)!.contains(language == 'ro' ? 'Cuvintele' : 'Keywords'));
        final words = keywords.group(3)!.split(',');
        expect(words.every((w) => w.isNotEmpty && w.trim() == w), isTrue);
        expect(words.toSet().length, words.length);
      });

      test('fără promisiuni medicale sau rezultate garantate', () {
        for (final match in fields) {
          final value = match.group(3)!;
          for (final pattern in banned) {
            expect(pattern.hasMatch(value), isFalse, reason: '„${match.group(1)}” conține ${pattern.pattern}');
          }
        }
      });
    });
  }
}
