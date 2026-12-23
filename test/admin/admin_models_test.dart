import 'package:flutter_test/flutter_test.dart';
import 'package:forma/admin/domain/admin_models.dart';
import 'package:forma/admin/presentation/sections/suspend_dialog.dart';

/// Regulile pure ale panoului: erorile serverului, versiunea, anunțurile, jurnalul, duratele.
void main() {
  group('AdminFailure.fromServer', () {
    test('rolul și al doilea pas', () {
      expect(AdminFailure.fromServer('admin_required'), AdminFailure.notAdmin);
      expect(AdminFailure.fromServer('admin_mfa_required'), AdminFailure.mfaRequired);
    });

    test('ce a decis între timp altcineva e „stale”', () {
      for (final name in [
        'group_request_not_found',
        'group_request_not_pending',
        'announcement_not_found',
        'local_moderator_not_found',
        'message_not_found',
        'message_already_hidden',
        'message_not_reported',
        'message_author_deleted',
      ]) {
        expect(AdminFailure.fromServer(name), AdminFailure.stale, reason: name);
      }
    });

    test('verificările formularului', () {
      expect(AdminFailure.fromServer('reason_required'), AdminFailure.reasonRequired);
      expect(AdminFailure.fromServer('title_too_long'), AdminFailure.titleTooLong);
      expect(AdminFailure.fromServer('invalid_platform'), AdminFailure.invalidVersion);
      expect(AdminFailure.fromServer('moderator_outside_area'), AdminFailure.moderatorOutsideArea);
    });

    test('o eroare necunoscută nu deschide nimic: „Serverul nu răspunde”', () {
      expect(AdminFailure.fromServer('permission denied for table profiles'), AdminFailure.network);
    });
  });

  group('AdminVersionInput', () {
    test('trei numere, ca pe server', () {
      for (final ok in ['1.3.0', '10.0.12', ' 2.0.0 ']) {
        expect(AdminVersionInput.isValid(ok), isTrue, reason: ok);
      }
      for (final bad in ['1.3', '1.3.0.1', 'v1.3.0', '1.3.0-beta', '', '12345.0.0']) {
        expect(AdminVersionInput.isValid(bad), isFalse, reason: bad);
      }
    });
  });

  group('AnnouncementInput', () {
    test('prima problemă, în ordinea câmpurilor', () {
      expect(AnnouncementInput.check(title: ' ', body: ''), AdminFailure.titleRequired);
      expect(AnnouncementInput.check(title: 'Sală', body: '  '), AdminFailure.bodyRequired);
      expect(AnnouncementInput.check(title: 'Sală', body: 'Se deschide luni.'), isNull);
    });

    test('limitele de pe server (80 și 500), numărate ca char_length', () {
      expect(AnnouncementInput.check(title: 'a' * 80, body: 'b'), isNull);
      expect(AnnouncementInput.check(title: 'a' * 81, body: 'b'), AdminFailure.titleTooLong);
      expect(AnnouncementInput.check(title: 'a', body: 'b' * 501), AdminFailure.bodyTooLong);
      // 80 de emoji: 160 de unități UTF-16, dar 80 de caractere pentru server.
      expect(AnnouncementInput.check(title: '💪' * 80, body: 'b'), isNull);
    });
  });

  group('duratele', () {
    final now = DateTime(2026, 12, 18, 9, 30);

    test('anunțurile: 7 zile, 30 de zile, până la oprire', () {
      expect(AnnouncementLength.week.until(now), DateTime(2026, 12, 25, 9, 30));
      expect(AnnouncementLength.month.until(now), DateTime(2027, 1, 17, 9, 30));
      expect(AnnouncementLength.open.until(now), isNull);
    });

    test('suspendările: o zi, 7, 30, definitiv', () {
      expect(SuspensionLength.day.until(now), DateTime(2026, 12, 19, 9, 30));
      expect(SuspensionLength.week.until(now), DateTime(2026, 12, 25, 9, 30));
      expect(SuspensionLength.month.until(now), DateTime(2027, 1, 17, 9, 30));
      expect(SuspensionLength.permanent.until(now), isNull);
    });
  });

  group('AuditAction', () {
    test('numele de pe server', () {
      expect(AuditAction.fromServer('user.suspended'), AuditAction.userSuspended);
      expect(AuditAction.fromServer('app.min_version'), AuditAction.minVersion);
      expect(AuditAction.fromServer('local_moderator.granted'), AuditAction.moderatorGranted);
    });

    test('o acțiune nouă rămâne „other”, cu numele ei', () {
      expect(AuditAction.fromServer('something.new'), AuditAction.other);
      expect(AuditAction.fromServer(''), AuditAction.other);
    });

    test('fiecare acțiune scrisă de migrări are un nume', () {
      final names = {for (final a in AuditAction.values) a.serverName};
      for (final name in [
        'role.set',
        'account.deleted',
        'groups.created',
        'filter.term_added',
        'filter.term_removed',
        'group_request.approved',
        'group_request.rejected',
        'local_moderator.granted',
        'local_moderator.revoked',
        'moderation.hidden',
        'moderation.restored',
        'user.suspended',
        'user.unsuspended',
        'announcement.created',
        'announcement.ended',
        'app.min_version',
      ]) {
        expect(names, contains(name));
      }
    });
  });
}
