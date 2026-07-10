import 'dart:math';

import 'package:desire_value/features/calculator/domain/estimate_mode.dart';
import 'package:desire_value/features/calculator/domain/future_value_calculator.dart';
import 'package:desire_value/features/calculator/domain/future_value_simulation.dart';
import 'package:desire_value/features/calculator/domain/return_profile.dart';

class DisplayEstimate {
  const DisplayEstimate({
    required this.simulation,
    required this.mode,
    required this.requestedMode,
    required this.selectedTrailingReturn,
    required this.selectedAnnualizedReturn,
    required this.selectedMaxDrawdown,
    required this.sourceEndDate,
  });

  final FutureValueSimulation simulation;
  final EstimateMode mode;
  final EstimateMode requestedMode;
  final double? selectedTrailingReturn;
  final double? selectedAnnualizedReturn;
  final double? selectedMaxDrawdown;
  final String? sourceEndDate;

  bool get isHistorical => mode == EstimateMode.historical;

  bool get historicalUnavailable =>
      requestedMode == EstimateMode.historical &&
      mode == EstimateMode.unavailable;
}

class HistoricalEstimateService {
  const HistoricalEstimateService();

  DisplayEstimate build({
    required FutureValueSimulation baseline,
    required EstimateMode requestedMode,
    required ReturnProfile? profile,
  }) {
    if (requestedMode != EstimateMode.historical) {
      return DisplayEstimate(
        simulation: baseline,
        mode: EstimateMode.custom,
        requestedMode: requestedMode,
        selectedTrailingReturn: null,
        selectedAnnualizedReturn: baseline.annualReturn,
        selectedMaxDrawdown: null,
        sourceEndDate: profile?.metrics?.endDate,
      );
    }

    if (profile?.isCalibrated != true) {
      return DisplayEstimate(
        simulation: baseline,
        mode: EstimateMode.unavailable,
        requestedMode: requestedMode,
        selectedTrailingReturn: null,
        selectedAnnualizedReturn: null,
        selectedMaxDrawdown: null,
        sourceEndDate: profile?.metrics?.endDate,
      );
    }

    final metrics = profile!.metrics!;
    final selectedTrailingReturn = metrics.trailingReturnForLabel(
      baseline.selectedHorizonLabel,
    );
    if (selectedTrailingReturn == null) {
      return DisplayEstimate(
        simulation: baseline,
        mode: EstimateMode.unavailable,
        requestedMode: requestedMode,
        selectedTrailingReturn: null,
        selectedAnnualizedReturn: null,
        selectedMaxDrawdown: null,
        sourceEndDate: metrics.endDate,
      );
    }

    final selectedAnnualizedReturn =
        metrics.annualizedReturnForLabel(baseline.selectedHorizonLabel) ??
        _annualizedReturn(
          trailingReturn: selectedTrailingReturn,
          months: baseline.selectedHorizonMonths,
        );
    final selectedMaxDrawdown = metrics.maxDrawdownForLabel(
      baseline.selectedHorizonLabel,
    );

    final horizonValues = <int, double>{
      for (final months in FutureValueCalculator.horizons)
        months:
            _historicalFutureValue(
              presentValue: baseline.presentValue,
              trailingReturn: metrics.trailingReturnForLabel(
                formatHorizonLabel(months),
              ),
            ) ??
            baseline.horizonValues[months] ??
            baseline.presentValue,
    };

    final points = <FutureValuePoint>[
      FutureValuePoint(
        year: 0,
        futureValue: baseline.presentValue,
        realFutureValue: baseline.presentValue,
      ),
      for (final months in const [12, 36, 60, 120])
        if (metrics.trailingReturnForLabel(formatHorizonLabel(months)) != null)
          FutureValuePoint(
            year: months ~/ 12,
            futureValue: horizonValues[months]!,
            realFutureValue: horizonValues[months]!,
          ),
    ];

    return DisplayEstimate(
      simulation: FutureValueSimulation(
        presentValue: baseline.presentValue,
        annualReturn: selectedAnnualizedReturn,
        inflationRate: baseline.inflationRate,
        preset: baseline.preset,
        selectedHorizonMonths: baseline.selectedHorizonMonths,
        points: points.length > 1 ? points : baseline.points,
        horizonValues: horizonValues,
      ),
      mode: EstimateMode.historical,
      requestedMode: requestedMode,
      selectedTrailingReturn: selectedTrailingReturn,
      selectedAnnualizedReturn: selectedAnnualizedReturn,
      selectedMaxDrawdown: selectedMaxDrawdown,
      sourceEndDate: metrics.endDate,
    );
  }

  static double? _historicalFutureValue({
    required double presentValue,
    required double? trailingReturn,
  }) {
    if (trailingReturn == null) {
      return null;
    }
    return presentValue * (1 + trailingReturn);
  }

  static double _annualizedReturn({
    required double trailingReturn,
    required int months,
  }) {
    return pow(1 + trailingReturn, 12 / months).toDouble() - 1;
  }
}
