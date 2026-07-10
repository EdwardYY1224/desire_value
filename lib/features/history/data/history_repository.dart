import 'dart:convert';

import 'package:desire_value/features/history/domain/purchase_history_item.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HistoryRepository {
  HistoryRepository(this._preferences);

  static const _storageKey = 'purchase_history_v1';

  final SharedPreferences _preferences;

  Future<List<PurchaseHistoryItem>> load() async {
    final rawItems = _preferences.getStringList(_storageKey) ?? const [];
    final items = <PurchaseHistoryItem>[];

    for (var index = 0; index < rawItems.length; index++) {
      try {
        final decoded = jsonDecode(rawItems[index]);
        if (decoded is! Map) {
          throw const FormatException('Expected a JSON object.');
        }
        final json = decoded.map(
          (key, value) => MapEntry(key.toString(), value),
        );
        items.add(PurchaseHistoryItem.fromJson(json));
      } on Object catch (error) {
        throw FormatException(
          'Invalid purchase history item at index $index.',
          error,
        );
      }
    }

    return items..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  Future<void> save(List<PurchaseHistoryItem> items) async {
    final encoded = items.map((item) => jsonEncode(item.toJson())).toList();
    await _preferences.setStringList(_storageKey, encoded);
  }
}
