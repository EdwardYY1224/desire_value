import 'dart:math';

import 'package:desire_value/features/calculator/domain/future_value_simulation.dart';
import 'package:desire_value/features/history/domain/purchase_history_item.dart';

class CategoryInsight {
  const CategoryInsight({
    required this.categoryId,
    required this.categoryName,
    required this.count,
    required this.totalPrice,
    required this.futureValueTotal,
    required this.boughtTotal,
    required this.boughtFutureValueTotal,
    required this.waitingTotal,
    required this.waitingFutureValueTotal,
    required this.skippedTotal,
    required this.skippedFutureValueTotal,
  });

  final String categoryId;
  final String categoryName;
  final int count;
  final double totalPrice;
  final double futureValueTotal;
  final double boughtTotal;
  final double boughtFutureValueTotal;
  final double waitingTotal;
  final double waitingFutureValueTotal;
  final double skippedTotal;
  final double skippedFutureValueTotal;
}

class HistoryInsights {
  const HistoryInsights({
    required this.totalCount,
    required this.totalPrice,
    required this.futureValueTotal,
    required this.futureValueHorizonMonths,
    required this.boughtCount,
    required this.boughtTotal,
    required this.cooldownCount,
    required this.waitingTotal,
    required this.notBuyingCount,
    required this.skippedTotal,
    required this.categoryInsights,
  });

  final int totalCount;
  final double totalPrice;
  final double futureValueTotal;
  final int futureValueHorizonMonths;
  final int boughtCount;
  final double boughtTotal;
  final int cooldownCount;
  final double waitingTotal;
  final int notBuyingCount;
  final double skippedTotal;
  final List<CategoryInsight> categoryInsights;

  String get futureValueHorizonLabel =>
      formatHorizonLabel(futureValueHorizonMonths);
}

HistoryInsights buildHistoryInsights(
  List<PurchaseHistoryItem> items, {
  int futureValueHorizonMonths = 36,
}) {
  final categoryTotals = <String, CategoryInsight>{};

  for (final item in items) {
    final current = categoryTotals[item.categoryId];
    final itemFutureValue = _futureValueAtHorizon(
      item,
      futureValueHorizonMonths,
    );
    categoryTotals[item.categoryId] = CategoryInsight(
      categoryId: item.categoryId,
      categoryName: item.categoryName,
      count: (current?.count ?? 0) + 1,
      totalPrice: (current?.totalPrice ?? 0) + item.price,
      futureValueTotal: (current?.futureValueTotal ?? 0) + itemFutureValue,
      boughtTotal:
          (current?.boughtTotal ?? 0) +
          (item.decision == 'bought' ? item.price : 0),
      boughtFutureValueTotal:
          (current?.boughtFutureValueTotal ?? 0) +
          (item.decision == 'bought' ? itemFutureValue : 0),
      waitingTotal:
          (current?.waitingTotal ?? 0) +
          (item.decision == 'cooldown' ? item.price : 0),
      waitingFutureValueTotal:
          (current?.waitingFutureValueTotal ?? 0) +
          (item.decision == 'cooldown' ? itemFutureValue : 0),
      skippedTotal:
          (current?.skippedTotal ?? 0) +
          (item.decision == 'not_buying' ? item.price : 0),
      skippedFutureValueTotal:
          (current?.skippedFutureValueTotal ?? 0) +
          (item.decision == 'not_buying' ? itemFutureValue : 0),
    );
  }

  final categories = categoryTotals.values.toList()
    ..sort((a, b) => b.totalPrice.compareTo(a.totalPrice));

  return HistoryInsights(
    totalCount: items.length,
    totalPrice: items.fold(0, (sum, item) => sum + item.price),
    futureValueTotal: items.fold(
      0,
      (sum, item) =>
          sum + _futureValueAtHorizon(item, futureValueHorizonMonths),
    ),
    futureValueHorizonMonths: futureValueHorizonMonths,
    boughtCount: items.where((item) => item.decision == 'bought').length,
    boughtTotal: items
        .where((item) => item.decision == 'bought')
        .fold(0, (sum, item) => sum + item.price),
    cooldownCount: items.where((item) => item.decision == 'cooldown').length,
    waitingTotal: items
        .where((item) => item.decision == 'cooldown')
        .fold(0, (sum, item) => sum + item.price),
    notBuyingCount: items.where((item) => item.decision == 'not_buying').length,
    skippedTotal: items
        .where((item) => item.decision == 'not_buying')
        .fold(0, (sum, item) => sum + item.price),
    categoryInsights: categories,
  );
}

double _futureValueAtHorizon(PurchaseHistoryItem item, int targetMonths) {
  if (item.price <= 0 || item.futureValue <= 0 || item.horizonMonths <= 0) {
    return item.futureValue;
  }

  final periodMultiple = item.futureValue / item.price;
  if (periodMultiple <= 0) {
    return item.futureValue;
  }

  return item.price * pow(periodMultiple, targetMonths / item.horizonMonths);
}
