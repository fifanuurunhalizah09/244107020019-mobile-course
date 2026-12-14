import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

/// Kontrak sink telemetry agar logging Crashlytics dan Analytics mudah diuji secara terisolasi.
abstract interface class TelemetrySink {
  Future<void> logEvent(String name, Map<String, Object> parameters);

  Future<void> recordError(
    Object exception,
    StackTrace stack, {
    String? reason,
    bool fatal = false,
  });
}

/// Implementasi default menggunakan Firebase Crashlytics dan Firebase Analytics.
class FirebaseTelemetrySink implements TelemetrySink {
  const FirebaseTelemetrySink();

  @override
  Future<void> logEvent(String name, Map<String, Object> parameters) async {
    await FirebaseAnalytics.instance.logEvent(
      name: name,
      parameters: parameters,
    );
  }

  @override
  Future<void> recordError(
    Object exception,
    StackTrace stack, {
    String? reason,
    bool fatal = false,
  }) async {
    await FirebaseCrashlytics.instance.recordError(
      exception,
      stack,
      reason: reason,
      fatal: fatal,
    );
  }
}

/// Layanan pemantauan rilis dengan sanitasi otomatis untuk mencegah kebocoran PII/secret.
class TelemetryService {
  TelemetryService({TelemetrySink? sink})
    : _sink = sink ?? const FirebaseTelemetrySink();

  final TelemetrySink _sink;

  static final Set<String> _blockedKeys = {
    'email',
    'token',
    'access_token',
    'refresh_token',
    'password',
    'nik',
    'phone',
    'user_id',
  };

  /// Mengaktifkan handler fatal error Flutter dan PlatformDispatcher untuk Crashlytics.
  static void configureCrashHandlers() {
    FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;
    PlatformDispatcher.instance.onError = (error, stack) {
      FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
      return true;
    };
  }

  /// Menyaring nilai sensitif (email, token API, NIK, nomor HP) dari teks log.
  static String sanitizeLogContext(String raw) {
    var sanitized = raw;
    // Samarkan API key Google (AIza...) dan Bearer token
    sanitized = sanitized.replaceAll(
      RegExp(r'AIza[0-9A-Za-z\-_]{20,}'),
      '[REDACTED_API_KEY]',
    );
    sanitized = sanitized.replaceAll(
      RegExp(r'Bearer\s+[A-Za-z0-9\-._~+/]+=*', caseSensitive: false),
      'Bearer [REDACTED_TOKEN]',
    );
    // Samarkan alamat email
    sanitized = sanitized.replaceAll(
      RegExp(r'[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}'),
      '[REDACTED_EMAIL]',
    );
    // Samarkan NIK (16 digit)
    sanitized = sanitized.replaceAll(RegExp(r'\b\d{16}\b'), '[REDACTED_NIK]');
    // Samarkan nomor telepon Indonesia (08... / +62...)
    sanitized = sanitized.replaceAll(
      RegExp(r'(?:\+62|08)\d{8,12}\b'),
      '[REDACTED_PHONE]',
    );
    return sanitized;
  }

  /// Membersihkan parameter Analytics dari key sensitif dan nilai string berisiko.
  static Map<String, Object> sanitizeAnalyticsParameters(
    Map<String, Object?> rawParameters,
  ) {
    final clean = <String, Object>{};
    for (final entry in rawParameters.entries) {
      final normalizedKey = entry.key.trim().toLowerCase();
      if (_blockedKeys.contains(normalizedKey)) continue;
      final value = entry.value;
      if (value == null) continue;
      if (value is String) {
        clean[entry.key] = sanitizeLogContext(value);
      } else if (value is num || value is bool) {
        clean[entry.key] = value;
      } else {
        clean[entry.key] = sanitizeLogContext(value.toString());
      }
    }
    return clean;
  }

  /// Mencatat event non-sensitif saat umpan balik atau aksi evaluasi beta dikirim.
  Future<void> logBetaFeedbackSent({String screenName = 'home'}) async {
    await logNonSensitiveEvent('beta_feedback_sent', {
      'screen_name': screenName,
    });
  }

  /// Mencatat event Analytics yang sudah disanitasi tanpa menggagalkan alur UI utama.
  Future<void> logNonSensitiveEvent(
    String name,
    Map<String, Object?> parameters,
  ) async {
    final cleanParams = sanitizeAnalyticsParameters(parameters);
    try {
      await _sink.logEvent(name, cleanParams);
    } catch (e) {
      debugPrint('[TelemetryService] logEvent diabaikan: $e');
    }
  }

  /// Mengirim laporan error non-fatal yang sudah disanitasi ke Crashlytics.
  Future<void> recordNonFatalError(
    Object error,
    StackTrace stack, {
    String reason = 'non_fatal_verification',
  }) async {
    final cleanReason = sanitizeLogContext(reason);
    final cleanError = sanitizeLogContext(error.toString());
    try {
      await _sink.recordError(
        Exception(cleanError),
        stack,
        reason: cleanReason,
        fatal: false,
      );
    } catch (e) {
      debugPrint('[TelemetryService] recordError diabaikan: $e');
    }
  }
}
