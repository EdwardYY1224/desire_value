import 'package:desire_value/features/calculator/domain/future_value_calculator.dart';
import 'package:desire_value/features/calculator/domain/investment_preset.dart';
import 'package:desire_value/features/calculator/domain/purchase_category.dart';

class AppSettings {
  const AppSettings({
    this.defaultPresetId = 'sp500',
    this.defaultHorizonMonths = 120,
    this.defaultCategoryId = defaultPurchaseCategoryId,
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
    return FutureValueCalculator.horizons.contains(defaultHorizonMonths) &&
        investmentPresets.any((preset) => preset.id == defaultPresetId) &&
        purchaseCategories.any((category) => category.id == defaultCategoryId);
  }
}
