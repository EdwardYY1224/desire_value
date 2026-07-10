import 'package:desire_value/features/calculator/domain/future_value_calculator.dart';
import 'package:desire_value/features/calculator/domain/investment_preset.dart';
import 'package:test/test.dart';

void main() {
  group('FutureValueCalculator', () {
    const calculator = FutureValueCalculator();

    test('calculates compound future value', () {
      final result = calculator.futureValue(
        presentValue: 10000,
        annualReturn: 0.08,
        years: 10,
      );

      expect(result, closeTo(21589.25, 0.01));
    });

    test('creates horizon values for MVP checkpoints', () {
      final simulation = calculator.simulate(
        presentValue: 7490,
        preset: investmentPresetById('sp500'),
        annualReturn: 0.08,
        selectedHorizonMonths: 120,
      );

      expect(simulation.horizonValues.keys, [3, 6, 12, 36, 60, 120]);
      expect(simulation.selectedFutureValue, closeTo(16170.35, 0.01));
      expect(simulation.points.length, 11);
    });

    test('supports short month-based horizons', () {
      final simulation = calculator.simulate(
        presentValue: 10000,
        preset: investmentPresetById('sp500'),
        annualReturn: 0.08,
        selectedHorizonMonths: 3,
      );

      expect(simulation.selectedHorizonLabel, '3M');
      expect(simulation.selectedFutureValue, closeTo(10194.27, 0.01));
    });

    test('calculates inflation-adjusted future value', () {
      final nominal = calculator.futureValue(
        presentValue: 10000,
        annualReturn: 0.08,
        years: 10,
      );
      final real = calculator.realFutureValue(
        futureValue: nominal,
        inflationRate: 0.02,
        years: 10,
      );

      expect(real, closeTo(17710.70, 0.01));
    });

    test('calculates monthly contribution future value', () {
      final result = calculator.monthlyContributionFutureValue(
        monthlyContribution: 1000,
        annualReturn: 0.12,
        months: 12,
      );

      expect(result, closeTo(12646.50, 0.01));
    });
  });
}
