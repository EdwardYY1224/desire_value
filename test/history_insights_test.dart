import 'package:desire_value/features/history/domain/history_insights.dart';
import 'package:desire_value/features/history/domain/purchase_history_item.dart';
import 'package:test/test.dart';

void main() {
  group('buildHistoryInsights', () {
    test('summarizes totals, decisions, and categories', () {
      final items = [
        PurchaseHistoryItem(
          id: '1',
          productName: 'Medicine',
          categoryId: 'health',
          categoryName: '健康',
          price: 1000,
          presetName: 'SPY',
          annualReturn: 0.08,
          horizonMonths: 12,
          futureValue: 1080,
          createdAt: DateTime.utc(2026, 5, 1),
          decision: 'bought',
        ),
        PurchaseHistoryItem(
          id: '2',
          productName: 'Shoes',
          categoryId: 'impulse',
          categoryName: '衝動',
          price: 3000,
          presetName: 'QQQ',
          annualReturn: 0.10,
          horizonMonths: 3,
          futureValue: 3072,
          createdAt: DateTime.utc(2026, 5, 2),
          decision: 'cooldown',
          cooldownHours: 24,
        ),
        PurchaseHistoryItem(
          id: '3',
          productName: 'Bag',
          categoryId: 'impulse',
          categoryName: '衝動',
          price: 2000,
          presetName: 'VT',
          annualReturn: 0.07,
          horizonMonths: 6,
          futureValue: 2068,
          createdAt: DateTime.utc(2026, 5, 3),
          decision: 'not_buying',
        ),
      ];

      final insights = buildHistoryInsights(items);

      expect(insights.totalCount, 3);
      expect(insights.totalPrice, 6000);
      expect(insights.futureValueHorizonMonths, 36);
      expect(insights.futureValueHorizonLabel, '3Y');
      expect(insights.futureValueTotal, closeTo(7691.6888, 0.0001));
      expect(insights.boughtCount, 1);
      expect(insights.boughtTotal, 1000);
      expect(insights.cooldownCount, 1);
      expect(insights.waitingTotal, 3000);
      expect(insights.notBuyingCount, 1);
      expect(insights.skippedTotal, 2000);
      expect(insights.categoryInsights.first.categoryId, 'impulse');
      expect(insights.categoryInsights.first.totalPrice, 5000);
      expect(
        insights.categoryInsights.first.futureValueTotal,
        closeTo(6431.9768, 0.0001),
      );
      expect(insights.categoryInsights.first.waitingTotal, 3000);
      expect(
        insights.categoryInsights.first.waitingFutureValueTotal,
        closeTo(3987.6840, 0.0001),
      );
      expect(insights.categoryInsights.first.skippedTotal, 2000);
      expect(
        insights.categoryInsights.first.skippedFutureValueTotal,
        closeTo(2444.2928, 0.0001),
      );
      expect(insights.categoryInsights.first.boughtTotal, 0);
      expect(insights.categoryInsights.first.boughtFutureValueTotal, 0);
    });
  });
}
