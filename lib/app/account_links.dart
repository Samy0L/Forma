import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/account/data/account_repository.dart';
import 'router.dart';

/// Linkurile din emailurile contului, după ce supabase_flutter le-a preluat: resetarea parolei
/// duce la „Parolă nouă”, un link expirat sau deja folosit la Autentificare (cu explicație).
/// Confirmarea contului nu are nevoie de nimic aici: ConfirmaEmail urmărește contul.
final accountLinkNavigationProvider = Provider<void>((ref) {
  final repository = ref.watch(accountRepositoryProvider);
  if (repository == null) return;
  final subscription = repository.links.listen((event) {
    final router = ref.read(routerProvider);
    switch (event) {
      case AccountLinkEvent.passwordRecovery:
        router.go(AppRoutes.accountNewPassword);
      case AccountLinkEvent.linkFailed:
        router.go(AppRoutes.accountSignInLinkExpired);
    }
  });
  ref.onDispose(subscription.cancel);
});
