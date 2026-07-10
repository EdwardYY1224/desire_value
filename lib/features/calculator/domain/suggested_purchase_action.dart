import 'package:desire_value/features/calculator/domain/future_value_simulation.dart';
import 'package:desire_value/features/calculator/domain/purchase_category.dart';

enum SuggestedPurchaseActionType {
  buyNow,
  buyIfRealNeed,
  wait24Hours,
  compareAlternatives,
  skipForNow,
}

class SuggestedPurchaseAction {
  const SuggestedPurchaseAction({
    required this.type,
    required this.label,
    required this.rationale,
  });

  final SuggestedPurchaseActionType type;
  final String label;
  final String rationale;

  String get id {
    switch (type) {
      case SuggestedPurchaseActionType.buyNow:
        return 'buy_now';
      case SuggestedPurchaseActionType.buyIfRealNeed:
        return 'buy_if_real_need';
      case SuggestedPurchaseActionType.wait24Hours:
        return 'wait_24_hours';
      case SuggestedPurchaseActionType.compareAlternatives:
        return 'compare_alternatives';
      case SuggestedPurchaseActionType.skipForNow:
        return 'skip_for_now';
    }
  }
}

class SuggestedPurchaseActionService {
  const SuggestedPurchaseActionService();

  SuggestedPurchaseAction build({
    required PurchaseCategory category,
    required FutureValueSimulation simulation,
  }) {
    final price = simulation.presentValue;
    final futureMultiple = simulation.selectedFutureValue / price;
    final hasMeaningfulOpportunityCost = futureMultiple >= 1.2;
    final isLargePurchase = price >= 10000;
    final isVeryLargePurchase = price >= 30000;

    switch (category.id) {
      case 'replace_broken':
        if (isVeryLargePurchase) {
          return _compareAlternatives(
            'Replacing something broken is legitimate, but this amount deserves a durability and price comparison.',
          );
        }
        return _buyIfRealNeed(
          'A replacement purchase is reasonable when the old item no longer does its job.',
        );
      case 'limited_time_hype':
        if (hasMeaningfulOpportunityCost) {
          return _skipForNow(
            'A deadline or trend is doing a lot of the persuading, so waiting keeps the choice yours.',
          );
        }
        return _wait24Hours(
          'A sale is useful only if the item was already worth buying before the deadline appeared.',
        );
      case 'impulse':
        if (isLargePurchase || hasMeaningfulOpportunityCost) {
          return _skipForNow(
            'The purchase is tied to mood and the tradeoff is meaningful, so giving it space protects the decision.',
          );
        }
        return _wait24Hours(
          'Let the mood pass first; tomorrow can decide whether this still matters.',
        );
      case 'reward_self':
        if (isVeryLargePurchase) {
          return _wait24Hours(
            'A reward can be valid, but this one is large enough to revisit tomorrow.',
          );
        }
        if (isLargePurchase || hasMeaningfulOpportunityCost) {
          return _compareAlternatives(
            'A reward can be valid; compare timing and budget before turning it into a yes.',
          );
        }
        return _buyIfRealNeed(
          'A planned reward can be reasonable when it fits your budget and does not become the default response to stress.',
        );
      default:
        break;
    }

    switch (category.id) {
      case 'daily':
        if (price <= 300 && !hasMeaningfulOpportunityCost) {
          return _buyNow(
            'This is a small daily-use purchase; if it is needed today, buying now is reasonable.',
          );
        }
        if (isLargePurchase || hasMeaningfulOpportunityCost) {
          return _compareAlternatives(
            'This looks practical, but the amount is large enough to compare price, timing, or quantity before buying.',
          );
        }
        return _buyIfRealNeed(
          'Daily-use purchases are reasonable when they solve a real need and fit the current budget.',
        );
      case 'health':
        if (isVeryLargePurchase) {
          return _compareAlternatives(
            'Health can be worth paying for, but a large cost deserves a second quote, plan check, or timing review.',
          );
        }
        return _buyIfRealNeed(
          'If this protects health, sleep, mobility, or recovery, the purchase can be a rational use of money.',
        );
      case 'work':
        if (isLargePurchase || hasMeaningfulOpportunityCost) {
          return _compareAlternatives(
            'If this improves work or learning, compare options and expected use before committing.',
          );
        }
        return _buyIfRealNeed(
          'Work and learning tools are worth buying when they will be used soon and often.',
        );
      case 'experience':
        if (isVeryLargePurchase) {
          return _wait24Hours(
            'The memory may be worth it, but the price is high enough to revisit tomorrow.',
          );
        }
        if (isLargePurchase || hasMeaningfulOpportunityCost) {
          return _compareAlternatives(
            'Check whether this experience still feels worth it after comparing dates, companions, and cheaper versions.',
          );
        }
        return _buyIfRealNeed(
          'Experiences can be good purchases when they are intentional, budgeted, and not just escape spending.',
        );
      case 'luxury':
        if (isLargePurchase || hasMeaningfulOpportunityCost) {
          return _skipForNow(
            'This is optional and the future-value tradeoff is meaningful, so waiting keeps more freedom.',
          );
        }
        return _wait24Hours(
          'Luxury can be enjoyable, but waiting one day helps separate lasting taste from a passing pull.',
        );
      default:
        return _wait24Hours(
          'A one-day pause is enough to see whether this is still a real want after the first spark fades.',
        );
    }
  }

  static SuggestedPurchaseAction _buyIfRealNeed(String rationale) {
    return SuggestedPurchaseAction(
      type: SuggestedPurchaseActionType.buyIfRealNeed,
      label: 'Buy if it solves a real need',
      rationale: rationale,
    );
  }

  static SuggestedPurchaseAction _wait24Hours(String rationale) {
    return SuggestedPurchaseAction(
      type: SuggestedPurchaseActionType.wait24Hours,
      label: 'Wait 24 hours',
      rationale: rationale,
    );
  }

  static SuggestedPurchaseAction _compareAlternatives(String rationale) {
    return SuggestedPurchaseAction(
      type: SuggestedPurchaseActionType.compareAlternatives,
      label: 'Compare alternatives',
      rationale: rationale,
    );
  }

  static SuggestedPurchaseAction _skipForNow(String rationale) {
    return SuggestedPurchaseAction(
      type: SuggestedPurchaseActionType.skipForNow,
      label: 'Skip for now',
      rationale: rationale,
    );
  }

  static SuggestedPurchaseAction _buyNow(String rationale) {
    return SuggestedPurchaseAction(
      type: SuggestedPurchaseActionType.buyNow,
      label: 'Buy now',
      rationale: rationale,
    );
  }
}
