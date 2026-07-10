import 'package:desire_value/features/settings/domain/app_settings.dart';
import 'package:test/test.dart';

void main() {
  group('AppSettings', () {
    test('validates known defaults', () {
      const settings = AppSettings(
        defaultPresetId: 'sp500',
        defaultHorizonMonths: 120,
        defaultCategoryId: 'practical',
      );

      expect(settings.hasValidDefaults, isTrue);
    });

    test('rejects unknown horizon defaults', () {
      const settings = AppSettings(defaultHorizonMonths: 999);

      expect(settings.hasValidDefaults, isFalse);
    });

    test('rejects unknown preset defaults', () {
      const settings = AppSettings(defaultPresetId: 'savings');

      expect(settings.hasValidDefaults, isFalse);
    });
  });
}
