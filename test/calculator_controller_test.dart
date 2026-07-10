import 'package:desire_value/features/calculator/application/calculator_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CalculatorController', () {
    test('toggles selected presets while keeping one active source', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(calculatorProvider.notifier);

      notifier.togglePreset('nasdaq');

      var state = container.read(calculatorProvider);
      expect(state.selectedPresetIds, ['sp500', 'nasdaq']);
      expect(state.selectedPresetId, 'nasdaq');

      notifier.togglePreset('sp500');

      state = container.read(calculatorProvider);
      expect(state.selectedPresetIds, ['nasdaq']);
      expect(state.selectedPresetId, 'nasdaq');

      notifier.togglePreset('nasdaq');

      state = container.read(calculatorProvider);
      expect(state.selectedPresetIds, ['nasdaq']);
      expect(state.selectedPresetId, 'nasdaq');
    });

    test('builds one simulation per selected preset', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(calculatorProvider.notifier);
      notifier.updatePrice('10000');
      notifier.togglePreset('vt');

      final state = container.read(calculatorProvider);
      final simulations = state.simulations;

      expect(simulations.map((simulation) => simulation.preset.id), [
        'sp500',
        'vt',
      ]);
      expect(
        simulations.every(
          (simulation) =>
              simulation.selectedHorizonMonths == state.selectedHorizonMonths,
        ),
        isTrue,
      );
    });
  });
}
