import 'package:desire_value/core/formatting/money_formatter.dart';
import 'package:desire_value/features/calculator/domain/purchase_category.dart';
import 'package:desire_value/features/history/application/history_controller.dart';
import 'package:desire_value/features/history/domain/history_insights.dart';
import 'package:desire_value/features/history/domain/purchase_history_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  String? _selectedCategoryId;

  @override
  Widget build(BuildContext context) {
    final history = ref.watch(historyControllerProvider);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Back to calculator',
          onPressed: () => context.go('/'),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: const Text('History'),
        actions: [
          history.maybeWhen(
            data: (items) => items.isEmpty
                ? const SizedBox.shrink()
                : IconButton(
                    tooltip: 'Clear history',
                    onPressed: () => _confirmClearHistory(context, ref),
                    icon: const Icon(Icons.delete_sweep_rounded),
                  ),
            orElse: () => const SizedBox.shrink(),
          ),
        ],
      ),
      body: SafeArea(
        child: history.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stack) => Center(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Text('History could not be loaded: $error'),
            ),
          ),
          data: (items) {
            if (items.isEmpty) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    'Saved reflections will appear here after you save a purchase or start a cooldown.',
                    textAlign: TextAlign.center,
                  ),
                ),
              );
            }

            final filteredItems = _selectedCategoryId == null
                ? items
                : items
                      .where((item) => item.categoryId == _selectedCategoryId)
                      .toList();
            final insights = buildHistoryInsights(items);

            return ListView.separated(
              padding: const EdgeInsets.all(20),
              itemCount: filteredItems.length + 2,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                if (index == 0) {
                  return _HistoryInsightsPanel(insights: insights);
                }
                if (index == 1) {
                  return _HistoryFilters(
                    selectedCategoryId: _selectedCategoryId,
                    onChanged: (categoryId) {
                      setState(() => _selectedCategoryId = categoryId);
                    },
                  );
                }
                return _HistoryTile(item: filteredItems[index - 2]);
              },
            );
          },
        ),
      ),
    );
  }

  Future<void> _confirmClearHistory(BuildContext context, WidgetRef ref) async {
    final shouldClear = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear history?'),
        content: const Text(
          'This removes all saved reflections from this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );

    if (shouldClear == true) {
      await ref.read(historyControllerProvider.notifier).clear();
      setState(() => _selectedCategoryId = null);
    }
  }
}

class _HistoryInsightsPanel extends StatelessWidget {
  const _HistoryInsightsPanel({required this.insights});

  final HistoryInsights insights;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Your decision snapshot',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _InsightMetric(
                  label: 'Items',
                  value: insights.totalCount.toString(),
                ),
                _InsightMetric(
                  label: 'Reviewed',
                  value: MoneyFormatter.twd(insights.totalPrice),
                ),
                _InsightMetric(
                  label: '${insights.futureValueHorizonLabel} future value',
                  value: MoneyFormatter.twd(insights.futureValueTotal),
                ),
                _InsightMetric(
                  label: 'Bought',
                  value: MoneyFormatter.twd(insights.boughtTotal),
                ),
                _InsightMetric(
                  label: 'Waiting',
                  value: MoneyFormatter.twd(insights.waitingTotal),
                ),
                _InsightMetric(
                  label: 'Skipped',
                  value: MoneyFormatter.twd(insights.skippedTotal),
                ),
              ],
            ),
            if (insights.categoryInsights.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                'Future value is normalized to ${insights.futureValueHorizonLabel} so different saved horizons stay comparable.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              _ConsideredByCategoryChart(
                categories: insights.categoryInsights,
                totalPrice: insights.totalPrice,
                futureValueHorizonLabel: insights.futureValueHorizonLabel,
              ),
              const SizedBox(height: 12),
              Text(
                'Largest category: ${insights.categoryInsights.first.categoryName}',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ConsideredByCategoryChart extends StatelessWidget {
  const _ConsideredByCategoryChart({
    required this.categories,
    required this.totalPrice,
    required this.futureValueHorizonLabel,
  });

  final List<CategoryInsight> categories;
  final double totalPrice;
  final String futureValueHorizonLabel;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final visibleCategories = categories.take(5).toList();

    if (visibleCategories.isEmpty || totalPrice <= 0) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'What you considered',
          style: Theme.of(
            context,
          ).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        const _DecisionLegend(),
        const SizedBox(height: 8),
        for (final category in visibleCategories) ...[
          Builder(
            builder: (context) {
              final share = category.totalPrice / totalPrice;
              return Row(
                children: [
                  Expanded(
                    child: Text(
                      category.categoryName,
                      style: Theme.of(context).textTheme.bodySmall,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${MoneyFormatter.twd(category.totalPrice)} / ${MoneyFormatter.percent(share)}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 4),
          _DecisionStackedBar(
            category: category,
            backgroundColor: colorScheme.surfaceContainerHighest,
            futureValueHorizonLabel: futureValueHorizonLabel,
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}

class _DecisionLegend extends StatelessWidget {
  const _DecisionLegend();

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 6,
      children: const [
        _DecisionLegendItem(decision: 'bought', label: 'Bought'),
        _DecisionLegendItem(decision: 'cooldown', label: 'Waiting'),
        _DecisionLegendItem(decision: 'not_buying', label: 'Skipped'),
      ],
    );
  }
}

class _DecisionLegendItem extends StatelessWidget {
  const _DecisionLegendItem({required this.decision, required this.label});

  final String decision;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: _decisionColor(context, decision),
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 4),
        Text(label, style: Theme.of(context).textTheme.labelSmall),
      ],
    );
  }
}

class _DecisionStackedBar extends StatelessWidget {
  const _DecisionStackedBar({
    required this.category,
    required this.backgroundColor,
    required this.futureValueHorizonLabel,
  });

  final CategoryInsight category;
  final Color backgroundColor;
  final String futureValueHorizonLabel;

  @override
  Widget build(BuildContext context) {
    if (category.totalPrice <= 0) {
      return const SizedBox.shrink();
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final fullWidth = constraints.maxWidth;
        final segments = [
          _DecisionBarSegmentData(
            amount: category.boughtTotal,
            futureValue: category.boughtFutureValueTotal,
            color: _decisionColor(context, 'bought'),
          ),
          _DecisionBarSegmentData(
            amount: category.waitingTotal,
            futureValue: category.waitingFutureValueTotal,
            color: _decisionColor(context, 'cooldown'),
          ),
          _DecisionBarSegmentData(
            amount: category.skippedTotal,
            futureValue: category.skippedFutureValueTotal,
            color: _decisionColor(context, 'not_buying'),
          ),
        ].where((segment) => segment.amount > 0).toList();
        final showSegmentLabels = segments.length > 1;
        final coloredSegments = <Widget>[];
        final segmentLabels = <Widget>[];

        var left = 0.0;
        for (final segment in segments) {
          final width = fullWidth * (segment.amount / category.totalPrice);
          coloredSegments.add(
            Positioned(
              left: left,
              top: 0,
              bottom: 0,
              width: width,
              child: ColoredBox(color: segment.color),
            ),
          );

          if (showSegmentLabels) {
            final preferredLabelWidth = width < 96 ? 96.0 : width;
            final labelWidth = preferredLabelWidth > fullWidth
                ? fullWidth
                : preferredLabelWidth;
            final labelLeft = (left + width / 2 - labelWidth / 2).clamp(
              0.0,
              fullWidth - labelWidth,
            );
            segmentLabels.add(
              Positioned(
                left: labelLeft,
                top: 0,
                bottom: 0,
                width: labelWidth,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Align(
                    alignment: Alignment.center,
                    child: Text(
                      '$futureValueHorizonLabel ${MoneyFormatter.twd(segment.futureValue)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _barLabelStyle(context, onColor: true),
                    ),
                  ),
                ),
              ),
            );
          }

          left += width;
        }

        return ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: SizedBox(
            height: 28,
            width: double.infinity,
            child: Stack(
              children: [
                Positioned.fill(child: ColoredBox(color: backgroundColor)),
                ...coloredSegments,
                ...segmentLabels,
                if (!showSegmentLabels)
                  Positioned.fill(
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Text(
                          '$futureValueHorizonLabel future ${MoneyFormatter.twd(category.futureValueTotal)}',
                          style: _barLabelStyle(
                            context,
                            onColor: segments.isNotEmpty,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

TextStyle? _barLabelStyle(BuildContext context, {required bool onColor}) {
  return Theme.of(context).textTheme.labelSmall?.copyWith(
    color: onColor ? Colors.white : Theme.of(context).colorScheme.onSurface,
    fontSize: 12,
    fontWeight: FontWeight.w900,
    shadows: onColor
        ? const [
            Shadow(
              color: Color(0x80000000),
              offset: Offset(0, 1),
              blurRadius: 2,
            ),
          ]
        : null,
  );
}

class _DecisionBarSegmentData {
  const _DecisionBarSegmentData({
    required this.amount,
    required this.futureValue,
    required this.color,
  });

  final double amount;
  final double futureValue;
  final Color color;
}

class _InsightMetric extends StatelessWidget {
  const _InsightMetric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 112),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: Theme.of(context).colorScheme.outlineVariant,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: Theme.of(context).textTheme.labelSmall),
            const SizedBox(height: 4),
            Text(
              value,
              style: Theme.of(
                context,
              ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
            ),
          ],
        ),
      ),
    );
  }
}

class _HistoryFilters extends StatelessWidget {
  const _HistoryFilters({
    required this.selectedCategoryId,
    required this.onChanged,
  });

  final String? selectedCategoryId;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        ChoiceChip(
          label: const Text('All'),
          selected: selectedCategoryId == null,
          onSelected: (_) => onChanged(null),
        ),
        for (final category in purchaseCategories)
          ChoiceChip(
            label: Text(category.label),
            selected: selectedCategoryId == category.id,
            onSelected: (_) => onChanged(category.id),
          ),
      ],
    );
  }
}

class _HistoryTile extends ConsumerWidget {
  const _HistoryTile({required this.item});

  final PurchaseHistoryItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final title = item.productName.isEmpty
        ? 'Untitled purchase'
        : item.productName;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Delete',
                  onPressed: () => ref
                      .read(historyControllerProvider.notifier)
                      .deleteItem(item.id),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              '${MoneyFormatter.twd(item.price)} could become ${MoneyFormatter.twd(item.futureValue)} '
              'in ${item.horizonLabel}.',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                Chip(label: Text(item.categoryName)),
                if (item.purposeName != null)
                  Chip(label: Text(item.purposeName!)),
                Chip(label: Text(item.presetName)),
                Chip(label: Text(MoneyFormatter.percent(item.annualReturn))),
                Chip(label: Text(item.decisionLabel)),
                if (item.estimateMode == 'historical')
                  const Chip(label: Text('Historical mode')),
                if (item.suggestedActionLabel != null)
                  Chip(label: Text(item.suggestedActionLabel!)),
              ],
            ),
            if (item.decision == 'cooldown') ...[
              const SizedBox(height: 12),
              _CooldownFollowUp(item: item),
            ],
          ],
        ),
      ),
    );
  }
}

class _CooldownFollowUp extends ConsumerWidget {
  const _CooldownFollowUp({required this.item});

  final PurchaseHistoryItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dueText = item.isCooldownDue
        ? 'Ready to decide now.'
        : _cooldownStatusText(item);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          dueText,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: item.isCooldownDue
                ? Theme.of(context).colorScheme.primary
                : Theme.of(context).colorScheme.onSurfaceVariant,
            fontWeight: item.isCooldownDue ? FontWeight.w700 : null,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            FilledButton.tonalIcon(
              onPressed: () async {
                await ref
                    .read(historyControllerProvider.notifier)
                    .updateDecision(
                      id: item.id,
                      decision: 'bought',
                      suggestedActionId: 'bought_after_waiting',
                      suggestedActionLabel: 'Bought after waiting',
                    );
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Saved as Bought. A calmer yes is still a yes.',
                      ),
                    ),
                  );
                }
              },
              icon: const Icon(Icons.check_rounded),
              label: const Text('Mark bought'),
            ),
            OutlinedButton.icon(
              onPressed: () => _markSkipped(context, ref, item),
              icon: const Icon(Icons.pause_circle_filled_rounded),
              label: const Text('Skip'),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _markSkipped(
    BuildContext context,
    WidgetRef ref,
    PurchaseHistoryItem item,
  ) async {
    var selectedCategory = purchaseCategoryById(item.categoryId);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Skip this purchase?'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'If the reason changed, update the category before saving.',
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final category in purchaseCategories)
                    ChoiceChip(
                      label: Text(category.label),
                      selected: selectedCategory.id == category.id,
                      onSelected: (_) {
                        setState(() => selectedCategory = category);
                      },
                    ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Save skipped'),
            ),
          ],
        ),
      ),
    );

    if (confirmed != true) {
      return;
    }

    await ref
        .read(historyControllerProvider.notifier)
        .updateDecision(
          id: item.id,
          decision: 'not_buying',
          categoryId: selectedCategory.id,
          categoryName: selectedCategory.label,
          suggestedActionId: 'skipped_after_waiting',
          suggestedActionLabel: 'Skipped after waiting',
        );

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_skipReflection(selectedCategory))),
      );
    }
  }
}

String _cooldownStatusText(PurchaseHistoryItem item) {
  final endsAt = item.cooldownEndsAt;
  if (endsAt == null) {
    return 'Waiting period saved.';
  }
  final remaining = endsAt.difference(DateTime.now());
  if (remaining.inMinutes <= 0) {
    return 'Ready to decide now.';
  }
  if (remaining.inHours >= 1) {
    return '${remaining.inHours}h left before deciding.';
  }
  return '${remaining.inMinutes}m left before deciding.';
}

String _skipReflection(PurchaseCategory category) {
  if (category.id == 'daily' ||
      category.id == 'health' ||
      category.id == 'work' ||
      category.id == 'replace_broken' ||
      category.id == 'practical') {
    return 'Skipped for now. You can come back if this need becomes clearer.';
  }
  if (category.id == 'experience' || category.id == 'reward_self') {
    return 'Skipped for now. Leaving room for what matters is also a choice.';
  }
  return 'Skipped for now. A calm no keeps the future option open.';
}

Color _decisionColor(BuildContext context, String decision) {
  final colorScheme = Theme.of(context).colorScheme;
  return switch (decision) {
    'bought' => colorScheme.tertiary,
    'cooldown' => colorScheme.primary,
    'not_buying' => colorScheme.secondary,
    _ => colorScheme.surfaceContainerHighest,
  };
}
