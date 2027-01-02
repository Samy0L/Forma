import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/json_document_store.dart';
import '../domain/nutrition_journal.dart';
import '../domain/nutrition_settings.dart';
import 'nutrition_codecs.dart';

/// Datele de nutriție de pe telefon: datele și scopul, apoi jurnalul.
abstract interface class NutritionRepository {
  /// `null` dacă nutriția n-a fost pornită niciodată (sau documentul era stricat).
  Future<NutritionSettings?> loadSettings();
  Future<void> saveSettings(NutritionSettings settings);

  Future<NutritionJournal?> loadJournal();
  Future<void> saveJournal(NutritionJournal journal);

  Future<void> clear();
}

/// Doar în memorie, cât rulează aplicația (teste).
class InMemoryNutritionRepository implements NutritionRepository {
  InMemoryNutritionRepository({this.settings, this.journal});

  NutritionSettings? settings;
  NutritionJournal? journal;

  @override
  Future<NutritionSettings?> loadSettings() async => settings;

  @override
  Future<void> saveSettings(NutritionSettings settings) async => this.settings = settings;

  @override
  Future<NutritionJournal?> loadJournal() async => journal;

  @override
  Future<void> saveJournal(NutritionJournal journal) async => this.journal = journal;

  @override
  Future<void> clear() async {
    settings = null;
    journal = null;
  }
}

/// În `nutrition.json` și `nutrition_journal.json`, în folderul aplicației.
class JsonNutritionRepository implements NutritionRepository {
  JsonNutritionRepository({required this.settingsStore, required this.journalStore});

  final JsonDocumentStore settingsStore;
  final JsonDocumentStore journalStore;

  @override
  Future<NutritionSettings?> loadSettings() => settingsStore.read(NutritionSettingsCodec.decode);

  @override
  Future<void> saveSettings(NutritionSettings settings) => settingsStore.write(NutritionSettingsCodec.encode(settings));

  @override
  Future<NutritionJournal?> loadJournal() => journalStore.read(NutritionJournalCodec.decode);

  @override
  Future<void> saveJournal(NutritionJournal journal) => journalStore.write(NutritionJournalCodec.encode(journal));

  @override
  Future<void> clear() async {
    await settingsStore.delete();
    await journalStore.delete();
  }
}

final nutritionRepositoryProvider = Provider<NutritionRepository>((ref) => InMemoryNutritionRepository());
