import 'package:desire_value/core/formatting/money_formatter.dart';
import 'package:desire_value/features/calculator/application/calculator_controller.dart';
import 'package:desire_value/features/calculator/application/return_profile_controller.dart';
import 'package:desire_value/features/calculator/domain/estimate_mode.dart';
import 'package:desire_value/features/calculator/domain/future_value_calculator.dart';
import 'package:desire_value/features/calculator/domain/future_value_simulation.dart';
import 'package:desire_value/features/calculator/domain/historical_estimate.dart';
import 'package:desire_value/features/calculator/domain/return_profile.dart';
import 'package:desire_value/features/calculator/presentation/widgets/growth_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DetailChartScreen extends ConsumerWidget {
  const DetailChartScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final calculator = ref.watch(calculatorProvider);
    final simulations = calculator.simulations;
    final returnProfiles = ref
        .watch(returnProfilePackageProvider)
        .maybeWhen(data: (package) => package, orElse: () => null);
    final estimates = [
      for (final simulation in simulations)
        _buildDisplayEstimateForSimulation(
          baseline: simulation,
          returnProfiles: returnProfiles,
        ),
    ];
    final primaryEstimate = estimates.isEmpty
        ? null
        : estimates.firstWhere(
            (estimate) =>
                estimate.simulation.preset.id == calculator.selectedPresetId,
            orElse: () => estimates.first,
          );

    return Scaffold(
      appBar: AppBar(title: const Text('Simulation details')),
      body: SafeArea(
        child: primaryEstimate == null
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
                            'Selected return sources',
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Focused source: ${primaryEstimate.simulation.preset.name}. The chart overlays every selected source for the same purchase amount and horizon.',
                          ),
                          const SizedBox(height: 18),
                          SizedBox(
                            height: 260,
                            child: GrowthChart(
                              simulations: [
                                for (final estimate in estimates)
                                  estimate.simulation,
                              ],
                              highlightPresetId:
                                  primaryEstimate.simulation.preset.id,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              for (var i = 0; i < estimates.length; i++)
                                _LegendChip(
                                  label:
                                      '${estimates[i].simulation.preset.name} ${MoneyFormatter.twd(estimates[i].simulation.selectedFutureValue)}',
                                  color: growthChartSeriesColor(
                                    Theme.of(context).colorScheme,
                                    i,
                                  ),
                                  isPrimary:
                                      estimates[i].simulation.preset.id ==
                                      primaryEstimate.simulation.preset.id,
                                ),
                            ],
                          ),
                          if (estimates.any((estimate) => estimate.isHistorical)) ...[
                            const SizedBox(height: 8),
                            Text(
                              'Historical return is a period result, not a smooth path.',
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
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
                          for (var i = 0; i < estimates.length; i++) ...[
                            _EstimateBreakdownBlock(
                              estimate: estimates[i],
                              color: growthChartSeriesColor(
                                Theme.of(context).colorScheme,
                                i,
                              ),
                            ),
                            if (i != estimates.length - 1)
                              const Divider(height: 24),
                          ],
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

DisplayEstimate _buildDisplayEstimateForSimulation({
  required FutureValueSimulation baseline,
  required ReturnProfilePackage? returnProfiles,
}) {
  return const HistoricalEstimateService().build(
    baseline: baseline,
    requestedMode: baseline.preset.isCustom
        ? EstimateMode.custom
        : EstimateMode.historical,
    profile: returnProfiles?.profileForPreset(baseline.preset.id),
  );
}

class _LegendChip extends StatelessWidget {
  const _LegendChip({
    required this.label,
    required this.color,
    required this.isPrimary,
  });

  final String label;
  final Color color;
  final bool isPrimary;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: isPrimary
            ? color.withValues(alpha: 0.12)
            : colorScheme.surfaceContainerHighest.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: isPrimary ? color : color.withValues(alpha: 0.35),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              fontWeight: isPrimary ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _EstimateBreakdownBlock extends StatelessWidget {
  const _EstimateBreakdownBlock({required this.estimate, required this.color});

  final DisplayEstimate estimate;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final simulation = estimate.simulation;
    final summary = estimate.isHistorical
        ? '${simulation.selectedHorizonLabel} historical return ${MoneyFormatter.percent(estimate.selectedTrailingReturn ?? 0)} total / ${MoneyFormatter.percent(estimate.selectedAnnualizedReturn ?? 0)} annualized.'
        : '${MoneyFormatter.percent(simulation.annualReturn)} user-defined annual return.';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 8),
            Text(
              simulation.preset.name,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(summary),
        const SizedBox(height: 12),
        for (final horizon in FutureValueCalculator.horizons)
          _BreakdownRow(
            label: formatHorizonWords(horizon),
            value: MoneyFormatter.twd(simulation.horizonValues[horizon] ?? 0),
          ),
      ],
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
