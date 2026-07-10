import 'package:desire_value/core/formatting/money_formatter.dart';
import 'package:desire_value/core/sharing/native_share.dart';
import 'package:desire_value/features/calculator/application/calculator_controller.dart';
import 'package:desire_value/features/calculator/application/emotional_message_service.dart';
import 'package:desire_value/features/calculator/application/naval_reflection_service.dart';
import 'package:desire_value/features/calculator/application/return_profile_controller.dart';
import 'package:desire_value/features/calculator/application/share_result_service.dart';
import 'package:desire_value/features/calculator/domain/estimate_mode.dart';
import 'package:desire_value/features/calculator/domain/future_value_calculator.dart';
import 'package:desire_value/features/calculator/domain/future_value_simulation.dart';
import 'package:desire_value/features/calculator/domain/historical_estimate.dart';
import 'package:desire_value/features/calculator/domain/investment_preset.dart';
import 'package:desire_value/features/calculator/domain/purchase_category.dart';
import 'package:desire_value/features/calculator/domain/return_profile.dart';
import 'package:desire_value/features/calculator/domain/suggested_purchase_action.dart';
import 'package:desire_value/features/calculator/presentation/widgets/growth_chart.dart';
import 'package:desire_value/features/history/application/history_controller.dart';
import 'package:desire_value/features/settings/application/settings_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class CalculatorScreen extends ConsumerStatefulWidget {
  const CalculatorScreen({super.key});

  @override
  ConsumerState<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends ConsumerState<CalculatorScreen> {
  bool _appliedSettings = false;

  @override
  Widget build(BuildContext context) {
    final calculator = ref.watch(calculatorProvider);
    final simulations = calculator.simulations;
    final returnProfiles = ref
        .watch(returnProfilePackageProvider)
        .maybeWhen(data: (package) => package, orElse: () => null);
    final settings = ref
        .watch(settingsControllerProvider)
        .maybeWhen(data: (settings) => settings, orElse: () => null);
    final messageService = const EmotionalMessageService();
    final navalReflectionService = const NavalReflectionService();
    final actionService = const SuggestedPurchaseActionService();
    final displayEstimates = {
      for (final simulation in simulations)
        simulation.preset.id: _buildDisplayEstimateForSimulation(
          baseline: simulation,
          returnProfiles: returnProfiles,
        ),
    };
    final activeReturnProfile = returnProfiles?.profileForPreset(
      calculator.selectedPresetId,
    );
    final primarySimulation = calculator.simulation;
    final displayEstimate = displayEstimates[calculator.selectedPresetId];
    final displaySimulation = displayEstimate?.simulation;
    final comparisonSimulations = [
      for (final presetId in calculator.selectedPresetIds)
        if (displayEstimates[presetId] != null)
          displayEstimates[presetId]!.simulation,
    ];

    if (!_appliedSettings && settings != null && settings.hasValidDefaults) {
      _appliedSettings = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) {
          return;
        }
        ref
            .read(calculatorProvider.notifier)
            .applyDefaults(
              presetId: settings.defaultPresetId,
              horizonMonths: settings.defaultHorizonMonths,
              categoryId: settings.defaultCategoryId,
            );
      });
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Desire Value'),
        actions: [
          IconButton(
            tooltip: 'Settings',
            onPressed: () => context.push('/settings'),
            icon: const Icon(Icons.tune_rounded),
          ),
          IconButton(
            tooltip: 'History',
            onPressed: () => context.push('/history'),
            icon: const Icon(Icons.history_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            Text(
              'Before you buy, see its future value.',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
                height: 1.15,
              ),
            ),
            const SizedBox(height: 18),
            _InputPanel(calculator: calculator),
            const SizedBox(height: 16),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 240),
              child: displaySimulation == null || displayEstimate == null
                  ? const _EmptyResult()
                  : _ResultPanel(
                      productName: calculator.productName,
                      baselineSimulation: primarySimulation!,
                      comparisonSimulations: comparisonSimulations,
                      displayEstimate: displayEstimate,
                      suggestedAction: calculator.hasSelectedCategory
                          ? actionService.build(
                              category: calculator.selectedCategory,
                              simulation: displaySimulation,
                            )
                          : null,
                      primaryMessage: messageService.buildPrimaryMessage(
                        productName: calculator.productName,
                        simulation: displaySimulation,
                      ),
                      supportMessage: calculator.hasSelectedCategory
                          ? messageService.buildSupportMessage(
                              productName: calculator.productName,
                              category: calculator.selectedCategory,
                              simulation: displaySimulation,
                            )
                          : null,
                      navalReflection: navalReflectionService
                          .buildResultShortline(
                            productName: calculator.productName,
                            category: calculator.selectedCategory,
                            simulation: displaySimulation,
                          ),
                      returnProfile: activeReturnProfile,
                      showHistoricalData: settings?.showHistoricalData ?? true,
                    ),
            ),
            const SizedBox(height: 16),
            _MonthlyCompoundCard(
              calculator: calculator,
              returnProfile: activeReturnProfile,
            ),
            if (returnProfiles?.calibratedThrough != null) ...[
              const SizedBox(height: 24),
              Center(
                child: Text(
                  'Historical presets calibrated through: ${returnProfiles!.calibratedThrough}\n歷史數據最後更新：${returnProfiles.calibratedThrough}',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _InputPanel extends ConsumerWidget {
  const _InputPanel({required this.calculator});

  final CalculatorState calculator;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(calculatorProvider.notifier);
    final selectedCategory =
        calculator.hasSelectedCategory ? calculator.selectedCategory : null;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              decoration: const InputDecoration(
                labelText: 'What are you thinking about buying?',
                hintText: 'AirPods Pro, new shoes, weekend trip',
              ),
              textInputAction: TextInputAction.next,
              onChanged: controller.updateProductName,
            ),
            const SizedBox(height: 12),
            const _SectionLabel(title: 'Why are you buying this?'),
            const SizedBox(height: 8),
            _ReasonChoices(
              selectedCategoryId: calculator.selectedCategoryId,
              onSelected: controller.selectCategory,
            ),
            const SizedBox(height: 10),
            _CategoryNote(category: selectedCategory),
            const SizedBox(height: 12),
            TextField(
              decoration: const InputDecoration(
                labelText: 'Price',
                prefixText: '\$ ',
                hintText: '7490',
              ),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
              ],
              onChanged: controller.updatePrice,
            ),
            const SizedBox(height: 16),
            const _SectionLabel(title: 'Investment return source'),
            const SizedBox(height: 8),
            Text(
              'Select one or more sources to compare on the chart.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final preset in investmentPresets)
                  FilterChip(
                    label: Text(preset.name),
                    selected: calculator.selectedPresetIds.contains(preset.id),
                    onSelected: (_) => controller.togglePreset(preset.id),
                  ),
              ],
            ),
            if (calculator.selectedPresets.any((preset) => preset.isCustom)) ...[
              const SizedBox(height: 12),
              _CustomReturnInput(
                value: calculator.customAnnualReturnInput,
                onChanged: controller.updateCustomAnnualReturn,
              ),
            ],
            const SizedBox(height: 16),
            const _SectionLabel(title: 'Time horizon'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                for (final horizon in FutureValueCalculator.horizons)
                  ChoiceChip(
                    label: Text(formatHorizonLabel(horizon)),
                    selected: calculator.selectedHorizonMonths == horizon,
                    onSelected: (_) => controller.selectHorizon(horizon),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(title, style: Theme.of(context).textTheme.labelLarge);
  }
}

class _ReasonChoices extends StatelessWidget {
  const _ReasonChoices({
    required this.selectedCategoryId,
    required this.onSelected,
  });

  final String selectedCategoryId;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final category in purchaseCategories)
          ChoiceChip(
            avatar: Icon(_categoryIcon(category.id), size: 18),
            label: Text(category.label),
            selected: selectedCategoryId == category.id,
            onSelected: (_) => onSelected(category.id),
          ),
      ],
    );
  }
}

class _CustomReturnInput extends ConsumerStatefulWidget {
  const _CustomReturnInput({required this.value, required this.onChanged});

  final String value;
  final ValueChanged<String> onChanged;

  @override
  ConsumerState<_CustomReturnInput> createState() => _CustomReturnInputState();
}

class _CustomReturnInputState extends ConsumerState<_CustomReturnInput> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.value);
  }

  @override
  void didUpdateWidget(covariant _CustomReturnInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_controller.text != widget.value) {
      _controller.value = TextEditingValue(
        text: widget.value,
        selection: TextSelection.collapsed(offset: widget.value.length),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _controller,
          decoration: const InputDecoration(
            labelText: 'Expected annual return',
            suffixText: '%',
          ),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
          ],
          onChanged: widget.onChanged,
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: const [
            _ReturnQuickChip(label: 'Conservative 4%', value: '4'),
            _ReturnQuickChip(label: 'Market-like 8%', value: '8'),
            _ReturnQuickChip(label: 'Aggressive 12%', value: '12'),
          ],
        ),
      ],
    );
  }
}

class _ReturnQuickChip extends ConsumerWidget {
  const _ReturnQuickChip({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(
      calculatorProvider.select((state) => state.customAnnualReturnInput),
    );
    final controller = ref.read(calculatorProvider.notifier);

    return ChoiceChip(
      label: Text(label),
      selected: current.trim() == value,
      onSelected: (_) => controller.updateCustomAnnualReturn(value),
    );
  }
}

class _CategoryNote extends StatelessWidget {
  const _CategoryNote({required this.category});

  /// When null, no reason has been selected yet and a neutral prompt is shown
  /// instead of any category-specific framing.
  final PurchaseCategory? category;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final category = this.category;
    final icon = category == null
        ? Icons.help_outline_rounded
        : _categoryIcon(category.id);
    final text = category == null
        ? '選一個最貼近的購買動機，下面就會給出對應的建議。/ Pick the closest reason to get a tailored suggestion.'
        : category.description;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: colorScheme.primary.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: colorScheme.primary.withValues(alpha: 0.16)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: colorScheme.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyResult extends StatelessWidget {
  const _EmptyResult();

  @override
  Widget build(BuildContext context) {
    return Card(
      key: const ValueKey('empty-result'),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.auto_graph_rounded,
              color: Theme.of(context).colorScheme.primary,
              size: 34,
            ),
            const SizedBox(height: 14),
            Text(
              'Type a price to see what this money could become.',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(
              'No account, no setup. Just one pause before the purchase.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}

class _MonthlyCompoundCard extends ConsumerWidget {
  const _MonthlyCompoundCard({
    required this.calculator,
    required this.returnProfile,
  });

  final CalculatorState calculator;
  final ReturnProfile? returnProfile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final monthlyContribution = calculator.monthlyContribution;
    final horizonMonths = calculator.selectedHorizonMonths;
    final horizonLabel = formatHorizonLabel(horizonMonths);
    final annualReturn = _compoundAnnualReturn(
      calculator: calculator,
      returnProfile: returnProfile,
      horizonLabel: horizonLabel,
    );
    final sourceLabel = calculator.selectedPreset.isCustom
        ? 'Custom annual return'
        : annualReturn.fromHistorical
        ? '${calculator.selectedPreset.name} historical annualized return'
        : '${calculator.selectedPreset.name} assumption';
    final futureValue = const FutureValueCalculator()
        .monthlyContributionFutureValue(
          monthlyContribution: monthlyContribution,
          annualReturn: annualReturn.value,
          months: horizonMonths,
        );
    final totalContributed = monthlyContribution * horizonMonths;
    final growth = futureValue - totalContributed;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        leading: Icon(
          Icons.savings_rounded,
          color: Theme.of(context).colorScheme.primary,
        ),
        title: Text(
          'Monthly compound calculator',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
        ),
        subtitle: Text(
          'What if you invested this monthly instead?',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        children: [
            Text(
              'Use the same ETF and horizon to estimate a monthly investing habit.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              decoration: const InputDecoration(
                labelText: 'Monthly investment',
                prefixText: '\$ ',
                hintText: '5000',
              ),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
              ],
              onChanged: ref
                  .read(calculatorProvider.notifier)
                  .updateMonthlyContribution,
            ),
            const SizedBox(height: 12),
            if (monthlyContribution <= 0)
              Text(
                'Enter a monthly amount to see the $horizonLabel estimate.',
                style: Theme.of(context).textTheme.bodyMedium,
              )
            else ...[
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  Chip(label: Text(calculator.selectedPreset.name)),
                  Chip(label: Text(horizonLabel)),
                  Chip(label: Text(MoneyFormatter.percent(annualReturn.value))),
                ],
              ),
              const SizedBox(height: 10),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  MoneyFormatter.twd(futureValue),
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '$horizonLabel estimate from ${MoneyFormatter.twd(monthlyContribution)} per month.',
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Text(
                'Contributed ${MoneyFormatter.twd(totalContributed)} / growth ${MoneyFormatter.twd(growth)}. $sourceLabel.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
    );
  }
}

class _CompoundAnnualReturn {
  const _CompoundAnnualReturn({
    required this.value,
    required this.fromHistorical,
  });

  final double value;
  final bool fromHistorical;
}

_CompoundAnnualReturn _compoundAnnualReturn({
  required CalculatorState calculator,
  required ReturnProfile? returnProfile,
  required String horizonLabel,
}) {
  if (calculator.selectedPreset.isCustom) {
    return _CompoundAnnualReturn(
      value: calculator.customAnnualReturn,
      fromHistorical: false,
    );
  }

  final historicalReturn = returnProfile?.metrics?.annualizedReturnForLabel(
    horizonLabel,
  );
  if (returnProfile?.isCalibrated == true && historicalReturn != null) {
    return _CompoundAnnualReturn(value: historicalReturn, fromHistorical: true);
  }

  return _CompoundAnnualReturn(
    value: calculator.selectedPreset.annualReturn,
    fromHistorical: false,
  );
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

class _ResultPanel extends ConsumerWidget {
  const _ResultPanel({
    required this.productName,
    required this.baselineSimulation,
    required this.comparisonSimulations,
    required this.displayEstimate,
    required this.suggestedAction,
    required this.primaryMessage,
    required this.supportMessage,
    required this.navalReflection,
    required this.returnProfile,
    required this.showHistoricalData,
  });

  final String productName;
  final FutureValueSimulation baselineSimulation;
  final List<FutureValueSimulation> comparisonSimulations;
  final DisplayEstimate displayEstimate;
  final SuggestedPurchaseAction? suggestedAction;
  final String primaryMessage;
  final String? supportMessage;
  final NavalReflection navalReflection;
  final ReturnProfile? returnProfile;
  final bool showHistoricalData;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final calculator = ref.watch(calculatorProvider);
    final history = ref.read(historyControllerProvider.notifier);
    final hasCategory = calculator.hasSelectedCategory;
    final category = calculator.selectedCategory;
    final cooldownLabel = _cooldownLabel(category.id);
    final simulation = displayEstimate.simulation;
    final shareService = const ShareResultService();
    final conclusion =
        'If you invest this instead, it could become ${MoneyFormatter.twd(simulation.selectedFutureValue)} '
        'in ${simulation.selectedHorizonWords} with ${simulation.preset.name}.';

    return Card(
      key: const ValueKey('result-panel'),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              conclusion,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
                height: 1.25,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (hasCategory)
                  Chip(
                    avatar: Icon(_categoryIcon(category.id), size: 18),
                    label: Text(category.label),
                  ),
                Chip(label: Text(simulation.selectedHorizonLabel)),
                Chip(
                  label: Text(
                    displayEstimate.isHistorical
                        ? '${simulation.preset.name} · Historical'
                        : '${simulation.preset.name} · Your assumption',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                MoneyFormatter.twd(simulation.selectedFutureValue),
                style: Theme.of(context).textTheme.displaySmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              displayEstimate.isHistorical
                  ? '${simulation.selectedHorizonLabel} ${simulation.preset.name} historical return '
                        '${MoneyFormatter.percent(displayEstimate.selectedTrailingReturn ?? 0)} '
                        '(annualized ${MoneyFormatter.percent(displayEstimate.selectedAnnualizedReturn ?? 0)})'
                  : '${simulation.selectedHorizonWords} with Custom '
                        'at ${MoneyFormatter.percent(baselineSimulation.annualReturn)} user-defined annual return',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            if (displayEstimate.isHistorical ||
                displayEstimate.historicalUnavailable) ...[
              const SizedBox(height: 8),
              _EstimateModeNote(estimate: displayEstimate),
            ],
            const SizedBox(height: 18),
            SizedBox(
              height: 140,
              child: GrowthChart(
                simulations: comparisonSimulations,
                compact: true,
                highlightPresetId: simulation.preset.id,
              ),
            ),
            if (comparisonSimulations.length > 1) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (var i = 0; i < comparisonSimulations.length; i++)
                    _ComparisonChip(
                      simulation: comparisonSimulations[i],
                      color: growthChartSeriesColor(
                        Theme.of(context).colorScheme,
                        i,
                      ),
                      isPrimary:
                          comparisonSimulations[i].preset.id ==
                          simulation.preset.id,
                    ),
                ],
              ),
            ],
            if (displayEstimate.isHistorical) ...[
              const SizedBox(height: 8),
              Text(
                'Adjusted-price data through ${displayEstimate.sourceEndDate}. Historical return is a period result, not a smooth path.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            const SizedBox(height: 16),
            Text(
              primaryMessage,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                height: 1.25,
              ),
            ),
            if (supportMessage != null) ...[
              const SizedBox(height: 8),
              Text(
                supportMessage!,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
            const SizedBox(height: 14),
            if (suggestedAction != null)
              _SuggestedActionCard(action: suggestedAction!)
            else
              const _PickReasonPrompt(),
            const SizedBox(height: 12),
            _BilingualReflectionCard(reflection: navalReflection),
            const SizedBox(height: 16),
            if (!hasCategory) ...[
              Text(
                '選一個購買動機後即可記錄決定。/ Pick a reason above to save a decision.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 10),
            ],
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.icon(
                  onPressed: hasCategory
                      ? () async {
                          await history.saveCurrent(
                            calculator: calculator,
                            displayedSimulation: simulation,
                            suggestedAction: suggestedAction,
                            estimateMode: displayEstimate.mode.id,
                            historicalReturn:
                                displayEstimate.selectedTrailingReturn,
                            decision: 'bought',
                          );
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Bought decision saved.'),
                              ),
                            );
                          }
                        }
                      : null,
                  icon: const Icon(Icons.shopping_bag_rounded),
                  label: const Text('Bought'),
                ),
                OutlinedButton.icon(
                  onPressed: hasCategory
                      ? () => context.push('/cooldown')
                      : null,
                  icon: const Icon(Icons.hourglass_bottom_rounded),
                  label: Text(cooldownLabel),
                ),
                OutlinedButton.icon(
                  onPressed: hasCategory
                      ? () async {
                          await history.saveCurrent(
                            calculator: calculator,
                            displayedSimulation: simulation,
                            suggestedAction: suggestedAction,
                            estimateMode: displayEstimate.mode.id,
                            historicalReturn:
                                displayEstimate.selectedTrailingReturn,
                            decision: 'not_buying',
                          );
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Skipped decision saved.'),
                              ),
                            );
                          }
                        }
                      : null,
                  icon: const Icon(Icons.do_not_disturb_on_rounded),
                  label: const Text('Skip'),
                ),
                OutlinedButton.icon(
                  onPressed: () async {
                    final shareContent = shareService.build(
                      productName: productName,
                      simulation: simulation,
                    );
                    final shared = await shareText(
                      title: shareContent.title,
                      text: shareContent.text,
                      url: shareContent.url,
                    );
                    if (!shared) {
                      await Clipboard.setData(
                        ClipboardData(text: shareContent.text),
                      );
                    }
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            shared
                                ? 'Share sheet opened.'
                                : 'Share text copied to clipboard.',
                          ),
                        ),
                      );
                    }
                  },
                  icon: const Icon(Icons.ios_share_rounded),
                  label: const Text('Share'),
                ),
                TextButton.icon(
                  onPressed: () => context.push('/details'),
                  icon: const Icon(Icons.show_chart_rounded),
                  label: const Text('Details'),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              displayEstimate.isHistorical
                  ? 'Actual historical return, not financial advice. Past returns are not guaranteed.'
                  : 'Custom estimate, not financial advice. Returns are not guaranteed.',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ComparisonChip extends StatelessWidget {
  const _ComparisonChip({
    required this.simulation,
    required this.color,
    required this.isPrimary,
  });

  final FutureValueSimulation simulation;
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
            '${simulation.preset.name} ${MoneyFormatter.twd(simulation.selectedFutureValue)}',
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              fontWeight: isPrimary ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _SuggestedActionCard extends StatelessWidget {
  const _SuggestedActionCard({required this.action});

  final SuggestedPurchaseAction action;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(_suggestedActionIcon(action.type), color: colorScheme.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  action.label,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: colorScheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  action.rationale,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    height: 1.3,
                    color: colorScheme.onPrimaryContainer,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PickReasonPrompt extends StatelessWidget {
  const _PickReasonPrompt();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.help_outline_rounded, color: colorScheme.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              '選一個購買動機，就會出現對應的行動建議。/ Pick a reason above to get a suggested action.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                height: 1.3,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BilingualReflectionCard extends StatelessWidget {
  const _BilingualReflectionCard({required this.reflection});

  final NavalReflection reflection;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(left: 14, top: 4, bottom: 4),
      decoration: BoxDecoration(
        border: Border(
          left: BorderSide(
            color: colorScheme.secondary.withValues(alpha: 0.5),
            width: 3.5,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            reflection.chinese,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              height: 1.35,
              color: colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            reflection.english,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              height: 1.3,
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _EstimateModeNote extends StatelessWidget {
  const _EstimateModeNote({required this.estimate});

  final DisplayEstimate estimate;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final text = estimate.isHistorical
        ? 'Historical mode: headline value uses actual ${estimate.simulation.preset.name} trailing return through ${estimate.sourceEndDate}. This is not a forecast.'
        : 'Historical return is unavailable for this ETF/horizon. Choose another ETF/horizon or use Custom annual return.';

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            estimate.isHistorical
                ? Icons.history_edu_rounded
                : Icons.info_outline_rounded,
            size: 16,
            color: colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                height: 1.3,
                color: colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

IconData _categoryIcon(String categoryId) {
  switch (categoryId) {
    case 'practical':
      return Icons.shopping_basket_rounded;
    case 'experience':
      return Icons.local_activity_rounded;
    case 'reward_self':
      return Icons.card_giftcard_rounded;
    case 'impulse':
    default:
      return Icons.bolt_rounded;
  }
}

String _cooldownLabel(String categoryId) {
  switch (categoryId) {
    case 'practical':
      return 'Review later';
    case 'experience':
    case 'reward_self':
      return 'Think it over';
    case 'impulse':
    default:
      return 'Wait';
  }
}

IconData _suggestedActionIcon(SuggestedPurchaseActionType type) {
  switch (type) {
    case SuggestedPurchaseActionType.buyNow:
      return Icons.check_circle_rounded;
    case SuggestedPurchaseActionType.buyIfRealNeed:
      return Icons.task_alt_rounded;
    case SuggestedPurchaseActionType.wait24Hours:
      return Icons.schedule_rounded;
    case SuggestedPurchaseActionType.compareAlternatives:
      return Icons.manage_search_rounded;
    case SuggestedPurchaseActionType.skipForNow:
      return Icons.pause_circle_filled_rounded;
  }
}
