import 'package:flutter_test/flutter_test.dart';
import 'package:forma/features/community/domain/community.dart';
import 'package:forma/features/onboarding/domain/equipment.dart';
import 'package:forma/features/onboarding/domain/onboarding_answers.dart';
import 'package:forma/features/plan/domain/exercise.dart';
import 'package:forma/features/plan/domain/split_planner.dart';
import 'package:forma/features/telemetry/domain/privacy_scrubber.dart';
import 'package:forma/features/telemetry/domain/telemetry_event.dart';
import 'package:forma/features/telemetry/domain/telemetry_gate.dart';
import 'package:forma/features/telemetry/domain/telemetry_setup.dart';
import 'package:forma/features/workout/domain/extra_workout.dart';
import 'package:forma/features/workout/domain/workout_log.dart';

const _key = 'phc_abcdefghijklmnopqrstuvwxyz0123';
const _dsn = 'https://0123456789abcdef0123456789abcdef@o4508000000000000.ingest.de.sentry.io/4508000000000001';

TelemetrySetup _parse({String key = '', String host = '', String dsn = '', String inDebug = ''}) =>
    TelemetrySetup.parse(posthogKey: key, posthogHost: host, sentryDsn: dsn, inDebug: inDebug);

/// Câte un exemplu din fiecare eveniment aprobat.
List<TelemetryEvent> _allEvents() => [
  TelemetryEvent.appOpened(hasPlan: true),
  TelemetryEvent.accountCreated(),
  TelemetryEvent.planCreated(
    firstPlan: true,
    goal: Goal.strength,
    level: ExperienceLevel.some,
    sessionLength: SessionLength.min45,
    daysPerWeek: 3,
    split: SplitKind.fullBody,
    profile: EquipmentProfileKind.gym,
    equipmentCount: 5,
    focus: TrainingFocus.balanced,
  ),
  TelemetryEvent.workoutStarted(sessionKind: SessionKind.fullBody, exerciseCount: 6, rescheduled: false),
  TelemetryEvent.workoutCompleted(
    sessionKind: SessionKind.legs,
    duration: const Duration(minutes: 47),
    exercisesDone: 5,
    exercisesPlanned: 6,
    setsDone: 15,
    replacementsCount: 1,
    warmup: WarmupStatus.done,
  ),
  TelemetryEvent.exerciseReplaced(from: ExerciseId.legPress, to: ExerciseId.gobletSquat, optionRank: 1),
  TelemetryEvent.sessionRescheduled(action: RescheduleAction.move, sessionKind: SessionKind.upper),
  TelemetryEvent.extraWorkoutStarted(kind: ExtraWorkoutKind.recovery, warningShown: true),
  TelemetryEvent.exerciseGuideOpened(exercise: ExerciseId.backExtension45, media: GuideMedia.clip),
  TelemetryEvent.progressOpened(section: ProgressSection.records),
  TelemetryEvent.calendarSyncChanged(enabled: true),
  TelemetryEvent.communityOpened(hasGroup: false),
  TelemetryEvent.communityMessageSent(),
  TelemetryEvent.communityMessageReported(reason: ReportReason.dangerousAdvice),
  TelemetryEvent.groupRequested(),
  TelemetryEvent.dataExported(),
  TelemetryEvent.updateRequiredShown(storeLink: false),
];

void main() {
  group('TelemetrySetup: doar UE', () {
    test('fără valori: nimic configurat, nicio problemă', () {
      final s = _parse();
      expect(s.isConfigured, isFalse);
      expect(s.problems, isEmpty);
    });

    test('cheia de proiect PostHog, cu gazda UE implicită sau explicită', () {
      expect(_parse(key: _key).posthog?.host, TelemetrySetup.euPosthogHost);
      expect(_parse(key: _key, host: 'https://eu.i.posthog.com/').posthog?.projectKey, _key);
    });

    test('PostHog: gazda din SUA, cheia personală și o cheie greșită sunt refuzate', () {
      expect(_parse(key: _key, host: 'https://us.i.posthog.com').problems, {TelemetryProblem.posthogNotEu});
      expect(_parse(key: _key, host: 'https://eu.posthog.com.evil.io').posthog, isNull);
      expect(_parse(key: 'phx_abcdefghijklmnopqrstuvwxyz0123').problems, {TelemetryProblem.posthogPersonalKey});
      expect(_parse(key: 'phc_scurt').problems, {TelemetryProblem.posthogInvalidKey});
      expect(_parse(host: TelemetrySetup.euPosthogHost).problems, {TelemetryProblem.posthogIncomplete});
    });

    test('Sentry: doar DSN-uri din regiunea UE, fără parte secretă', () {
      expect(_parse(dsn: _dsn).sentry?.dsn, _dsn);
      expect(_parse(dsn: _dsn.replaceFirst('.de.', '.us.')).problems, {TelemetryProblem.sentryNotEu});
      expect(_parse(dsn: _dsn.replaceFirst('.ingest.de.', '.ingest.')).problems, {TelemetryProblem.sentryNotEu});
      expect(_parse(dsn: _dsn.replaceFirst('@', ':0123456789abcdef0123456789abcdef@')).problems, {
        TelemetryProblem.sentrySecretDsn,
      });
      expect(_parse(dsn: 'http${_dsn.substring(5)}').problems, {TelemetryProblem.sentryInvalidDsn});
      expect(_parse(dsn: '$_dsn?x=1').problems, {TelemetryProblem.sentryInvalidDsn});
    });

    test('o valoare greșită oprește doar serviciul ei', () {
      final s = _parse(key: _key, host: 'https://us.i.posthog.com', dsn: _dsn);
      expect(s.posthog, isNull);
      expect(s.sentry, isNotNull);
    });

    test('debug doar cu FORMA_TELEMETRY_IN_DEBUG=true', () {
      expect(_parse(inDebug: 'true').allowInDebug, isTrue);
      expect(_parse(inDebug: 'yes').allowInDebug, isFalse);
    });

    test('mediul e „dev” dacă nu e exact „prod”', () {
      TelemetrySetup env(String value) =>
          TelemetrySetup.parse(posthogKey: '', posthogHost: '', sentryDsn: '', environment: value);
      expect(env('prod').environment, 'prod');
      expect(env('').environment, 'dev');
      expect(env('production').environment, 'dev');
    });
  });

  group('TelemetryGate', () {
    final both = _parse(key: _key, dsn: _dsn);
    TelemetryDecision decide({
      TelemetrySetup? setup,
      bool debug = false,
      String? user = 'u1',
      bool? consent = true,
      bool stopped = false,
    }) => TelemetryGate.decide(
      setup: setup ?? both,
      isDebugBuild: debug,
      userId: user,
      analyticsConsent: consent,
      stoppedThisRun: stopped,
    );

    test('cont + acord + chei + release → amândouă', () {
      expect(decide(), const TelemetryDecision(analytics: true, crashReports: true));
    });

    test('fără acord, acord necunoscut, fără cont sau oprit în rularea asta → nimic', () {
      expect(decide(consent: false), TelemetryDecision.off);
      expect(decide(consent: null), TelemetryDecision.off);
      expect(decide(user: null), TelemetryDecision.off);
      expect(decide(stopped: true), TelemetryDecision.off);
    });

    test('fără chei → nimic, chiar cu acord', () {
      expect(decide(setup: _parse()), TelemetryDecision.off);
      expect(decide(setup: _parse(dsn: _dsn)), const TelemetryDecision(analytics: false, crashReports: true));
    });

    test('debug: nimic, decât cu FORMA_TELEMETRY_IN_DEBUG=true', () {
      expect(decide(debug: true), TelemetryDecision.off);
      expect(
        decide(
          debug: true,
          setup: _parse(key: _key, inDebug: 'true'),
        ).analytics,
        isTrue,
      );
    });
  });

  group('TelemetryEvent', () {
    test('fiecare eveniment aprobat are exemplul lui și trece verificarea', () {
      final events = _allEvents();
      expect(events.map((e) => e.name).toSet(), TelemetryEvent.schema.keys.toSet());
      for (final e in events) {
        expect(e.properties.keys.toSet(), TelemetryEvent.schema[e.name], reason: e.name);
        expect(
          TelemetryEvent.isValid(e.name, {...e.properties, TelemetryEvent.languageKey: 'ro'}),
          isTrue,
          reason: '$e',
        );
      }
    });

    test('valorile sunt doar da/nu, numere și texte din enum-uri', () {
      for (final e in _allEvents()) {
        for (final v in e.properties.values) {
          expect(v is bool || v is int || TelemetryEvent.allowedTextValues.contains(v), isTrue, reason: '$e: $v');
        }
      }
    });

    test('un text liber, o cheie în plus sau un eveniment necunoscut sunt refuzate', () {
      expect(TelemetryEvent.isValid('app_opened', {'has_plan': true, 'email': 'a@b.ro'}), isFalse);
      expect(TelemetryEvent.isValid('community_message_reported', {'reason': 'mesajul lui Ion'}), isFalse);
      expect(TelemetryEvent.isValid('screen_viewed', {}), isFalse);
      expect(TelemetryEvent.isValid('app_opened', {'has_plan': 1.5}), isFalse);
      expect(TelemetryEvent.isValid('app_opened', {'has_plan': true, TelemetryEvent.languageKey: 'de'}), isFalse);
    });

    test('nicio cheie despre sănătate, corp sau persoană', () {
      const banned = [
        'sex',
        'age',
        'weight',
        'kg',
        'injur',
        'pain',
        'discomfort',
        'photo',
        'email',
        'name',
        'locality',
        'group_id',
        'text',
      ];
      for (final keys in TelemetryEvent.schema.values) {
        for (final k in keys) {
          for (final b in banned) {
            expect(k.contains(b), isFalse, reason: k);
          }
        }
      }
    });

    test('durata pe intervale', () {
      expect(TelemetryEvent.durationBucket(const Duration(minutes: 19)), 'under_20');
      expect(TelemetryEvent.durationBucket(const Duration(minutes: 20)), '20_40');
      expect(TelemetryEvent.durationBucket(const Duration(minutes: 59)), '40_60');
      expect(TelemetryEvent.durationBucket(const Duration(minutes: 95)), '60_plus');
    });

    test('PostHog: rămân doar proprietățile evenimentului și cele de sistem permise', () {
      final filtered = PostHogProperties.filter('app_opened', {
        'has_plan': true,
        'app_language': 'ro',
        r'$os': 'Android',
        r'$app_version': '1.0.0',
        r'$device_name': 'Telefonul lui Ion',
        r'$device_model': 'SM-G991B',
        r'$timezone': 'Europe/Bucharest',
        r'$network_carrier': 'Orange',
        r'$locale': 'ro-RO',
        r'$screen_width': 1080,
      });
      expect(filtered.keys.toSet(), {'has_plan', 'app_language', r'$os', r'$app_version'});
    });
  });

  group('PrivacyScrubber', () {
    test('emailuri, tokenuri, UUID-uri, telefoane și parametri din URL-uri', () {
      final out = PrivacyScrubber.scrub(
        'Eroare pentru ion.pop@gmail.com (0745 123 456), user 3f2c8a10-1b2c-4d5e-8f90-123456789abc, '
        'cheie sb_publishable_AbC123, token eyJhbGciOi.eyJzdWIiOiIx.c2lnbmF0dXJl, '
        'la https://x.supabase.co/rest/v1/profiles?email=eq.ion@x.ro&id=eq.5',
      );
      expect(out, isNot(contains('ion.pop')));
      expect(out, isNot(contains('0745')));
      expect(out, isNot(contains('3f2c8a10')));
      expect(out, isNot(contains('AbC123')));
      expect(out, isNot(contains('eyJ')));
      expect(out, isNot(contains('email=eq')));
      expect(out, contains('https://x.supabase.co/rest/v1/profiles'));
    });

    test('un text fără date personale rămâne la fel', () {
      const text = 'RangeError (index): Invalid value: Not in inclusive range 0..5: 6';
      expect(PrivacyScrubber.scrub(text), text);
    });

    test('adresele cererilor și rutele, fără parametri și id-uri', () {
      expect(
        PrivacyScrubber.sanitizeUrl('https://x.supabase.co/storage/v1/object/public/exercise-clips/leg_press.mp4?t=1'),
        'https://x.supabase.co/storage/v1/object/public/exercise-clips/leg_press.mp4',
      );
      expect(
        PrivacyScrubber.sanitizeUrl(
          'https://user:pw@x.supabase.co/rest/v1/messages/3f2c8a10-1b2c-4d5e-8f90-123456789abc',
        ),
        'https://x.supabase.co/rest/v1/messages/:id',
      );
      expect(PrivacyScrubber.sanitizeRoute('/exercise/legPress'), '/exercise/:id');
      expect(PrivacyScrubber.sanitizeRoute('/workout-summary/1734567890'), '/workout-summary/:id');
      expect(PrivacyScrubber.sanitizeRoute('/onboarding/photos/capture?angle=front'), '/onboarding/photos/capture');
      expect(PrivacyScrubber.sanitizeRoute('/today'), '/today');
    });
  });
}
