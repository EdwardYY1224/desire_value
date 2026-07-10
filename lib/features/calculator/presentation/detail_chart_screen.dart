import 'package:desire_value/core/formatting/money_formatter.dart';
import 'package:desire_value/features/calculator/application/calculator_controller.dart';
import 'package:desire_value/features/calculator/application/return_profile_controller.dart';
import 'package:desire_value/features/calculator/domain/estimate_mode.dart';
import 'package:desire_value/features/calculator/domain/future_value_calculator.dart';
import 'package:desire_value/features/calculator/domain/future_value_simulation.dart';
import 'package:desire_value/features/calculator/domain/historical_estimate.dart';
import 'package:desire_value/features/calculator/presentation/widgets/growth_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DetailChartScreen extends ConsumerWidget {
  const DetailChartScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final calculator = ref.watch(calculatorProvider);
    final baseline = calculator.simulation;
    final returnProfiles = ref
        .watch(returnProfilePackageProvider)
        .maybeWhen(data: (package) => package, orElse: () => null);
    final profile = returnProfiles?.profileForPreset(
      calculator.selectedPresetId,
    );
    final estimate =
        baseline == null ||
            (!calculator.selectedPreset.isCustom && profile == null)
        ? null
        : const HistoricalEstimateService().build(
            baseline: baseline,
            requestedMode: calculator.selectedPreset.isCustom
                ? EstimateMode.custom
                : EstimateMode.historical,
            profile: profile,
          );
    final simulation = estimate?.simulation;

    return Scaffold(
      appBar: AppBar(title: const Text('Simulation details')),
      body: SafeArea(
        child: simulation == null
            ? const Center(child: Text('Enter a price first.'))
            : ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            simulation.preset.name,
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            estimate?.isHistorical == true
                                ? '${simulation.selectedHorizonLabel} historical return ${MoneyFormatter.percent(estimate?.selectedTrailingReturn ?? 0)} total / '
                                      '${MoneyFormatter.percent(estimate?.selectedAnnualizedReturn ?? 0)} annualized. '
                                      '${simulation.preset.description}'
                                : '${MoneyFormatter.percent(simulation.annualReturn)} user-defined annual return. '
                                      '${simulation.preset.description}',
                          ),
                          const SizedBox(height: 18),
                          SizedBox(
                            height: 260,
                            child: GrowthChart(simulation: simulation),
                          ),
                          if (estimate?.isHistorical == true) ...[
                            const SizedBox(height: 8),
                            Text(
                              'Historical return is a period result, not a smooth path.',
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.onSurfaceVariant,
                                  ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Year checkpoints',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 8),
                          for (final horizon in FutureValueCalculator.horizons)
                            _BreakdownRow(
                              label: formatHorizonWords(horizon),
                              value: MoneyFormatter.twd(
                                simulation.horizonValues[horizon] ?? 0,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _BreakdownRow extends StatelessWidget {
  const _BreakdownRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          Text(
            value,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}
