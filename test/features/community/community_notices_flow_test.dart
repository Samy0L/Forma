import 'package:flutter_test/flutter_test.dart';
import 'package:forma/app/router.dart';
import 'package:forma/features/community/data/community_directory.dart';
import 'package:forma/features/community/data/community_settings_repository.dart';
import 'package:forma/features/community/domain/community_notices.dart';
import 'package:forma/features/community/domain/community_settings.dart';

import '../../support/app_harness.dart';
import '../../support/plan_fixtures.dart';

/// Suspendările și anunțurile din panoul de administrare, în aplicație (Etapa 5, pasul 13).
void main() {
  setUpAll(loadAppFonts);
  const inChat = CommunitySettings(age: AgeAnswer.atLeast18, joined: true, rulesAccepted: CommunityRules.version);

  final park = CommunityAnnouncement(
    id: '2',
    title: 'Întâlnire în parc',
    body: 'Sâmbătă la 10, în Parcul Central. Aduceți apă și un prosop.',
    startsAt: designNow,
  );
  final rules = CommunityAnnouncement(
    id: '1',
    title: 'Regulile noi',
    body: 'Am actualizat regulile grupurilor.',
    startsAt: designNow.subtract(const Duration(days: 1)),
  );

  Finder richText(String text) => find.textContaining(text, findRichText: true);

  testWidgets('suspendare temporară: până când și motivul, fără grup', (tester) async {
    final directory = TestCommunityDirectory()
      ..activeSuspension = CommunitySuspension(
        reason: 'Mesaje jignitoare repetate',
        startsAt: DateTime(2026, 12, 17),
        endsAt: DateTime(2026, 12, 25, 14),
      );
    await pumpForma(
      tester,
      route: AppRoutes.community,
      savedPlan: designSavedPlan(),
      community: inChat,
      communityDirectory: directory,
    );
    expect(find.text('Contul tău e suspendat în Comunitate până pe 25 decembrie 2026, 14:00.'), findsOneWidget);
    expect(find.text('MOTIVUL'), findsNothing, reason: 'titlul cardului nu e etichetă de secțiune');
    expect(find.text('Motivul'), findsOneWidget);
    expect(find.text('Mesaje jignitoare repetate'), findsOneWidget);
    expect(find.text('Planul, antrenamentele și progresul merg ca de obicei.'), findsOneWidget);
    expect(find.bySemanticsLabel('Detalii grup'), findsNothing);
  });

  testWidgets('suspendare definitivă, și înainte de „Intră în grup”', (tester) async {
    final directory = TestCommunityDirectory()
      ..activeSuspension = CommunitySuspension(reason: 'Spam', startsAt: DateTime(2026, 12, 1));
    await pumpForma(
      tester,
      route: AppRoutes.community,
      savedPlan: designSavedPlan(),
      community: const CommunitySettings(age: AgeAnswer.atLeast18),
      communityDirectory: directory,
    );
    expect(find.text('Contul tău are o suspendare definitivă în Comunitate.'), findsOneWidget);
    expect(find.text('Spam'), findsOneWidget);
    expect(find.text('Intră în grup'), findsNothing);
  });

  testWidgets('după ridicarea suspendării, grupul revine la următoarea deschidere a tabului', (tester) async {
    final directory = TestCommunityDirectory()
      ..activeSuspension = CommunitySuspension(reason: 'Spam', startsAt: DateTime(2026, 12, 1));
    await pumpForma(
      tester,
      route: AppRoutes.community,
      savedPlan: designSavedPlan(),
      community: inChat,
      communityDirectory: directory,
    );
    expect(find.text('Contul tău are o suspendare definitivă în Comunitate.'), findsOneWidget);

    directory.activeSuspension = null;
    await tester.tap(find.text('Azi'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Comunitate'));
    await tester.pumpAndSettle();
    expect(find.text('Contul tău are o suspendare definitivă în Comunitate.'), findsNothing);
    expect(find.bySemanticsLabel('Detalii grup'), findsOneWidget);
  });

  testWidgets('anunțul zonei: deasupra chatului, întreg la atingere; „×” îl ascunde și se ține minte', (tester) async {
    final directory = TestCommunityDirectory()..activeAnnouncements = [park, rules];
    final saved = InMemoryCommunitySettingsRepository(inChat);
    await pumpForma(
      tester,
      route: AppRoutes.community,
      savedPlan: designSavedPlan(),
      community: inChat,
      communityDirectory: directory,
      communityRepository: saved,
    );
    expect(richText('Întâlnire în parc'), findsOneWidget);
    expect(richText('Regulile noi'), findsNothing, reason: 'doar cel mai nou');
    expect(find.bySemanticsLabel('Anunț de la echipa Forma'), findsOneWidget);

    await tester.tap(richText('Întâlnire în parc'));
    await tester.pumpAndSettle();
    expect(find.text('ÎNTÂLNIRE ÎN PARC'), findsOneWidget);
    expect(find.text('Sâmbătă la 10, în Parcul Central. Aduceți apă și un prosop.'), findsOneWidget);
    await tester.tap(find.text('Am înțeles'));
    await tester.pumpAndSettle();

    await tester.tap(find.bySemanticsLabel('Ascunde anunțul'));
    await tester.pumpAndSettle();
    expect(richText('Întâlnire în parc'), findsNothing);
    expect(richText('Regulile noi'), findsOneWidget, reason: 'urmează anunțul mai vechi');
    expect((await saved.load())!.dismissedAnnouncements, ['2']);

    await tester.tap(find.bySemanticsLabel('Ascunde anunțul'));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Anunț de la echipa Forma'), findsNothing);
  });

  testWidgets('un anunț închis înainte nu mai apare', (tester) async {
    final directory = TestCommunityDirectory()..activeAnnouncements = [park];
    await pumpForma(
      tester,
      route: AppRoutes.community,
      savedPlan: designSavedPlan(),
      community: inChat.dismissAnnouncement('2'),
      communityDirectory: directory,
    );
    expect(find.bySemanticsLabel('Detalii grup'), findsOneWidget);
    expect(richText('Întâlnire în parc'), findsNothing);
  });

  testWidgets('anunțurile nu apar unui cont suspendat', (tester) async {
    final directory = TestCommunityDirectory()
      ..activeAnnouncements = [park]
      ..activeSuspension = CommunitySuspension(reason: 'Spam', startsAt: DateTime(2026, 12, 1));
    await pumpForma(
      tester,
      route: AppRoutes.community,
      savedPlan: designSavedPlan(),
      community: inChat,
      communityDirectory: directory,
    );
    expect(richText('Întâlnire în parc'), findsNothing);
  });
}
