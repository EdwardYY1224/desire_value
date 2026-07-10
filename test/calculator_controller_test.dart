import 'package:desire_value/features/calculator/application/calculator_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CalculatorController', () {
    test('selects a single active return source', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(calculatorProvider.notifier);

      expect(container.read(calculatorProvider).selectedPresetId, 'sp500');

      notifier.selectPreset('nasdaq');
      expect(container.read(calculatorProvider).selectedPresetId, 'nasdaq');

      notifier.selectPreset('vt');
      expect(container.read(calculatorProvider).selectedPresetId, 'vt');
    });

    test('builds a simulation for the selected preset and horizon', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(calculatorProvider.notifier);
      notifier.updatePrice('10000');
      notifier.selectPreset('vt');

      final state = container.read(calculatorProvider);
      final simulation = state.simulation;

      expect(simulation, isNotNull);
      expect(simulation!.preset.id, 'vt');
      expect(simulation.selectedHorizonMonths, state.selectedHorizonMonths);
    });
  });
}
