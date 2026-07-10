import 'package:desire_value/features/calculator/domain/future_value_calculator.dart';
import 'package:desire_value/features/calculator/domain/future_value_simulation.dart';
import 'package:desire_value/features/calculator/domain/investment_preset.dart';
import 'package:desire_value/features/calculator/domain/purchase_category.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CalculatorState {
  const CalculatorState({
    this.productName = '',
    this.priceInput = '',
    this.selectedCategoryId = '',
    this.selectedPresetId = 'sp500',
    this.selectedPresetIds = const ['sp500'],
    this.selectedHorizonMonths = 120,
    this.customAnnualReturnInput = '8',
    this.monthlyContributionInput = '',
    this.inflationRate = 0.02,
  });

  final String productName;
  final String priceInput;
  final String selectedCategoryId;
  final String selectedPresetId;
  final List<String> selectedPresetIds;
  final int selectedHorizonMonths;
  final String customAnnualReturnInput;
  final String monthlyContributionInput;
  final double inflationRate;

  InvestmentPreset get selectedPreset => investmentPresetById(selectedPresetId);

  List<InvestmentPreset> get selectedPresets => selectedPresetIds
      .map(investmentPresetById)
      .toList(growable: false);

  PurchaseCategory get selectedCategory =>
      purchaseCategoryById(selectedCategoryId);

  /// Whether the user has explicitly picked a purchase reason. The app starts
  /// with no reason selected so it never pre-labels a purchase (e.g. as an
  /// impulse buy) before the user has said anything.
  bool get hasSelectedCategory =>
      purchaseCategories.any((category) => category.id == selectedCategoryId);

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

  double annualReturnForPreset(InvestmentPreset preset) {
    return preset.isCustom ? customAnnualReturn : preset.annualReturn;
  }

  double get effectiveAnnualReturn {
    return annualReturnForPreset(selectedPreset);
  }

  bool get hasValidPrice => price > 0;

  bool get hasValidMonthlyContribution => monthlyContribution > 0;

  FutureValueSimulation? simulationForPreset(InvestmentPreset preset) {
    if (!hasValidPrice) {
      return null;
    }
    return const FutureValueCalculator().simulate(
      presentValue: price,
      preset: preset,
      annualReturn: annualReturnForPreset(preset),
      selectedHorizonMonths: selectedHorizonMonths,
      inflationRate: inflationRate,
    );
  }

  FutureValueSimulation? get simulation {
    return simulationForPreset(selectedPreset);
  }

  List<FutureValueSimulation> get simulations {
    if (!hasValidPrice) {
      return const [];
    }
    return selectedPresets
        .map((preset) => simulationForPreset(preset))
        .whereType<FutureValueSimulation>()
        .toList(growable: false);
  }

  CalculatorState copyWith({
    String? productName,
    String? priceInput,
    String? selectedCategoryId,
    String? selectedPresetId,
    List<String>? selectedPresetIds,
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
      selectedPresetIds: selectedPresetIds ?? this.selectedPresetIds,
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
    final nextPresetIds = state.selectedPresetIds.contains(presetId)
        ? state.selectedPresetIds
        : [...state.selectedPresetIds, presetId];
    state = state.copyWith(
      selectedPresetId: presetId,
      selectedPresetIds: nextPresetIds,
    );
  }

  void togglePreset(String presetId) {
    if (state.selectedPresetIds.contains(presetId)) {
      if (state.selectedPresetIds.length == 1) {
        return;
      }

      final nextPresetIds = state.selectedPresetIds
          .where((id) => id != presetId)
          .toList(growable: false);
      final nextPresetId = state.selectedPresetId == presetId
          ? nextPresetIds.last
          : state.selectedPresetId;
      state = state.copyWith(
        selectedPresetId: nextPresetId,
        selectedPresetIds: nextPresetIds,
      );
      return;
    }

    state = state.copyWith(
      selectedPresetId: presetId,
      selectedPresetIds: [...state.selectedPresetIds, presetId],
    );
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
      selectedPresetIds: [presetId],
      selectedHorizonMonths: horizonMonths,
      // An empty saved default means "no preselected reason" — keep the
      // current (unselected) state rather than forcing a category.
      selectedCategoryId: categoryId.isEmpty
          ? state.selectedCategoryId
          : categoryId,
    );
  }
}

final calculatorProvider =
    NotifierProvider<CalculatorController, CalculatorState>(
      CalculatorController.new,
    );
