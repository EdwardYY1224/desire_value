import 'package:desire_value/features/calculator/application/share_result_service.dart';
import 'package:desire_value/features/calculator/domain/future_value_calculator.dart';
import 'package:desire_value/features/calculator/domain/investment_preset.dart';
import 'package:test/test.dart';

void main() {
  group('ShareResultService', () {
    const service = ShareResultService();

    test('builds a share message with product name, horizon, source, and url', () {
      final simulation = const FutureValueCalculator().simulate(
        presentValue: 7490,
        preset: investmentPresetById('tw0050'),
        annualReturn: 0.07,
        selectedHorizonMonths: 60,
      );

      final content = service.build(
        productName: 'AirPods Pro',
        simulation: simulation,
      );

      expect(content.title, 'Desire Value \u5206\u4EAB\u7D50\u679C');
      expect(content.text, contains('AirPods Pro'));
      expect(content.text, contains('5\u5E74\u5F8C'));
      expect(content.text, contains('0050.TW'));
      expect(content.text, contains('NT'));
      expect(content.text, contains(ShareResultService.appUrl));
      expect(content.url, ShareResultService.appUrl);
    });

    test('falls back gracefully when product name is empty', () {
      final simulation = const FutureValueCalculator().simulate(
        presentValue: 3200,
        preset: investmentPresetById('custom'),
        annualReturn: 0.08,
        selectedHorizonMonths: 12,
      );

      final content = service.build(productName: '   ', simulation: simulation);

      expect(content.text, contains('\u9019\u7B46 NT'));
      expect(content.text, contains('\u81EA\u8A02\u5831\u916C\u5047\u8A2D'));
      expect(content.text, contains('1\u5E74\u5F8C'));
    });
  });
}
