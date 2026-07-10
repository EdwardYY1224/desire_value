import 'package:desire_value/features/calculator/domain/future_value_simulation.dart';
import 'package:desire_value/features/calculator/domain/purchase_category.dart';
import 'package:desire_value/features/calculator/domain/purchase_purpose.dart';

class PurchaseHistoryItem {
  const PurchaseHistoryItem({
    required this.id,
    required this.productName,
    required this.categoryId,
    required this.categoryName,
    this.purposeId,
    this.purposeName,
    required this.price,
    required this.presetName,
    required this.annualReturn,
    required this.horizonMonths,
    required this.futureValue,
    required this.createdAt,
    this.decision = 'saved',
    this.suggestedActionId,
    this.suggestedActionLabel,
    this.estimateMode = 'custom',
    this.historicalReturn,
    this.cooldownHours,
  });

  final String id;
  final String productName;
  final String categoryId;
  final String categoryName;
  final String? purposeId;
  final String? purposeName;
  final double price;
  final String presetName;
  final double annualReturn;
  final int horizonMonths;
  final double futureValue;
  final DateTime createdAt;
  final String decision;
  final String? suggestedActionId;
  final String? suggestedActionLabel;
  final String estimateMode;
  final double? historicalReturn;
  final int? cooldownHours;

  String get horizonLabel => formatHorizonWords(horizonMonths);

  DateTime? get cooldownEndsAt => cooldownHours == null
      ? null
      : createdAt.add(Duration(hours: cooldownHours!));

  bool get isCooldownDue {
    final endsAt = cooldownEndsAt;
    return decision == 'cooldown' &&
        endsAt != null &&
        !DateTime.now().isBefore(endsAt);
  }

  String get decisionLabel {
    switch (decision) {
      case 'bought':
        return 'Bought';
      case 'cooldown':
        return cooldownHours == null ? 'Waiting' : '${cooldownHours}h waiting';
      case 'reviewed':
        return 'Reviewed';
      case 'not_buying':
        return 'Skipped';
      case 'saved':
      default:
        return 'Saved';
    }
  }

  Map<String, Object?> toJson() {
    return {
      'id': id,
      'productName': productName,
      'categoryId': categoryId,
      'categoryName': categoryName,
      'purposeId': purposeId,
      'purposeName': purposeName,
      'price': price,
      'presetName': presetName,
      'annualReturn': annualReturn,
      'horizonMonths': horizonMonths,
      'futureValue': futureValue,
      'createdAt': createdAt.toIso8601String(),
      'decision': decision,
      'suggestedActionId': suggestedActionId,
      'suggestedActionLabel': suggestedActionLabel,
      'estimateMode': estimateMode,
      'historicalReturn': historicalReturn,
      'cooldownHours': cooldownHours,
    };
  }

  PurchaseHistoryItem copyWith({
    String? categoryId,
    String? categoryName,
    String? decision,
    String? suggestedActionId,
    String? suggestedActionLabel,
    int? cooldownHours,
  }) {
    return PurchaseHistoryItem(
      id: id,
      productName: productName,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      purposeId: purposeId,
      purposeName: purposeName,
      price: price,
      presetName: presetName,
      annualReturn: annualReturn,
      horizonMonths: horizonMonths,
      futureValue: futureValue,
      createdAt: createdAt,
      decision: decision ?? this.decision,
      suggestedActionId: suggestedActionId ?? this.suggestedActionId,
      suggestedActionLabel: suggestedActionLabel ?? this.suggestedActionLabel,
      estimateMode: estimateMode,
      historicalReturn: historicalReturn,
      cooldownHours: cooldownHours ?? this.cooldownHours,
    );
  }

  factory PurchaseHistoryItem.fromJson(Map<String, Object?> json) {
    final categoryId =
        json['categoryId'] as String? ?? defaultPurchaseCategoryId;
    final category = purchaseCategoryById(categoryId);
    final purposeId = json['purposeId'] as String?;
    final purpose = purposeId == null ? null : purchasePurposeById(purposeId);

    return PurchaseHistoryItem(
      id: json['id'] as String,
      productName: json['productName'] as String? ?? '',
      categoryId: category.id,
      categoryName: json['categoryName'] as String? ?? category.label,
      purposeId: purpose?.id,
      purposeName: json['purposeName'] as String? ?? purpose?.label,
      price: (json['price'] as num).toDouble(),
      presetName: json['presetName'] as String? ?? 'Unknown',
      annualReturn: (json['annualReturn'] as num).toDouble(),
      horizonMonths: _readHorizonMonths(json),
      futureValue: (json['futureValue'] as num).toDouble(),
      createdAt: DateTime.parse(json['createdAt'] as String),
      decision: json['decision'] as String? ?? _legacyDecision(json),
      suggestedActionId: json['suggestedActionId'] as String?,
      suggestedActionLabel: json['suggestedActionLabel'] as String?,
      estimateMode: json['estimateMode'] as String? ?? 'custom',
      historicalReturn: (json['historicalReturn'] as num?)?.toDouble(),
      cooldownHours: (json['cooldownHours'] as num?)?.toInt(),
    );
  }

  static String _legacyDecision(Map<String, Object?> json) {
    return json['cooldownHours'] == null ? 'saved' : 'cooldown';
  }

  static int _readHorizonMonths(Map<String, Object?> json) {
    final horizonMonths = json['horizonMonths'];
    if (horizonMonths is num) {
      return horizonMonths.toInt();
    }

    final legacyHorizonYears = json['horizonYears'];
    if (legacyHorizonYears is num) {
      return legacyHorizonYears.toInt() * 12;
    }

    throw const FormatException('Missing horizonMonths.');
  }
}
