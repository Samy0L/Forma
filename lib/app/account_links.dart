import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/account/data/account_repository.dart';
import '../features/account/presentation/pending_confirmation.dart';
import 'router.dart';

/// Linkurile din emailurile contului, după ce supabase_flutter le-a preluat: resetarea parolei
/// duce la „Parolă nouă”, un link expirat sau deja folosit la Autentificare (cu explicație). Cât
/// un cont creat aici așteaptă confirmarea, linkul eșuat e cel de confirmare: ConfirmaEmail explică
/// și oferă „Retrimite emailul” (sau, după 8 zile, „Creează contul din nou”). Confirmarea reușită
/// nu are nevoie de nimic aici: ConfirmaEmail urmărește contul.
final accountLinkNavigationProvider = Provider<void>((ref) {
  final repository = ref.watch(accountRepositoryProvider);
  if (repository == null) return;
  final subscription = repository.links.listen((event) {
    final router = ref.read(routerProvider);
    switch (event) {
      case AccountLinkEvent.passwordRecovery:
        router.go(AppRoutes.accountNewPassword);
      case AccountLinkEvent.linkFailed:
        router.go(
          ref.read(awaitingConfirmationProvider)
              ? AppRoutes.accountConfirmLinkExpired
              : AppRoutes.accountSignInLinkExpired,
        );
    }
  });
  ref.onDispose(subscription.cancel);
});
