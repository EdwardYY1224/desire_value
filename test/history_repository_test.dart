import 'package:desire_value/features/history/data/history_repository.dart';
import 'package:desire_value/features/history/domain/purchase_history_item.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('HistoryRepository', () {
    test('saves and loads purchase history newest first', () async {
      SharedPreferences.setMockInitialValues({});
      final preferences = await SharedPreferences.getInstance();
      final repository = HistoryRepository(preferences);

      final older = PurchaseHistoryItem(
        id: 'older',
        productName: 'Shoes',
        categoryId: 'daily',
        purposeId: 'replace_broken',
        purposeName: 'Replace broken item',
        categoryName: 'Daily need',
        price: 3200,
        presetName: 'SPY',
        annualReturn: 0.08,
        horizonMonths: 120,
        futureValue: 6910,
        createdAt: DateTime.utc(2026, 5, 1),
      );
      final newer = PurchaseHistoryItem(
        id: 'newer',
        productName: 'Headphones',
        categoryId: 'impulse',
        purposeId: 'emotional_spending',
        purposeName: 'Emotional spending',
        categoryName: 'Emotional spending',
        price: 7490,
        presetName: 'QQQ',
        annualReturn: 0.10,
        horizonMonths: 3,
        futureValue: 50391,
        createdAt: DateTime.utc(2026, 5, 2),
        decision: 'cooldown',
        suggestedActionId: 'wait_24_hours',
        suggestedActionLabel: 'Wait 24 hours',
        estimateMode: 'historical',
        historicalReturn: 0.12,
        cooldownHours: 24,
      );

      await repository.save([older, newer]);

      final loaded = await repository.load();

      expect(loaded.map((item) => item.id), ['newer', 'older']);
      expect(loaded.first.cooldownHours, 24);
      expect(loaded.first.decisionLabel, '24h waiting');
      expect(loaded.first.suggestedActionId, 'wait_24_hours');
      expect(loaded.first.suggestedActionLabel, 'Wait 24 hours');
      expect(loaded.first.estimateMode, 'historical');
      expect(loaded.first.historicalReturn, 0.12);
      expect(loaded.first.horizonLabel, '3 months');
      expect(loaded.first.purposeName, 'Emotional spending');
      expect(loaded.first.categoryName, 'Emotional spending');
    });

    test('loads legacy purchase history without a category', () async {
      SharedPreferences.setMockInitialValues({
        'purchase_history_v1': [
          '{"id":"legacy","productName":"Bag","price":12000,'
              '"presetName":"SPY","annualReturn":0.08,"horizonYears":10,'
              '"futureValue":25907,"createdAt":"2026-05-16T00:00:00.000"}',
        ],
      });
      final preferences = await SharedPreferences.getInstance();
      final repository = HistoryRepository(preferences);

      final loaded = await repository.load();

      expect(loaded.single.categoryId, 'impulse');
      expect(loaded.single.purposeId, isNull);
      expect(loaded.single.purposeName, isNull);
      expect(loaded.single.categoryName, 'Emotional spending');
      expect(loaded.single.horizonMonths, 120);
      expect(loaded.single.decision, 'saved');
    });

    test('throws when stored purchase history is malformed', () async {
      SharedPreferences.setMockInitialValues({
        'purchase_history_v1': ['not-json'],
      });
      final preferences = await SharedPreferences.getInstance();
      final repository = HistoryRepository(preferences);

      expect(
        repository.load(),
        throwsA(
          isA<FormatException>().having(
            (error) => error.message,
            'message',
            contains('Invalid purchase history item at index 0'),
          ),
        ),
      );
    });
  });
}
