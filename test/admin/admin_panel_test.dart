import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/admin/data/admin_auth.dart';
import 'package:forma/admin/domain/admin_models.dart';
import 'package:forma/admin/domain/qr_matrix.dart';
import 'package:forma/admin/presentation/admin_qr_code.dart';

import '../support/app_harness.dart';
import 'admin_test_support.dart';

/// Panoul de administrare (Etapa 5, pasul 13): intrarea cu TOTP obligatoriu, cererile și raportările.
void main() {
  setUpAll(loadAppFonts);

  Finder fields() => find.byType(EditableText);

  Future<void> enterPassword(WidgetTester tester, String password) async {
    await tester.enterText(fields().at(0), 'sami@forma.test');
    await tester.enterText(fields().at(1), password);
    await tester.tap(find.text('Intră'));
    await tester.pumpAndSettle();
  }

  group('intrarea', () {
    testWidgets('parola greșită: mesajul, fără nimic din panou', (tester) async {
      await pumpAdmin(tester, auth: InMemoryAdminAuth(hasFactor: true), repository: designAdminData());
      expect(find.text('INTRĂ ÎN PANOU'), findsOneWidget);
      await tester.tap(find.text('Intră'));
      await tester.pumpAndSettle();
      expect(find.text('Scrie emailul și parola.'), findsOneWidget);
      await enterPassword(tester, 'gresita');
      expect(find.text('Emailul sau parola nu sunt corecte.'), findsOneWidget);
      expect(find.text('Florești'), findsNothing);
    });

    testWidgets('fără factor TOTP: cheia, apoi primul cod; fără cod corect panoul nu arată nimic', (tester) async {
      final auth = InMemoryAdminAuth();
      await pumpAdmin(tester, auth: auth, repository: designAdminData());
      await enterPassword(tester, 'parola-buna');
      expect(find.text('AUTENTIFICAREA ÎN DOI PAȘI'), findsOneWidget);
      expect(find.text('JBSW Y3DP EHPK 3PXP'), findsOneWidget);
      expect(find.bySemanticsLabel('Cod QR cu cheia, pentru aplicația de autentificare'), findsOneWidget);
      final qr = tester.widget<AdminQrCode>(find.byType(AdminQrCode));
      final expected = QrMatrix.encode(InMemoryAdminAuth.enrollUri);
      expect(qr.matrix.size, expected.size);
      for (var r = 0; r < expected.size; r++) {
        for (var c = 0; c < expected.size; c++) {
          expect(qr.matrix.isDark(r, c), expected.isDark(r, c), reason: 'codul QR e al linkului otpauth://');
        }
      }
      expect(auth.enrollments, 1);
      expect(find.text('Florești'), findsNothing);

      await tester.enterText(fields(), '12345');
      await tester.tap(find.text('Confirmă'));
      await tester.pumpAndSettle();
      expect(find.text('Codul are 6 cifre.'), findsOneWidget);
      await tester.enterText(fields(), '000000');
      await tester.tap(find.text('Confirmă'));
      await tester.pumpAndSettle();
      expect(find.text('Codul nu e corect sau a expirat. Scrie codul nou din aplicație.'), findsOneWidget);
      expect(find.text('Florești'), findsNothing);

      await tester.enterText(fields(), '123456');
      await tester.tap(find.text('Confirmă'));
      await tester.pumpAndSettle();
      expect(find.text('Sami P. · Admin'), findsOneWidget);
      expect(find.text('2FA ACTIV'), findsOneWidget);
      expect(find.text('Florești'), findsOneWidget);
    });

    testWidgets('cu factor TOTP: doar codul', (tester) async {
      final auth = InMemoryAdminAuth(hasFactor: true);
      await pumpAdmin(tester, auth: auth, repository: designAdminData());
      await enterPassword(tester, 'parola-buna');
      expect(find.text('CODUL DE VERIFICARE'), findsOneWidget);
      expect(auth.enrollments, 0);
      await tester.enterText(fields(), '123456');
      await tester.tap(find.text('Confirmă'));
      await tester.pumpAndSettle();
      expect(find.text('CERERI DE GRUPURI'), findsOneWidget);
    });

    testWidgets('un cont fără rolul de admin: „Contul nu are acces”, fără cod și fără secțiuni', (tester) async {
      final auth = InMemoryAdminAuth();
      final repository = designAdminData()..isAdmin = false;
      await pumpAdmin(tester, auth: auth, repository: repository);
      await enterPassword(tester, 'parola-buna');
      expect(find.text('CONTUL NU ARE ACCES'), findsOneWidget);
      expect(auth.enrollments, 0, reason: 'nu i se cere TOTP');
      expect(find.text('Cereri de grupuri'), findsNothing);
      await tester.tap(find.text('Ieși'));
      await tester.pumpAndSettle();
      expect(find.text('INTRĂ ÎN PANOU'), findsOneWidget);
      expect(auth.signedIn, isFalse);
    });

    testWidgets('sesiunea expirată sau „Ieși”: înapoi la intrare', (tester) async {
      final auth = InMemoryAdminAuth(hasFactor: true);
      await pumpAdmin(tester, auth: auth, repository: designAdminData());
      await signInAdmin(tester);
      auth.expire();
      await tester.pumpAndSettle();
      expect(find.text('INTRĂ ÎN PANOU'), findsOneWidget);

      await signInAdmin(tester);
      await tester.tap(find.text('Ieși'));
      await tester.pumpAndSettle();
      expect(find.text('INTRĂ ÎN PANOU'), findsOneWidget);
    });

    testWidgets('fără internet la intrare: mesajul, panoul rămâne închis', (tester) async {
      final auth = InMemoryAdminAuth(hasFactor: true)..failNext = AdminAuthFailure.network;
      await pumpAdmin(tester, auth: auth, repository: designAdminData());
      await enterPassword(tester, 'parola-buna');
      expect(find.text('Serverul nu răspunde. Verifică internetul și încearcă din nou.'), findsOneWidget);
    });
  });

  group('cererile de grupuri', () {
    testWidgets('tabelul din design, cu cifrele și raportările recente', (tester) async {
      await pumpAdmin(tester, auth: InMemoryAdminAuth(hasFactor: true), repository: designAdminData());
      await signInAdmin(tester);
      for (final text in [
        'CERERI DE GRUPURI',
        'aprobate în decembrie',
        'Florești',
        'Sectorul 6',
        'Bragadiru',
        'cont din dec. 2026',
        '18 dec. 2026',
        'RAPORTĂRI RECENTE',
        '„Vând suplimente ieftine, scrie-mi în privat…”',
        'Radu V. · azi, 09:14',
        'Cosmin L. · ieri, 21:40',
        'Cluj-Napoca · General',
        'ASCUNS AUTOMAT',
        'ÎN VERIFICARE',
      ]) {
        expect(find.text(text), findsWidgets, reason: text);
      }
      expect(find.text('DA'), findsNWidgets(2));
      expect(find.text('NU'), findsOneWidget);
      // Cifrele din meniu.
      expect(find.bySemanticsLabel('Cereri de grupuri, 3'), findsOneWidget);
      expect(find.bySemanticsLabel('Raportări, 3'), findsOneWidget);
    });

    testWidgets('„Aprobă” scoate cererea; „Respinge…” cere motivul', (tester) async {
      final repository = designAdminData();
      await pumpAdmin(tester, auth: InMemoryAdminAuth(hasFactor: true), repository: repository);
      await signInAdmin(tester);

      await tapAdmin(tester, find.bySemanticsLabel('Aprobă: Florești'));
      expect(repository.calls, ['approve:1']);
      expect(find.text('Florești'), findsNothing);
      expect(find.bySemanticsLabel('Cereri de grupuri, 2'), findsOneWidget);

      await tapAdmin(tester, find.bySemanticsLabel('Respinge: Bragadiru'));
      expect(find.text('RESPINGE CEREREA PENTRU BRAGADIRU'), findsOneWidget);
      await tester.tap(find.text('Respinge').last);
      await tester.pumpAndSettle();
      expect(find.text('Scrie motivul.'), findsOneWidget);
      await tester.enterText(find.byType(EditableText).last, 'Bragadiru are deja grupul din Ilfov.');
      await tester.tap(find.text('Respinge').last);
      await tester.pumpAndSettle();
      expect(repository.calls.last, 'reject:3:Bragadiru are deja grupul din Ilfov.');
      expect(find.text('Bragadiru'), findsNothing);
    });

    testWidgets('o cerere deja decisă de alt admin: mesajul și lista nouă', (tester) async {
      final repository = designAdminData();
      await pumpAdmin(tester, auth: InMemoryAdminAuth(hasFactor: true), repository: repository);
      await signInAdmin(tester);
      repository.failNext = const AdminException(AdminFailure.stale);
      await tapAdmin(tester, find.bySemanticsLabel('Aprobă: Florești'));
      expect(find.textContaining('Între timp s-a schimbat ceva'), findsOneWidget);
    });

    testWidgets('rolul luat între timp: panoul se închide', (tester) async {
      final repository = designAdminData();
      await pumpAdmin(tester, auth: InMemoryAdminAuth(hasFactor: true), repository: repository);
      await signInAdmin(tester);
      repository
        ..isAdmin = false
        ..failNext = const AdminException(AdminFailure.notAdmin);
      await tapAdmin(tester, find.bySemanticsLabel('Aprobă: Florești'));
      expect(find.text('CONTUL NU ARE ACCES'), findsOneWidget);
    });
  });

  group('raportările', () {
    testWidgets('ascunde, restabilește, respinge raportul', (tester) async {
      final repository = designAdminData();
      await pumpAdmin(tester, auth: InMemoryAdminAuth(hasFactor: true), repository: repository);
      await signInAdmin(tester);
      await tapAdmin(tester, find.bySemanticsLabel('Raportări, 3'));
      expect(find.text('De verificat'), findsOneWidget);
      expect(find.text('Hărțuire sau insulte, autor blocat'), findsOneWidget, reason: 'raportat și prin „Blochează”');
      expect(find.text('Spam sau reclamă'), findsOneWidget);

      await tapAdmin(tester, find.bySemanticsLabel('Ascunde: „Comentariu jignitor la adresa unui membru”'));
      await tapAdmin(tester, find.bySemanticsLabel('Restabilește: „Vând suplimente ieftine, scrie-mi în privat…”'));
      await tapAdmin(tester, find.bySemanticsLabel('Respinge raportul: „Link către un site necunoscut”'));
      expect(repository.calls, ['hide:m2', 'restore:m1', 'restore:m3']);
      expect(find.text('Nicio raportare.'), findsOneWidget);

      await tester.tap(find.text('Ascunse de moderare'));
      await tester.pumpAndSettle();
      expect(find.text('„Comentariu jignitor la adresa unui membru”'), findsOneWidget);
      expect(find.text('ASCUNS'), findsOneWidget);
    });

    testWidgets('„Suspendă autorul…”: durata și motivul obligatoriu', (tester) async {
      final repository = designAdminData();
      await pumpAdmin(tester, auth: InMemoryAdminAuth(hasFactor: true), repository: repository);
      await signInAdmin(tester);
      await tapAdmin(tester, find.bySemanticsLabel('Suspendă autorul…: Radu V.'));
      expect(find.text('SUSPENDĂ PE RADU V.'), findsOneWidget);
      await tester.tap(find.text('Suspendă'));
      await tester.pumpAndSettle();
      expect(find.text('Scrie motivul.'), findsOneWidget);

      await tester.tap(find.text('Definitivă'));
      await tester.enterText(find.byType(EditableText).last, 'Spam repetat');
      await tester.tap(find.text('Suspendă'));
      await tester.pumpAndSettle();
      expect(repository.calls, ['suspend:u-radu:Spam repetat:null']);
      expect(find.text('SUSPENDĂ PE RADU V.'), findsNothing);
      expect(repository.users.first.suspended, isTrue);
    });

    testWidgets('suspendarea pe 7 zile pornește de la ora de acum', (tester) async {
      final repository = designAdminData();
      await pumpAdmin(tester, auth: InMemoryAdminAuth(hasFactor: true), repository: repository);
      await signInAdmin(tester);
      await tapAdmin(tester, find.bySemanticsLabel('Suspendă autorul…: Cosmin L.'));
      await tester.enterText(find.byType(EditableText).last, 'Insulte');
      await tester.tap(find.text('Suspendă'));
      await tester.pumpAndSettle();
      expect(repository.calls, [
        'suspend:u-cosmin:Insulte:${designNow.add(const Duration(days: 7)).toIso8601String()}',
      ]);
    });
  });

  group('așezarea', () {
    for (final (name, size, textScale) in [
      ('1440 × 1000', adminScreen, 1.0),
      ('1024 × 768 · text 1,3×', const Size(1024, 768), 1.3),
      ('390 × 844', adminNarrow, 1.0),
    ]) {
      testWidgets('intrarea și cererile încap · $name', (tester) async {
        await pumpAdmin(
          tester,
          auth: InMemoryAdminAuth(hasFactor: true),
          repository: designAdminData(),
          size: size,
          textScale: textScale,
        );
        expect(tester.takeException(), isNull);
        await signInAdmin(tester);
        expect(tester.takeException(), isNull);
        await tapAdmin(tester, find.bySemanticsLabel('Suspendă autorul…: Radu V.'));
        expect(tester.takeException(), isNull);
      });
    }
  });
}
