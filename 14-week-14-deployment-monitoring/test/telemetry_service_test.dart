import 'package:campus_notify/monitoring/telemetry_service.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeTelemetrySink implements TelemetrySink {
  final List<(String, Map<String, Object>)> events = [];
  final List<(Object, String?, bool)> errors = [];
  bool shouldThrow = false;

  @override
  Future<void> logEvent(String name, Map<String, Object> parameters) async {
    if (shouldThrow) throw Exception('Firebase unavailable');
    events.add((name, parameters));
  }

  @override
  Future<void> recordError(
    Object exception,
    StackTrace stack, {
    String? reason,
    bool fatal = false,
  }) async {
    if (shouldThrow) throw Exception('Crashlytics unavailable');
    errors.add((exception, reason, fatal));
  }
}

void main() {
  group('TelemetryService', () {
    test('logBetaFeedbackSent mencatat event beta_feedback_sent dengan screen_name', () async {
      final fakeSink = _FakeTelemetrySink();
      final service = TelemetryService(sink: fakeSink);

      await service.logBetaFeedbackSent(screenName: 'home');

      expect(fakeSink.events, hasLength(1));
      expect(fakeSink.events.first.$1, 'beta_feedback_sent');
      expect(fakeSink.events.first.$2, {'screen_name': 'home'});
    });

    test(
      'sanitizeAnalyticsParameters membuang key sensitif dan menyamarkan PII',
      () {
        final clean = TelemetryService.sanitizeAnalyticsParameters({
          'screen_name': 'profile',
          'email': 'test@campus.ac.id',
          'token': 'Bearer abc123xyz',
          'nik': '3507123456789012',
          'phone': '081234567890',
          'note': 'Hubungi admin@campus.ac.id atau 081234567890',
        });

        expect(clean.containsKey('email'), isFalse);
        expect(clean.containsKey('token'), isFalse);
        expect(clean.containsKey('nik'), isFalse);
        expect(clean.containsKey('phone'), isFalse);
        expect(clean['screen_name'], 'profile');
        expect(clean['note'], 'Hubungi [REDACTED_EMAIL] atau [REDACTED_PHONE]');
      },
    );

    test('sanitizeLogContext menyamarkan API key, Bearer token, NIK, dan email', () {
      const rawLog =
          'Error user@campus.ac.id token Bearer secret.jwt.token key AIzaSyAFJ0iDN6f_5Z1TjsQcYI332glthf1jkhM NIK 3507123456789012';
      final sanitized = TelemetryService.sanitizeLogContext(rawLog);

      expect(sanitized.contains('user@campus.ac.id'), isFalse);
      expect(sanitized.contains('secret.jwt.token'), isFalse);
      expect(sanitized.contains('AIzaSyAFJ0iDN6f'), isFalse);
      expect(sanitized.contains('3507123456789012'), isFalse);
      expect(sanitized, contains('[REDACTED_EMAIL]'));
      expect(sanitized, contains('[REDACTED_TOKEN]'));
      expect(sanitized, contains('[REDACTED_API_KEY]'));
      expect(sanitized, contains('[REDACTED_NIK]'));
    });

    test(
      'recordNonFatalError mengirim error ter-sanitasi dengan fatal=false',
      () async {
        final fakeSink = _FakeTelemetrySink();
        final service = TelemetryService(sink: fakeSink);

        await service.recordNonFatalError(
          Exception('Gagal muat profil test@campus.ac.id'),
          StackTrace.current,
          reason: 'uji_non_fatal_beta',
        );

        expect(fakeSink.errors, hasLength(1));
        expect(fakeSink.errors.first.$2, 'uji_non_fatal_beta');
        expect(fakeSink.errors.first.$3, isFalse);
        expect(
          fakeSink.errors.first.$1.toString(),
          isNot(contains('test@campus.ac.id')),
        );
      },
    );

    test('tidak melempar exception saat Firebase tidak aktif', () async {
      final fakeSink = _FakeTelemetrySink()..shouldThrow = true;
      final service = TelemetryService(sink: fakeSink);

      await service.logBetaFeedbackSent(screenName: 'profile');
      await service.recordNonFatalError(Exception('error'), StackTrace.current);
    });
  });
}
