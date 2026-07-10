import 'package:desire_value/features/calculator/domain/investment_preset.dart';

String formatHorizonLabel(int months) {
  if (months < 12) {
    return '${months}M';
  }
  return '${months ~/ 12}Y';
}

String formatHorizonWords(int months) {
  if (months < 12) {
    return '$months months';
  }
  final years = months ~/ 12;
  return years == 1 ? '1 year' : '$years years';
}

String formatHorizonChinese(int months) {
  if (months < 12) {
    return '$months 個月';
  }
  return '${months ~/ 12} 年';
}

class FutureValuePoint {
  const FutureValuePoint({
    required this.year,
    required this.futureValue,
    required this.realFutureValue,
  });

  final int year;
  final double futureValue;
  final double realFutureValue;
}

class FutureValueSimulation {
  const FutureValueSimulation({
    required this.presentValue,
    required this.annualReturn,
    required this.inflationRate,
    required this.preset,
    required this.selectedHorizonMonths,
    required this.points,
    required this.horizonValues,
  });

  final double presentValue;
  final double annualReturn;
  final double inflationRate;
  final InvestmentPreset preset;
  final int selectedHorizonMonths;
  final List<FutureValuePoint> points;
  final Map<int, double> horizonValues;

  double get selectedFutureValue =>
      horizonValues[selectedHorizonMonths] ?? presentValue;

  String get selectedHorizonLabel => formatHorizonLabel(selectedHorizonMonths);

  String get selectedHorizonWords => formatHorizonWords(selectedHorizonMonths);

  String get selectedHorizonChinese =>
      formatHorizonChinese(selectedHorizonMonths);
}
