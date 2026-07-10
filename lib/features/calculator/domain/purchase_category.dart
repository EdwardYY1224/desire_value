class PurchaseCategory {
  const PurchaseCategory({
    required this.id,
    required this.label,
    required this.description,
  });

  final String id;
  final String label;
  final String description;
}

const defaultPurchaseCategoryId = 'impulse';

const purchaseCategories = [
  PurchaseCategory(
    id: 'daily',
    label: 'Daily need',
    description:
        'A practical item for daily life. If it solves a real need, buying it can be reasonable.',
  ),
  PurchaseCategory(
    id: 'health',
    label: 'Health / wellbeing',
    description:
        'Something for health, sleep, movement, recovery, or basic wellbeing.',
  ),
  PurchaseCategory(
    id: 'work',
    label: 'Work / learning',
    description:
        'A tool or resource that should improve work, learning, or output.',
  ),
  PurchaseCategory(
    id: 'replace_broken',
    label: 'Replace broken item',
    description:
        'A replacement for something that no longer works or is no longer reliable.',
  ),
  PurchaseCategory(
    id: 'experience',
    label: 'Experience / relationship',
    description:
        'A purchase for travel, memories, relationships, or a shared life moment.',
  ),
  PurchaseCategory(
    id: 'reward_self',
    label: 'Reward myself',
    description:
        'A planned reward or morale boost. Check whether it still fits your budget and frequency.',
  ),
  PurchaseCategory(
    id: 'limited_time_hype',
    label: 'Impulse / limited-time hype',
    description:
        'A sale, trend, deadline, or fear of missing out may be shaping the decision.',
  ),
  PurchaseCategory(
    id: 'impulse',
    label: 'Emotional spending',
    description:
        'A mood-driven purchase. A short pause can help you decide with more clarity.',
  ),
  PurchaseCategory(
    id: 'luxury',
    label: 'Luxury upgrade',
    description:
        'An optional upgrade or high-price want. Compare alternatives so the choice stays intentional.',
  ),
];

PurchaseCategory purchaseCategoryById(String id) {
  return purchaseCategories.firstWhere(
    (category) => category.id == id,
    orElse: () => purchaseCategories.firstWhere(
      (category) => category.id == defaultPurchaseCategoryId,
    ),
  );
}
