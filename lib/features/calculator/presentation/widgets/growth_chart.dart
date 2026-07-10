import 'package:desire_value/features/calculator/domain/future_value_simulation.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

Color growthChartSeriesColor(ColorScheme colorScheme, int index) {
  const fallbackPalette = <Color>[
    Color(0xFF1E6B5C),
    Color(0xFF4069A8),
    Color(0xFFC46A4A),
    Color(0xFF8B6B3F),
    Color(0xFF5F7C44),
    Color(0xFF8A4F74),
  ];

  final palette = <Color>[
    colorScheme.primary,
    colorScheme.secondary,
    colorScheme.tertiary,
    ...fallbackPalette.skip(3),
  ];
  return palette[index % palette.length];
}

class GrowthChart extends StatelessWidget {
  const GrowthChart({
    required this.simulations,
    this.compact = false,
    this.highlightPresetId,
    super.key,
  });

  final List<FutureValueSimulation> simulations;
  final bool compact;
  final String? highlightPresetId;

  @override
  Widget build(BuildContext context) {
    if (simulations.isEmpty) {
      return const SizedBox.shrink();
    }

    final colorScheme = Theme.of(context).colorScheme;
    final maxY = simulations
        .expand((simulation) => simulation.points)
        .map((point) => point.futureValue)
        .reduce((a, b) => a > b ? a : b);
    final maxX = simulations
        .map((simulation) => simulation.points.last.year)
        .reduce((a, b) => a > b ? a : b)
        .toDouble();

    return LineChart(
      LineChartData(
        minX: 0,
        maxX: maxX,
        minY: 0,
        maxY: maxY * 1.1,
        gridData: FlGridData(
          show: !compact,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (value) => FlLine(
            color: colorScheme.outlineVariant.withValues(alpha: 0.45),
            strokeWidth: 1,
          ),
        ),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: !compact,
              reservedSize: 42,
              getTitlesWidget: (value, meta) {
                if (value == 0) {
                  return const SizedBox.shrink();
                }
                return Text(
                  '${(value / 1000).round()}k',
                  style: Theme.of(context).textTheme.labelSmall,
                );
              },
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: !compact,
              interval: 5,
              getTitlesWidget: (value, meta) => Text(
                '${value.toInt()}Y',
                style: Theme.of(context).textTheme.labelSmall,
              ),
            ),
          ),
        ),
        lineBarsData: [
          for (var i = 0; i < simulations.length; i++)
            _buildSeries(
              colorScheme: colorScheme,
              simulation: simulations[i],
              color: growthChartSeriesColor(colorScheme, i),
              isHighlighted:
                  highlightPresetId == null ||
                  simulations[i].preset.id == highlightPresetId,
              showArea: simulations.length == 1,
            ),
        ],
      ),
    );
  }

  LineChartBarData _buildSeries({
    required ColorScheme colorScheme,
    required FutureValueSimulation simulation,
    required Color color,
    required bool isHighlighted,
    required bool showArea,
  }) {
    return LineChartBarData(
      spots: simulation.points
          .map((point) => FlSpot(point.year.toDouble(), point.futureValue))
          .toList(),
      isCurved: true,
      preventCurveOverShooting: true,
      color: color,
      barWidth: compact ? (isHighlighted ? 3.5 : 2.5) : (isHighlighted ? 4 : 3),
      dotData: const FlDotData(show: false),
      belowBarData: BarAreaData(
        show: showArea,
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            color.withValues(alpha: 0.22),
            color.withValues(alpha: 0.02),
          ],
        ),
      ),
    );
  }
}
