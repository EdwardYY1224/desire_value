import 'dart:math';

import 'package:desire_value/features/calculator/domain/future_value_simulation.dart';
import 'package:desire_value/features/calculator/domain/investment_preset.dart';

class FutureValueCalculator {
  const FutureValueCalculator();

  static const horizons = [3, 6, 12, 36, 60, 120];

  double futureValue({
    required double presentValue,
    required double annualReturn,
    required double years,
  }) {
    if (presentValue <= 0 || years < 0) {
      return 0;
    }
    return presentValue * pow(1 + annualReturn, years).toDouble();
  }

  double realFutureValue({
    required double futureValue,
    required double inflationRate,
    required double years,
  }) {
    if (futureValue <= 0 || years < 0) {
      return 0;
    }
    return futureValue / pow(1 + inflationRate, years).toDouble();
  }

  double monthlyContributionFutureValue({
    required double monthlyContribution,
    required double annualReturn,
    required int months,
  }) {
    if (monthlyContribution <= 0 || months <= 0) {
      return 0;
    }

    final monthlyReturn = pow(1 + annualReturn, 1 / 12).toDouble() - 1;
    if (monthlyReturn == 0) {
      return monthlyContribution * months;
    }

    return monthlyContribution *
        ((pow(1 + monthlyReturn, months).toDouble() - 1) / monthlyReturn);
  }

  FutureValueSimulation simulate({
    required double presentValue,
    required InvestmentPreset preset,
    required double annualReturn,
    required int selectedHorizonMonths,
    double inflationRate = 0.02,
    int maxYears = 10,
  }) {
    final points = <FutureValuePoint>[
      FutureValuePoint(
        year: 0,
        futureValue: presentValue,
        realFutureValue: presentValue,
      ),
    ];

    for (var year = 1; year <= maxYears; year++) {
      final fv = futureValue(
        presentValue: presentValue,
        annualReturn: annualReturn,
        years: year.toDouble(),
      );
      points.add(
        FutureValuePoint(
          year: year,
          futureValue: fv,
          realFutureValue: realFutureValue(
            futureValue: fv,
            inflationRate: inflationRate,
            years: year.toDouble(),
          ),
        ),
      );
    }

    return FutureValueSimulation(
      presentValue: presentValue,
      annualReturn: annualReturn,
      inflationRate: inflationRate,
      preset: preset,
      selectedHorizonMonths: selectedHorizonMonths,
      points: points,
      horizonValues: {
        for (final months in horizons)
          months: futureValue(
            presentValue: presentValue,
            annualReturn: annualReturn,
            years: months / 12,
          ),
      },
    );
  }
}
