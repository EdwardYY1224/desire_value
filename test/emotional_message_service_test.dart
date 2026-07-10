import 'package:desire_value/features/calculator/application/emotional_message_service.dart';
import 'package:desire_value/features/calculator/domain/future_value_calculator.dart';
import 'package:desire_value/features/calculator/domain/investment_preset.dart';
import 'package:desire_value/features/calculator/domain/purchase_category.dart';
import 'package:test/test.dart';

void main() {
  group('EmotionalMessageService', () {
    const service = EmotionalMessageService();
    final simulation = const FutureValueCalculator().simulate(
      presentValue: 7490,
      preset: investmentPresetById('sp500'),
      annualReturn: 0.08,
      selectedHorizonMonths: 120,
    );

    test('provides ten or more support messages for every purchase category', () {
      for (final category in purchaseCategories) {
        expect(service.supportMessageCount(category), greaterThanOrEqualTo(10), reason: category.id);
      }
    });

    test('selects category support message deterministically', () {
      final category = purchaseCategoryById('work');

      final first = service.buildSupportMessage(
        productName: 'Notebook',
        category: category,
        simulation: simulation,
      );
      final second = service.buildSupportMessage(
        productName: 'Notebook',
        category: category,
        simulation: simulation,
      );

      expect(second, first);
    });

    test('keeps impulse category in cooldown tone', () {
      final message = service.buildSupportMessage(
        productName: 'Limited edition shoes',
        category: purchaseCategoryById('impulse'),
        simulation: simulation,
      );

      expect(message, anyOf(contains('24 小時'), contains('暫停'), contains('等')));
    });
  });
}
