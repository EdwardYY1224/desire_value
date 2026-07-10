import 'package:desire_value/features/calculator/domain/future_value_calculator.dart';
import 'package:desire_value/features/calculator/domain/future_value_simulation.dart';
import 'package:desire_value/features/calculator/domain/investment_preset.dart';
import 'package:desire_value/features/calculator/domain/purchase_category.dart';
import 'package:desire_value/features/premium/application/premium_controller.dart';
import 'package:desire_value/features/settings/application/settings_controller.dart';
import 'package:desire_value/features/settings/domain/app_settings.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsControllerProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: SafeArea(
        child: settings.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stack) => Center(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Text('Settings could not be loaded: $error'),
            ),
          ),
          data: (value) => _SettingsForm(settings: value),
        ),
      ),
    );
  }
}

class _SettingsForm extends ConsumerWidget {
  const _SettingsForm({required this.settings});

  final AppSettings settings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(settingsControllerProvider.notifier);
    final premiumState = ref.watch(premiumControllerProvider);
    final isPremium = premiumState.maybeWhen(
      data: (state) => state.isPremium,
      orElse: () => false,
    );

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          'Defaults for new reflections',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 12),
        _SettingsSection(
          title: 'Default answer',
          children: [
            for (final category in purchaseCategories)
              ChoiceChip(
                label: Text(category.label),
                selected: settings.defaultCategoryId == category.id,
                onSelected: (_) => controller.saveSettings(
                  settings.copyWith(defaultCategoryId: category.id),
                ),
              ),
          ],
        ),
        const SizedBox(height: 16),
        _SettingsSection(
          title: 'Default ETF',
          children: [
            for (final preset in investmentPresets)
              ChoiceChip(
                label: Text(preset.name),
                selected: settings.defaultPresetId == preset.id,
                onSelected: (_) => controller.saveSettings(
                  settings.copyWith(defaultPresetId: preset.id),
                ),
              ),
          ],
        ),
        const SizedBox(height: 16),
        _SettingsSection(
          title: 'Default horizon',
          children: [
            for (final horizon in FutureValueCalculator.horizons)
              ChoiceChip(
                label: Text(formatHorizonLabel(horizon)),
                selected: settings.defaultHorizonMonths == horizon,
                onSelected: (_) => controller.saveSettings(
                  settings.copyWith(defaultHorizonMonths: horizon),
                ),
              ),
          ],
        ),
        const SizedBox(height: 16),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Show historical ETF data'),
          subtitle: const Text(
            'Display trailing and annualized return when calibrated data is available.',
          ),
          value: settings.showHistoricalData,
          onChanged: (value) => controller.saveSettings(
            settings.copyWith(showHistoricalData: value),
          ),
        ),
        if (!kReleaseMode) ...[
          const SizedBox(height: 24),
          const Divider(),
          const SizedBox(height: 16),
          Text(
            'Developer Settings',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Unlock Premium (Buy me a coffee)'),
            subtitle: const Text(
              'Manually simulate unlocking the premium features & hiding donation cards.',
            ),
            value: isPremium,
            onChanged: (value) {
              ref.read(premiumControllerProvider.notifier).setPremiumStatus(value);
            },
          ),
        ],
      ],
    );
  }
}

class _SettingsSection extends StatelessWidget {
  const _SettingsSection({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 10),
            Wrap(spacing: 8, runSpacing: 8, children: children),
          ],
        ),
      ),
    );
  }
}
