import 'package:desire_value/core/storage/shared_preferences_provider.dart';
import 'package:desire_value/features/calculator/application/calculator_controller.dart';
import 'package:desire_value/features/calculator/domain/future_value_simulation.dart';
import 'package:desire_value/features/calculator/domain/suggested_purchase_action.dart';
import 'package:desire_value/features/history/data/history_repository.dart';
import 'package:desire_value/features/history/domain/purchase_history_item.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final historyRepositoryProvider = Provider<HistoryRepository>((ref) {
  final preferences = ref.watch(sharedPreferencesProvider).requireValue;
  return HistoryRepository(preferences);
});

class HistoryController extends AsyncNotifier<List<PurchaseHistoryItem>> {
  @override
  Future<List<PurchaseHistoryItem>> build() async {
    final preferences = await ref.watch(sharedPreferencesProvider.future);
    return HistoryRepository(preferences).load();
  }

  Future<void> saveCurrent({
    required CalculatorState calculator,
    FutureValueSimulation? displayedSimulation,
    SuggestedPurchaseAction? suggestedAction,
    String estimateMode = 'custom',
    double? historicalReturn,
    int? cooldownHours,
    String decision = 'saved',
  }) async {
    final simulation = calculator.simulation;
    if (simulation == null) {
      throw StateError('Cannot save a purchase without a valid price.');
    }

    final current = state.value ?? await future;
    final effectiveSimulation = displayedSimulation ?? simulation;
    final action =
        suggestedAction ??
        const SuggestedPurchaseActionService().build(
          category: calculator.selectedCategory,
          simulation: effectiveSimulation,
        );
    final storedReturn = historicalReturn ?? effectiveSimulation.annualReturn;
    final storedEstimateMode = historicalReturn == null
        ? estimateMode
        : 'historical';

    final item = PurchaseHistoryItem(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      productName: calculator.productName.trim(),
      categoryId: calculator.selectedCategory.id,
      categoryName: calculator.selectedCategory.label,
      purposeId: null,
      purposeName: null,
      price: calculator.price,
      presetName: effectiveSimulation.preset.name,
      annualReturn: storedReturn,
      horizonMonths: effectiveSimulation.selectedHorizonMonths,
      futureValue: effectiveSimulation.selectedFutureValue,
      createdAt: DateTime.now(),
      decision: decision,
      suggestedActionId: action.id,
      suggestedActionLabel: action.label,
      estimateMode: storedEstimateMode,
      historicalReturn: historicalReturn,
      cooldownHours: cooldownHours,
    );

    final updated = [item, ...current];
    state = AsyncData(updated);
    await _repository().save(updated);
  }

  Future<void> deleteItem(String id) async {
    final current = state.value ?? await future;
    final updated = current.where((item) => item.id != id).toList();
    state = AsyncData(updated);
    await _repository().save(updated);
  }

  Future<void> updateDecision({
    required String id,
    required String decision,
    String? categoryId,
    String? categoryName,
    String? suggestedActionId,
    String? suggestedActionLabel,
  }) async {
    final current = state.value ?? await future;
    var found = false;
    final updated = current.map((item) {
      if (item.id != id) {
        return item;
      }
      found = true;
      return item.copyWith(
        categoryId: categoryId,
        categoryName: categoryName,
        decision: decision,
        suggestedActionId: suggestedActionId,
        suggestedActionLabel: suggestedActionLabel,
      );
    }).toList();

    if (!found) {
      throw StateError('Cannot update missing history item: $id');
    }

    state = AsyncData(updated);
    await _repository().save(updated);
  }

  Future<void> clear() async {
    state = const AsyncData([]);
    await _repository().save([]);
  }

  HistoryRepository _repository() {
    final preferences = ref.read(sharedPreferencesProvider).requireValue;
    return HistoryRepository(preferences);
  }
}

final historyControllerProvider =
    AsyncNotifierProvider<HistoryController, List<PurchaseHistoryItem>>(
      HistoryController.new,
    );
