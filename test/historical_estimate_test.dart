import 'package:desire_value/features/calculator/domain/estimate_mode.dart';
import 'package:desire_value/features/calculator/domain/future_value_calculator.dart';
import 'package:desire_value/features/calculator/domain/historical_estimate.dart';
import 'package:desire_value/features/calculator/domain/investment_preset.dart';
import 'package:desire_value/features/calculator/domain/return_profile.dart';
import 'package:test/test.dart';

void main() {
  group('HistoricalEstimateService', () {
    const service = HistoricalEstimateService();
    final baseline = const FutureValueCalculator().simulate(
      presentValue: 1000,
      preset: investmentPresetById('sp500'),
      annualReturn: 0.08,
      selectedHorizonMonths: 3,
    );
    const profile = ReturnProfile(
      id: 'sp500',
      name: 'SPY',
      calibrationStatus: 'calibrated',
      metrics: ReturnProfileMetrics(
        startDate: '2016-01-04',
        endDate: '2026-05-11',
        maxDrawdown: -0.34,
        trailingReturns: {
          '3M': 0.10,
          '6M': 0.12,
          '1Y': 0.25,
          '3Y': 0.50,
          '5Y': 0.80,
          '10Y': 2.0,
        },
        annualizedReturns: {
          '3M': 0.4641,
          '6M': 0.2544,
          '1Y': 0.25,
          '3Y': 0.1447,
          '5Y': 0.1247,
          '10Y': 0.1161,
        },
        maxDrawdowns: {
          '3M': -0.08,
          '6M': -0.10,
          '1Y': -0.18,
          '3Y': -0.25,
          '5Y': -0.30,
          '10Y': -0.34,
        },
      ),
    );

    test('uses selected trailing return, annualized return, and drawdown', () {
      final estimate = service.build(
        baseline: baseline,
        requestedMode: EstimateMode.historical,
        profile: profile,
      );

      expect(estimate.isHistorical, isTrue);
      expect(estimate.selectedTrailingReturn, 0.10);
      expect(estimate.selectedAnnualizedReturn, 0.4641);
      expect(estimate.selectedMaxDrawdown, -0.08);
      expect(estimate.simulation.annualReturn, 0.4641);
      expect(estimate.simulation.selectedFutureValue, 1100);
      expect(estimate.simulation.horizonValues[120], 3000);
    });

    test('reports unavailable when historical data is missing', () {
      final estimate = service.build(
        baseline: baseline,
        requestedMode: EstimateMode.historical,
        profile: null,
      );

      expect(estimate.mode, EstimateMode.unavailable);
      expect(estimate.historicalUnavailable, isTrue);
    });

    test('uses custom mode for user-defined annual returns', () {
      final estimate = service.build(
        baseline: baseline,
        requestedMode: EstimateMode.custom,
        profile: null,
      );

      expect(estimate.mode, EstimateMode.custom);
      expect(
        estimate.simulation.selectedFutureValue,
        baseline.selectedFutureValue,
      );
    });
  });
}
