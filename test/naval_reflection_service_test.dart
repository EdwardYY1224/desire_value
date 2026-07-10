import 'package:desire_value/features/calculator/application/naval_reflection_service.dart';
import 'package:desire_value/features/calculator/domain/future_value_calculator.dart';
import 'package:desire_value/features/calculator/domain/investment_preset.dart';
import 'package:desire_value/features/calculator/domain/purchase_category.dart';
import 'package:test/test.dart';

void main() {
  group('NavalReflectionService', () {
    const service = NavalReflectionService();
    final simulation = const FutureValueCalculator().simulate(
      presentValue: 7490,
      preset: investmentPresetById('sp500'),
      annualReturn: 0.08,
      selectedHorizonMonths: 120,
    );

    test('selects result shortlines deterministically', () {
      final category = purchaseCategoryById('limited_time_hype');

      final first = service.buildResultShortline(
        productName: 'Limited edition shoes',
        category: category,
        simulation: simulation,
      );
      final second = service.buildResultShortline(
        productName: 'Limited edition shoes',
        category: category,
        simulation: simulation,
      );

      expect(second.chinese, first.chinese);
      expect(second.english, first.english);
    });

    test('selects style reflections separately from result shortlines', () {
      final category = purchaseCategoryById('impulse');
      final result = service.buildResultShortline(
        productName: 'Headphones',
        category: category,
        simulation: simulation,
      );
      final style = service.buildStyleReflection(
        productName: 'Headphones',
        category: category,
        simulation: simulation,
      );

      expect(result.chinese, isNotEmpty);
      expect(result.english, isNotEmpty);
      expect(style.chinese, isNotEmpty);
      expect(style.english, isNotEmpty);
      expect(style.english, isNot(result.english));
    });
  });
}
