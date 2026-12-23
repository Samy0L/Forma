import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forma/admin/admin_app.dart';
import 'package:forma/admin/data/admin_auth.dart';
import 'package:forma/admin/data/in_memory_admin_repository.dart';
import 'package:forma/admin/domain/admin_models.dart';
import 'package:forma/admin/presentation/admin_providers.dart';
import 'package:forma/core/time/clock.dart';
import 'package:forma/features/community/domain/community.dart';
import 'package:forma/features/community/domain/moderation.dart';

import '../support/app_harness.dart';

/// Ecranul din design (Admin.dc.html: 1440 × 1000) și unul îngust (telefon).
const Size adminScreen = Size(1440, 1000);
const Size adminNarrow = Size(390, 844);

/// Pornește panoul cu autentificarea și datele din memorie.
Future<ProviderContainer> pumpAdmin(
  WidgetTester tester, {
  required InMemoryAdminAuth auth,
  required InMemoryAdminRepository repository,
  Size size = adminScreen,
  double textScale = 1,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  if (textScale != 1) {
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  }
  tester.platformDispatcher.accessibilityFeaturesTestValue = FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  repository.secondStepDone = () => auth.aal2;
  final container = ProviderContainer(
    overrides: [
      adminAuthProvider.overrideWithValue(auth),
      adminRepositoryProvider.overrideWithValue(repository),
      clockProvider.overrideWithValue(() => designNow),
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const AdminApp()));
  await tester.pumpAndSettle();
  return container;
}

/// Derulează până la [finder] și îl atinge.
Future<void> tapAdmin(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// Intră cu parola și codul (cu factorul TOTP deja confirmat).
Future<void> signInAdmin(WidgetTester tester) async {
  final fields = find.byType(EditableText);
  await tester.enterText(fields.at(0), 'sami@forma.test');
  await tester.enterText(fields.at(1), 'parola-buna');
  await tester.tap(find.text('Intră'));
  await tester.pumpAndSettle();
  await tester.enterText(find.byType(EditableText), '123456');
  await tester.tap(find.text('Confirmă'));
  await tester.pumpAndSettle();
}

/// Datele din design: trei cereri și trei raportări.
InMemoryAdminRepository designAdminData() => InMemoryAdminRepository(
  now: () => designNow,
  requests: [
    AdminGroupRequest(
      id: '1',
      areaName: 'Florești',
      county: 'Cluj',
      requesterName: 'Andrei P.',
      requesterSince: DateTime(2026, 12, 2),
      createdAt: DateTime(2026, 12, 18, 8),
      wantsModerator: true,
    ),
    AdminGroupRequest(
      id: '2',
      areaName: 'Sectorul 6',
      county: 'București',
      requesterName: 'Ioana T.',
      requesterSince: DateTime(2026, 11, 20),
      createdAt: DateTime(2026, 12, 17, 12),
      wantsModerator: true,
    ),
    AdminGroupRequest(
      id: '3',
      areaName: 'Bragadiru',
      county: 'Ilfov',
      requesterName: 'Mihai D.',
      requesterSince: DateTime(2026, 12, 5),
      createdAt: DateTime(2026, 12, 16, 18),
      wantsModerator: false,
    ),
  ],
  reports: [
    ModerationCase(
      messageId: 'm1',
      groupKind: GroupKind.general,
      areaName: 'Cluj-Napoca',
      createdAt: DateTime(2026, 12, 18, 9, 14),
      status: ModerationStatus.autoHidden,
      text: 'Vând suplimente ieftine, scrie-mi în privat…',
      authorName: 'Radu V.',
      authorId: 'u-radu',
      openReports: 4,
      reasons: const [ReportReason.spam],
    ),
    ModerationCase(
      messageId: 'm2',
      groupKind: GroupKind.beginners,
      areaName: 'Iași',
      createdAt: DateTime(2026, 12, 17, 21, 40),
      status: ModerationStatus.inReview,
      text: 'Comentariu jignitor la adresa unui membru',
      authorName: 'Cosmin L.',
      authorId: 'u-cosmin',
      openReports: 2,
      reasons: const [ReportReason.harassment],
    ),
    ModerationCase(
      messageId: 'm3',
      groupKind: GroupKind.general,
      areaName: 'Timișoara',
      createdAt: DateTime(2026, 12, 16, 18, 2),
      status: ModerationStatus.inReview,
      text: 'Link către un site necunoscut',
      authorName: 'Elena M.',
      authorId: 'u-elena',
      openReports: 1,
      reasons: const [ReportReason.other],
    ),
  ],
  users: [
    AdminUser(userId: 'u-radu', displayName: 'Radu V.', memberSince: DateTime(2026, 10, 1), locality: 'Cluj-Napoca'),
    AdminUser(userId: 'u-cosmin', displayName: 'Cosmin L.', memberSince: DateTime(2026, 9, 1), locality: 'Iași'),
    AdminUser(userId: 'u-elena', displayName: 'Elena M.', memberSince: DateTime(2026, 8, 1), locality: 'Timișoara'),
  ],
)..approvedThisMonth = 12;
