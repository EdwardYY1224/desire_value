import 'package:desire_value/features/calculator/domain/future_value_calculator.dart';
import 'package:desire_value/features/calculator/domain/investment_preset.dart';
import 'package:desire_value/features/calculator/domain/purchase_category.dart';
import 'package:desire_value/features/calculator/domain/suggested_purchase_action.dart';
import 'package:test/test.dart';

void main() {
  group('SuggestedPurchaseActionService', () {
    const service = SuggestedPurchaseActionService();

    test('supports small daily purchases without unnecessary friction', () {
      final simulation = const FutureValueCalculator().simulate(
        presentValue: 200,
        preset: investmentPresetById('custom'),
        annualReturn: 0.015,
        selectedHorizonMonths: 3,
      );

      final action = service.build(
        category: purchaseCategoryById('daily'),
        simulation: simulation,
      );

      expect(action.type, SuggestedPurchaseActionType.buyNow);
      expect(action.id, 'buy_now');
    });

    test('keeps health purchases supportive when the amount is modest', () {
      final simulation = const FutureValueCalculator().simulate(
        presentValue: 1200,
        preset: investmentPresetById('sp500'),
        annualReturn: 0.08,
        selectedHorizonMonths: 12,
      );

      final action = service.build(
        category: purchaseCategoryById('health'),
        simulation: simulation,
      );

      expect(action.type, SuggestedPurchaseActionType.buyIfRealNeed);
    });

    test('asks impulse purchases with large tradeoffs to skip for now', () {
      final simulation = const FutureValueCalculator().simulate(
        presentValue: 35000,
        preset: investmentPresetById('nasdaq'),
        annualReturn: 0.10,
        selectedHorizonMonths: 120,
      );

      final action = service.build(
        category: purchaseCategoryById('impulse'),
        simulation: simulation,
      );

      expect(action.type, SuggestedPurchaseActionType.skipForNow);
    });

    test('downgrades limited-time hype into a skip when tradeoff matters', () {
      final simulation = const FutureValueCalculator().simulate(
        presentValue: 12000,
        preset: investmentPresetById('sp500'),
        annualReturn: 0.08,
        selectedHorizonMonths: 120,
      );

      final action = service.build(
        category: purchaseCategoryById('limited_time_hype'),
        simulation: simulation,
      );

      expect(action.type, SuggestedPurchaseActionType.skipForNow);
    });

    test('treats broken replacements as legitimate needs', () {
      final simulation = const FutureValueCalculator().simulate(
        presentValue: 2500,
        preset: investmentPresetById('sp500'),
        annualReturn: 0.08,
        selectedHorizonMonths: 12,
      );

      final action = service.build(
        category: purchaseCategoryById('replace_broken'),
        simulation: simulation,
      );

      expect(action.type, SuggestedPurchaseActionType.buyIfRealNeed);
    });
  });
}
