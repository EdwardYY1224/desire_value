import 'package:desire_value/features/calculator/domain/future_value_calculator.dart';
import 'package:desire_value/features/calculator/domain/investment_preset.dart';

class AppSettings {
  const AppSettings({
    this.defaultPresetId = 'sp500',
    this.defaultHorizonMonths = 120,
    this.defaultCategoryId = '',
    this.showHistoricalData = true,
  });

  final String defaultPresetId;
  final int defaultHorizonMonths;
  final String defaultCategoryId;
  final bool showHistoricalData;

  AppSettings copyWith({
    String? defaultPresetId,
    int? defaultHorizonMonths,
    String? defaultCategoryId,
    bool? showHistoricalData,
  }) {
    return AppSettings(
      defaultPresetId: defaultPresetId ?? this.defaultPresetId,
      defaultHorizonMonths: defaultHorizonMonths ?? this.defaultHorizonMonths,
      defaultCategoryId: defaultCategoryId ?? this.defaultCategoryId,
      showHistoricalData: showHistoricalData ?? this.showHistoricalData,
    );
  }

  bool get hasValidDefaults {
    // The default category is optional (empty means "no preselected reason"),
    // so only the preset and horizon defaults are validated here.
    return FutureValueCalculator.horizons.contains(defaultHorizonMonths) &&
        investmentPresets.any((preset) => preset.id == defaultPresetId);
  }
}
