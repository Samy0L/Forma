import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/admin/data/admin_auth.dart';
import 'package:forma/admin/domain/admin_models.dart';
import 'package:forma/admin/presentation/admin_widgets.dart';
import 'package:forma/admin/presentation/sections/audit_section.dart';

import '../support/app_harness.dart';
import 'admin_test_support.dart';

/// Secțiunile panoului (Etapa 5, pasul 13D): utilizatori și suspendări, anunțuri, moderatori locali,
/// jurnalul și versiunea minimă.
void main() {
  setUpAll(loadAppFonts);

  Future<void> openSection(WidgetTester tester, String label) async {
    await tester.tap(find.text(label).first);
    await tester.pumpAndSettle();
  }

  Future<void> searchFromHeader(WidgetTester tester, String query) async {
    await tester.enterText(find.byType(EditableText).first, query);
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
  }

  Finder dialogField([int index = 0]) =>
      find.descendant(of: find.byType(AdminDialog), matching: find.byType(EditableText)).at(index);

  group('utilizatori și suspendări', () {
    testWidgets('căutarea din bara de sus: starea, vârsta, fără „Suspendă” pentru admini', (tester) async {
      await pumpAdmin(tester, auth: InMemoryAdminAuth(hasFactor: true), repository: designAdminData());
      await signInAdmin(tester);
      await searchFromHeader(tester, 'R');
      expect(find.text('UTILIZATORI ȘI SUSPENDĂRI'), findsOneWidget);
      expect(find.text('Scrie un prenume sau un email și apasă „Caută”.'), findsOneWidget);

      await searchFromHeader(tester, 'Ra');
      expect(find.text('Radu V.'), findsOneWidget);
      expect(find.text('Cluj-Napoca, Cluj'), findsOneWidget);
      expect(find.text('18+'), findsOneWidget);
      expect(find.text('ACTIV'), findsOneWidget);

      await tester.enterText(find.byType(EditableText).at(1), 'I');
      await tester.tap(find.text('Caută'));
      await tester.pumpAndSettle();
      expect(find.text('Scrie cel puțin 2 litere.'), findsOneWidget);

      await tester.enterText(find.byType(EditableText).at(1), 'Io');
      await tester.tap(find.text('Caută'));
      await tester.pumpAndSettle();
      expect(find.text('MODERATOR LOCAL'), findsOneWidget);
      expect(find.text('moderator în Sectorul 6'), findsOneWidget);

      await tester.enterText(find.byType(EditableText).at(1), 'Sa');
      await tester.tap(find.text('Caută'));
      await tester.pumpAndSettle();
      expect(find.text('ADMIN'), findsOneWidget);
      expect(find.bySemanticsLabel('Suspendă: Sami P.'), findsNothing);
      expect(find.bySemanticsLabel('Istoric: Sami P.'), findsOneWidget);
    });

    testWidgets('suspendă, ridică suspendarea cu motiv, istoricul', (tester) async {
      final repository = designAdminData();
      await pumpAdmin(tester, auth: InMemoryAdminAuth(hasFactor: true), repository: repository);
      await signInAdmin(tester);
      await searchFromHeader(tester, 'Radu');

      await tapAdmin(tester, find.bySemanticsLabel('Suspendă: Radu V.'));
      await tester.tap(find.text('Definitivă'));
      await tester.enterText(dialogField(), 'Spam repetat');
      await tester.tap(find.text('Suspendă'));
      await tester.pumpAndSettle();
      expect(find.text('SUSPENDAT'), findsOneWidget);
      expect(find.text('suspendare definitivă'), findsOneWidget);

      await tapAdmin(tester, find.bySemanticsLabel('Ridică suspendarea: Radu V.'));
      expect(find.text('RIDICĂ SUSPENDAREA PENTRU RADU V.'), findsOneWidget);
      await tester.tap(find.text('Ridică suspendarea').last);
      await tester.pumpAndSettle();
      expect(find.text('Scrie motivul.'), findsOneWidget);
      await tester.enterText(dialogField(), 'Contestație acceptată');
      await tester.tap(find.text('Ridică suspendarea').last);
      await tester.pumpAndSettle();
      expect(repository.calls, ['suspend:u-radu:Spam repetat:null', 'lift:u-radu:Contestație acceptată']);
      expect(find.text('ACTIV'), findsOneWidget);

      await tapAdmin(tester, find.bySemanticsLabel('Istoric: Radu V.'));
      expect(find.text('SUSPENDĂRILE LUI RADU V.'), findsOneWidget);
      expect(find.text('Spam repetat'), findsOneWidget);
      expect(find.text('RIDICATĂ'), findsOneWidget);
      expect(find.text('pe 18 dec. 2026, 09:30: Contestație acceptată'), findsOneWidget);
      await tester.tap(find.text('Închide'));
      await tester.pumpAndSettle();
      expect(find.text('SUSPENDĂRILE LUI RADU V.'), findsNothing);
    });

    testWidgets('„Moderator local…”: zona căutată; refuzul serverului rămâne în dialog', (tester) async {
      final repository = designAdminData();
      await pumpAdmin(tester, auth: InMemoryAdminAuth(hasFactor: true), repository: repository);
      await signInAdmin(tester);
      await searchFromHeader(tester, 'Radu');
      await tapAdmin(tester, find.bySemanticsLabel('Moderator local: Radu V.'));
      expect(find.text('RADU V.: MODERATOR LOCAL'), findsOneWidget);

      await tester.tap(find.text('Dă rolul'));
      await tester.pumpAndSettle();
      expect(find.text('Alege zona.'), findsOneWidget);

      await tester.enterText(dialogField(), 'Flo');
      await tester.tap(find.bySemanticsLabel('Caută: Caută localitatea sau sectorul'));
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Floreni, Suceava · fără grupuri încă'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Florești, Cluj'));
      await tester.pumpAndSettle();

      repository.failNext = const AdminException(AdminFailure.moderatorOutsideArea);
      await tester.tap(find.text('Dă rolul'));
      await tester.pumpAndSettle();
      expect(find.text('Moderatorul local trebuie să locuiască în zona lui.'), findsOneWidget);
      await tester.tap(find.text('Dă rolul'));
      await tester.pumpAndSettle();
      expect(repository.calls, ['grant:u-radu:a-floresti', 'grant:u-radu:a-floresti']);
      expect(find.text('RADU V.: MODERATOR LOCAL'), findsNothing);
    });
  });

  group('moderatori locali', () {
    testWidgets('lista, adăugarea cu contul și zona, retragerea rolului', (tester) async {
      final repository = designAdminData();
      await pumpAdmin(tester, auth: InMemoryAdminAuth(hasFactor: true), repository: repository);
      await signInAdmin(tester);
      await openSection(tester, 'Moderatori locali');
      expect(find.text('Sectorul 6, București'), findsOneWidget);
      expect(find.text('INACTIV'), findsOneWidget);
      expect(find.text('nu mai îndeplinește condițiile'), findsOneWidget);

      await tester.tap(find.text('Adaugă moderator…'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Dă rolul'));
      await tester.pumpAndSettle();
      expect(find.text('Alege contul.'), findsOneWidget);
      await tester.enterText(dialogField(), 'Elena');
      await tester.tap(find.bySemanticsLabel('Caută: Caută contul (prenume sau email exact)'));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Elena M., Timișoara'));
      await tester.pumpAndSettle();
      await tester.enterText(dialogField(), 'Floreș');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Florești, Cluj'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Dă rolul'));
      await tester.pumpAndSettle();
      expect(repository.calls, ['grant:u-elena:a-floresti']);
      expect(find.text('Florești, Cluj'), findsOneWidget);

      await tapAdmin(tester, find.bySemanticsLabel('Retrage rolul: Mihai D., Bragadiru'));
      expect(find.text('RETRAGI ROLUL LUI MIHAI D. ÎN BRAGADIRU?'), findsOneWidget);
      await tester.tap(find.text('Retrage rolul').last);
      await tester.pumpAndSettle();
      expect(repository.calls.last, 'revoke:u-mihai:a-bragadiru');
      expect(find.text('INACTIV'), findsNothing);
    });
  });

  group('anunțuri pe zone', () {
    testWidgets('lista, anunțul nou cu verificările, oprirea', (tester) async {
      final repository = designAdminData();
      await pumpAdmin(tester, auth: InMemoryAdminAuth(hasFactor: true), repository: repository);
      await signInAdmin(tester);
      await openSection(tester, 'Anunțuri pe zone');
      expect(find.text('Program de sărbători'), findsOneWidget);
      expect(find.text('Toate zonele'), findsOneWidget);
      expect(find.text('Cluj-Napoca, Cluj'), findsOneWidget);
      expect(find.text('17 dec. 2026, 10:00 – 27 dec. 2026, 10:00'), findsOneWidget);
      expect(find.text('OPRIT'), findsOneWidget);
      expect(find.bySemanticsLabel('Oprește: Alergare în parc'), findsNothing);

      await tester.tap(find.text('Anunț nou…'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Publică'));
      await tester.pumpAndSettle();
      expect(find.text('Scrie titlul.'), findsOneWidget);

      await tester.tap(find.text('O zonă'));
      await tester.pumpAndSettle();
      await tester.enterText(dialogField(1), 'Sală nouă');
      await tester.enterText(dialogField(2), 'Se deschide luni.');
      await tester.tap(find.text('Publică'));
      await tester.pumpAndSettle();
      expect(find.text('Alege zona.'), findsOneWidget);

      await tester.tap(find.text('Toate zonele').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Până la oprire'));
      await tester.tap(find.text('Publică'));
      await tester.pumpAndSettle();
      expect(repository.calls, ['announce:all:Sală nouă']);
      expect(find.text('Sală nouă'), findsOneWidget);
      expect(find.text('din 18 dec. 2026, 09:30, până la oprire'), findsOneWidget);

      await tapAdmin(tester, find.bySemanticsLabel('Oprește: Program de sărbători'));
      expect(find.text('OPREȘTI ANUNȚUL „PROGRAM DE SĂRBĂTORI”?'), findsOneWidget);
      await tester.tap(find.text('Oprește').last);
      await tester.pumpAndSettle();
      expect(repository.calls.last, 'end:2');
      expect(find.text('OPRIT'), findsNWidgets(2));
    });

    testWidgets('anunțul pentru o zonă și durata de 30 de zile', (tester) async {
      final repository = designAdminData();
      await pumpAdmin(tester, auth: InMemoryAdminAuth(hasFactor: true), repository: repository);
      await signInAdmin(tester);
      await openSection(tester, 'Anunțuri pe zone');
      await tester.tap(find.text('Anunț nou…'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('O zonă'));
      await tester.pumpAndSettle();
      await tester.enterText(dialogField(), 'Flo');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Florești, Cluj'));
      await tester.pumpAndSettle();
      expect(find.text('Schimbă'), findsOneWidget);
      await tester.enterText(dialogField(), 'Alergare');
      await tester.enterText(dialogField(1), 'Duminică, la 9.');
      await tester.tap(find.text('30 de zile'));
      await tester.tap(find.text('Publică'));
      await tester.pumpAndSettle();
      expect(repository.calls, ['announce:a-floresti:Alergare']);
      expect(repository.announcementList.first.endsAt, designNow.add(const Duration(days: 30)));
      expect(find.text('Florești, Cluj'), findsOneWidget);
    });
  });

  group('jurnalul acțiunilor', () {
    testWidgets('doar de citit: acțiunile cu numele lor și detaliile utile', (tester) async {
      await pumpAdmin(tester, auth: InMemoryAdminAuth(hasFactor: true), repository: designAdminData());
      await signInAdmin(tester);
      await openSection(tester, 'Jurnalul acțiunilor');
      expect(find.text('Cont suspendat'), findsOneWidget);
      expect(find.text('motiv: Spam repetat · suspendare definitivă'), findsOneWidget);
      expect(find.text('Versiune minimă schimbată'), findsOneWidget);
      expect(find.text('Android: 1.2.0'), findsOneWidget);
      expect(find.text('Grupuri create'), findsOneWidget);
      expect(find.text('Sistemul'), findsOneWidget);
      expect(find.text('Începutul jurnalului.'), findsOneWidget);
      // Nimic de schimbat sau de șters.
      for (final label in ['Șterge', 'Ascunde', 'Oprește']) {
        expect(find.text(label), findsNothing);
      }
    });

    testWidgets('paginile: „Mai vechi” aduce următoarele, până la început', (tester) async {
      final repository = designAdminData();
      repository.audit
        ..clear()
        ..addAll([
          for (var i = 1; i <= AdminAuditSection.pageSize + 7; i++)
            AuditEntry(
              id: i,
              at: designNow.subtract(Duration(minutes: i)),
              action: 'moderation.hidden',
            ),
        ]);
      await pumpAdmin(tester, auth: InMemoryAdminAuth(hasFactor: true), repository: repository);
      await signInAdmin(tester);
      await openSection(tester, 'Jurnalul acțiunilor');
      expect(find.text('Mesaj ascuns'), findsNWidgets(AdminAuditSection.pageSize));
      await tapAdmin(tester, find.text('Mai vechi'));
      expect(find.text('Mesaj ascuns'), findsNWidgets(AdminAuditSection.pageSize + 7));
      expect(find.text('Începutul jurnalului.'), findsOneWidget);
      expect(find.text('Mai vechi'), findsNothing);
    });

    testWidgets('curățarea automată: doar numerele, fără admin', (tester) async {
      final repository = designAdminData();
      repository.audit
        ..clear()
        ..add(
          AuditEntry(
            id: 1,
            at: designNow,
            action: 'retention.purged',
            details: const {'audit_log': 12, 'suspensions': 1, 'unconfirmed_accounts': 3},
          ),
        );
      await pumpAdmin(tester, auth: InMemoryAdminAuth(hasFactor: true), repository: repository);
      await signInAdmin(tester);
      await openSection(tester, 'Jurnalul acțiunilor');
      expect(find.text('Curățare automată'), findsOneWidget);
      expect(find.textContaining('Jurnal: 12 · suspendări: 1 · conturi neconfirmate: 3'), findsOneWidget);
      expect(find.textContaining('intrările mai vechi de 2 ani se șterg automat'), findsOneWidget);
    });
  });

  group('versiunea minimă', () {
    testWidgets('formatul, confirmarea, scoaterea minimului', (tester) async {
      final repository = designAdminData()..versions = const AdminMinVersions(ios: '1.1.0');
      await pumpAdmin(tester, auth: InMemoryAdminAuth(hasFactor: true), repository: repository);
      await signInAdmin(tester);
      await openSection(tester, 'Aplicație · versiune minimă');
      expect(find.text('Acum: fără minim'), findsOneWidget);
      expect(find.text('Acum: 1.1.0'), findsOneWidget);
      expect(find.bySemanticsLabel('Fără minim…: Android'), findsNothing);

      await tester.enterText(find.byType(EditableText).at(1), '1.3');
      await tester.tap(find.bySemanticsLabel('Salvează…: Android'));
      await tester.pumpAndSettle();
      expect(find.text('Versiunea are forma 1.3.0 (trei numere).'), findsOneWidget);
      expect(repository.calls, isEmpty);

      await tester.enterText(find.byType(EditableText).at(1), '1.3.0');
      await tester.tap(find.bySemanticsLabel('Salvează…: Android'));
      await tester.pumpAndSettle();
      expect(find.text('ANDROID: MINIM 1.3.0'), findsOneWidget);
      await tester.tap(find.text('Setează'));
      await tester.pumpAndSettle();
      expect(repository.calls, ['version:android:1.3.0']);
      expect(find.text('Acum: 1.3.0'), findsOneWidget);
      expect(find.text('Salvat.'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Fără minim…: iOS'));
      await tester.pumpAndSettle();
      expect(find.text('IOS: FĂRĂ MINIM?'), findsOneWidget);
      await tester.tap(find.text('Scoate minimul'));
      await tester.pumpAndSettle();
      expect(repository.calls.last, 'version:ios:null');
      expect(find.text('Acum: fără minim'), findsOneWidget);
    });
  });

  group('așezarea', () {
    for (final (name, size, textScale) in [
      ('1440 × 1000', adminScreen, 1.0),
      ('1024 × 768 · text 1,3×', const Size(1024, 768), 1.3),
      ('390 × 844', adminNarrow, 1.0),
    ]) {
      testWidgets('toate secțiunile și dialogurile încap · $name', (tester) async {
        await pumpAdmin(
          tester,
          auth: InMemoryAdminAuth(hasFactor: true),
          repository: designAdminData(),
          size: size,
          textScale: textScale,
        );
        await signInAdmin(tester);
        await searchFromHeader(tester, 'Radu');
        await tapAdmin(tester, find.bySemanticsLabel('Istoric: Radu V.'));
        expect(tester.takeException(), isNull);
        await tapAdmin(tester, find.bySemanticsLabel('Moderator local: Radu V.'));
        expect(tester.takeException(), isNull);
        await tester.tap(find.text('Renunță'));
        await tester.pumpAndSettle();
        for (final section in [
          'Anunțuri pe zone',
          'Moderatori locali',
          'Jurnalul acțiunilor',
          'Aplicație · versiune minimă',
        ]) {
          await tapAdmin(tester, find.text(section).first);
          expect(tester.takeException(), isNull, reason: section);
        }
        await tapAdmin(tester, find.text('Anunțuri pe zone').first);
        await tapAdmin(tester, find.text('Anunț nou…'));
        await tapAdmin(tester, find.text('O zonă'));
        expect(tester.takeException(), isNull);
      });
    }
  });
}
