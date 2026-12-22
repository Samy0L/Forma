import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/account_repository.dart';
import '../domain/account_models.dart';
import '../domain/account_rules.dart';

/// Conturile există doar cu server (fără el, ecranele de cont nu apar).
final accountsAvailableProvider = Provider<bool>((ref) => ref.watch(accountRepositoryProvider) != null);

/// Contul de pe acest telefon (`null`: fără cont sau fără server).
final accountUserProvider = StreamProvider<AccountUser?>((ref) async* {
  final repository = ref.watch(accountRepositoryProvider);
  if (repository == null) {
    yield null;
    return;
  }
  yield repository.current;
  yield* repository.changes;
});

/// Versiunile în vigoare ale documentelor (Termeni, Politică, acorduri).
final legalDocumentsProvider = FutureProvider.autoDispose<List<LegalDocument>>((ref) async {
  final repository = ref.watch(accountRepositoryProvider);
  if (repository == null) return const [];
  return repository.currentDocuments();
});

/// Formularul din ContNou, păstrat până la „Acordurile tale”; ConfirmaEmail îi arată emailul.
class SignUpDraftController extends Notifier<SignUpDraft> {
  @override
  SignUpDraft build() => SignUpDraft.empty;

  void update(SignUpDraft draft) => state = draft;

  /// După crearea contului: parola nu mai stă în memorie.
  void forgetPassword() => state = state.withoutPassword();

  void clear() => state = SignUpDraft.empty;
}

final signUpDraftProvider = NotifierProvider<SignUpDraftController, SignUpDraft>(SignUpDraftController.new);
