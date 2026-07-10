import 'package:desire_value/core/formatting/money_formatter.dart';
import 'package:desire_value/features/calculator/application/calculator_controller.dart';
import 'package:desire_value/features/calculator/application/naval_reflection_service.dart';
import 'package:desire_value/features/calculator/application/return_profile_controller.dart';
import 'package:desire_value/features/calculator/domain/estimate_mode.dart';
import 'package:desire_value/features/calculator/domain/historical_estimate.dart';
import 'package:desire_value/features/history/application/history_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:desire_value/core/notifications/notification_service.dart';
import 'package:go_router/go_router.dart';

class CooldownScreen extends ConsumerWidget {
  const CooldownScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final calculator = ref.watch(calculatorProvider);
    final simulation = calculator.simulation;
    final returnProfiles = ref
        .watch(returnProfilePackageProvider)
        .maybeWhen(data: (package) => package, orElse: () => null);
    final requestedEstimateMode = calculator.selectedPreset.isCustom
        ? EstimateMode.custom
        : EstimateMode.historical;
    final displayEstimate = simulation == null
        ? null
        : const HistoricalEstimateService().build(
            baseline: simulation,
            requestedMode: requestedEstimateMode,
            profile: returnProfiles?.profileForPreset(
              calculator.selectedPresetId,
            ),
          );
    final category = calculator.selectedCategory;
    final reflection = simulation == null
        ? null
        : const NavalReflectionService().buildStyleReflection(
            productName: calculator.productName,
            category: category,
            simulation: displayEstimate?.simulation ?? simulation,
          );
    final isSupportiveCategory = switch (category.id) {
      'daily' || 'health' || 'work' || 'replace_broken' || 'practical' => true,
      _ => false,
    };

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isSupportiveCategory ? 'Review the choice' : 'Give it space',
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isSupportiveCategory
                      ? 'This may be a useful purchase.'
                      : 'You do not have to decide right now.',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  isSupportiveCategory
                      ? 'Use this pause to confirm need, timing, and budget. If it genuinely supports your life, buying it can be the rational choice.'
                      : 'A cooldown is just a quiet promise to revisit the purchase after the first wave of desire has passed.',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                if (simulation != null) ...[
                  const SizedBox(height: 18),
                  _CooldownSummary(
                    productName: calculator.productName,
                    categoryLabel: category.label,
                    price: calculator.price,
                    horizonLabel:
                        displayEstimate?.simulation.selectedHorizonLabel ??
                        simulation.selectedHorizonLabel,
                    futureValue:
                        displayEstimate?.simulation.selectedFutureValue ??
                        simulation.selectedFutureValue,
                  ),
                ],
                if (reflection != null) ...[
                  const SizedBox(height: 12),
                  _BilingualReflectionCard(reflection: reflection),
                ],
                const SizedBox(height: 24),
                if (isSupportiveCategory) ...[
                  _CooldownButton(
                    title: 'Reviewed and bought',
                    subtitle:
                        'You checked the tradeoff and still see a real use.',
                    onPressed: calculator.hasValidPrice
                        ? () => _saveDecision(
                            context,
                            ref,
                            'bought',
                            displayEstimate,
                          )
                        : null,
                  ),
                  const SizedBox(height: 12),
                ],
                _CooldownButton(
                  title: '24-hour pause',
                  subtitle: 'Good for small-to-medium purchases.',
                  onPressed: calculator.hasValidPrice
                      ? () => _saveCooldown(context, ref, 24, displayEstimate)
                      : null,
                ),
                const SizedBox(height: 12),
                _CooldownButton(
                  title: '72-hour reconsideration',
                  subtitle: 'Better for expensive or emotional purchases.',
                  onPressed: calculator.hasValidPrice
                      ? () => _saveCooldown(context, ref, 72, displayEstimate)
                      : null,
                ),
                const SizedBox(height: 12),
                _CooldownButton(
                  title: 'I decided not to buy',
                  subtitle:
                      'Record the decision and keep the future option open.',
                  onPressed: calculator.hasValidPrice
                      ? () => _saveDecision(
                          context,
                          ref,
                          'not_buying',
                          displayEstimate,
                        )
                      : null,
                ),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: () => context.pop(),
                  child: const Text('Continue without cooldown'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _saveCooldown(
    BuildContext context,
    WidgetRef ref,
    int hours,
    DisplayEstimate? displayEstimate,
  ) async {
    // 1. Request notification permissions
    await NotificationService.requestPermissions();

    final calculator = ref.read(calculatorProvider);
    final notificationId = DateTime.now().millisecondsSinceEpoch ~/ 1000;

    // 2. Schedule the timezone-aware cooldown reminder
    await NotificationService.scheduleCooldownReminder(
      id: notificationId,
      productName: calculator.productName,
      price: calculator.price,
      hours: hours,
    );

    // 3. Save cooldown to history
    await ref
        .read(historyControllerProvider.notifier)
        .saveCurrent(
          calculator: calculator,
          displayedSimulation: displayEstimate?.simulation,
          estimateMode: displayEstimate?.mode.id ?? 'assumption',
          historicalReturn: displayEstimate?.selectedTrailingReturn,
          cooldownHours: hours,
          decision: 'cooldown',
        );

    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('$hours-hour cooldown saved.')));
      context.go('/history');
    }
  }

  Future<void> _saveDecision(
    BuildContext context,
    WidgetRef ref,
    String decision,
    DisplayEstimate? displayEstimate,
  ) async {
    await ref
        .read(historyControllerProvider.notifier)
        .saveCurrent(
          calculator: ref.read(calculatorProvider),
          displayedSimulation: displayEstimate?.simulation,
          estimateMode: displayEstimate?.mode.id ?? 'assumption',
          historicalReturn: displayEstimate?.selectedTrailingReturn,
          decision: decision,
        );

    if (context.mounted) {
      final label = decision == 'not_buying'
          ? 'Decision saved.'
          : 'Bought decision saved.';
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(label)));
      context.go('/history');
    }
  }
}

class _CooldownSummary extends StatelessWidget {
  const _CooldownSummary({
    required this.productName,
    required this.categoryLabel,
    required this.price,
    required this.horizonLabel,
    required this.futureValue,
  });

  final String productName;
  final String categoryLabel;
  final double price;
  final String horizonLabel;
  final double futureValue;

  @override
  Widget build(BuildContext context) {
    final title = productName.trim().isEmpty
        ? 'Untitled purchase'
        : productName.trim();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                Chip(label: Text(categoryLabel)),
                Chip(label: Text(MoneyFormatter.twd(price))),
                Chip(
                  label: Text(
                    'Future in $horizonLabel ${MoneyFormatter.twd(futureValue)}',
                  ),
                ),
              ],
            ),
          ],
        ),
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
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: colorScheme.outlineVariant.withValues(alpha: 0.7),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.self_improvement_rounded, color: colorScheme.secondary),
          const SizedBox(width: 10),
          Expanded(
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
          ),
        ],
      ),
    );
  }
}

class _CooldownButton extends StatelessWidget {
  const _CooldownButton({
    required this.title,
    required this.subtitle,
    required this.onPressed,
  });

  final String title;
  final String subtitle;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.all(18),
          alignment: Alignment.centerLeft,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text(subtitle),
          ],
        ),
      ),
    );
  }
}
