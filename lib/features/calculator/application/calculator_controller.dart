import 'package:desire_value/features/calculator/domain/future_value_calculator.dart';
import 'package:desire_value/features/calculator/domain/future_value_simulation.dart';
import 'package:desire_value/features/calculator/domain/investment_preset.dart';
import 'package:desire_value/features/calculator/domain/purchase_category.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CalculatorState {
  const CalculatorState({
    this.productName = '',
    this.priceInput = '',
    this.selectedCategoryId = defaultPurchaseCategoryId,
    this.selectedPresetId = 'sp500',
    this.selectedHorizonMonths = 120,
    this.customAnnualReturnInput = '8',
    this.monthlyContributionInput = '',
    this.inflationRate = 0.02,
  });

  final String productName;
  final String priceInput;
  final String selectedCategoryId;
  final String selectedPresetId;
  final int selectedHorizonMonths;
  final String customAnnualReturnInput;
  final String monthlyContributionInput;
  final double inflationRate;

  InvestmentPreset get selectedPreset => investmentPresetById(selectedPresetId);

  PurchaseCategory get selectedCategory =>
      purchaseCategoryById(selectedCategoryId);

  double get price {
    final normalized = priceInput.replaceAll(',', '').trim();
    return double.tryParse(normalized) ?? 0;
  }

  double get customAnnualReturn {
    final parsed = double.tryParse(customAnnualReturnInput.trim());
    if (parsed == null) {
      return selectedPreset.annualReturn;
    }
    return parsed / 100;
  }

  double get monthlyContribution {
    final normalized = monthlyContributionInput.replaceAll(',', '').trim();
    return double.tryParse(normalized) ?? 0;
  }

  double get effectiveAnnualReturn {
    return selectedPreset.isCustom
        ? customAnnualReturn
        : selectedPreset.annualReturn;
  }

  bool get hasValidPrice => price > 0;

  bool get hasValidMonthlyContribution => monthlyContribution > 0;

  FutureValueSimulation? get simulation {
    if (!hasValidPrice) {
      return null;
    }
    return const FutureValueCalculator().simulate(
      presentValue: price,
      preset: selectedPreset,
      annualReturn: effectiveAnnualReturn,
      selectedHorizonMonths: selectedHorizonMonths,
      inflationRate: inflationRate,
    );
  }

  CalculatorState copyWith({
    String? productName,
    String? priceInput,
    String? selectedCategoryId,
    String? selectedPresetId,
    int? selectedHorizonMonths,
    String? customAnnualReturnInput,
    String? monthlyContributionInput,
    double? inflationRate,
  }) {
    return CalculatorState(
      productName: productName ?? this.productName,
      priceInput: priceInput ?? this.priceInput,
      selectedCategoryId: selectedCategoryId ?? this.selectedCategoryId,
      selectedPresetId: selectedPresetId ?? this.selectedPresetId,
      selectedHorizonMonths:
          selectedHorizonMonths ?? this.selectedHorizonMonths,
      customAnnualReturnInput:
          customAnnualReturnInput ?? this.customAnnualReturnInput,
      monthlyContributionInput:
          monthlyContributionInput ?? this.monthlyContributionInput,
      inflationRate: inflationRate ?? this.inflationRate,
    );
  }
}

class CalculatorController extends Notifier<CalculatorState> {
  @override
  CalculatorState build() => const CalculatorState();

  void updateProductName(String value) {
    state = state.copyWith(productName: value);
  }

  void updatePrice(String value) {
    state = state.copyWith(priceInput: value);
  }

  void selectCategory(String categoryId) {
    state = state.copyWith(selectedCategoryId: categoryId);
  }

  void selectPreset(String presetId) {
    state = state.copyWith(selectedPresetId: presetId);
  }

  void selectHorizon(int horizonMonths) {
    state = state.copyWith(selectedHorizonMonths: horizonMonths);
  }

  void updateCustomAnnualReturn(String value) {
    state = state.copyWith(customAnnualReturnInput: value);
  }

  void updateMonthlyContribution(String value) {
    state = state.copyWith(monthlyContributionInput: value);
  }

  void applyDefaults({
    required String presetId,
    required int horizonMonths,
    required String categoryId,
  }) {
    state = state.copyWith(
      selectedPresetId: presetId,
      selectedHorizonMonths: horizonMonths,
      selectedCategoryId: categoryId,
    );
  }
}

final calculatorProvider =
    NotifierProvider<CalculatorController, CalculatorState>(
      CalculatorController.new,
    );
