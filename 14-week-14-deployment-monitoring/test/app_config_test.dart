import 'package:campus_notify/config/app_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppConfig', () {
    test('menyediakan nilai konfigurasi publik default tanpa secret', () {
      expect(AppConfig.appEnv, 'development');
      expect(AppConfig.apiBaseUrl, 'https://example-campus-api.test');
      expect(AppConfig.isProduction, isFalse);
    });
  });
}
