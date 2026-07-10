class PurchasePurpose {
  const PurchasePurpose({
    required this.id,
    required this.label,
    required this.description,
  });

  final String id;
  final String label;
  final String description;
}

const defaultPurchasePurposeId = 'essential_need';

const purchasePurposes = [
  PurchasePurpose(
    id: 'essential_need',
    label: 'Essential need',
    description: 'This solves a real need in daily life.',
  ),
  PurchasePurpose(
    id: 'replace_broken',
    label: 'Replace broken item',
    description: 'This replaces something that no longer works.',
  ),
  PurchasePurpose(
    id: 'work_efficiency',
    label: 'Work efficiency',
    description: 'This should improve work, learning, or output.',
  ),
  PurchasePurpose(
    id: 'health_improvement',
    label: 'Health improvement',
    description: 'This supports health, sleep, mobility, or recovery.',
  ),
  PurchasePurpose(
    id: 'reward_self',
    label: 'Reward myself',
    description: 'This is a planned reward or morale boost.',
  ),
  PurchasePurpose(
    id: 'limited_time_hype',
    label: 'Limited-time hype',
    description: 'This is driven by a sale, trend, or deadline.',
  ),
  PurchasePurpose(
    id: 'emotional_spending',
    label: 'Emotional spending',
    description: 'This may be driven by stress, boredom, or mood.',
  ),
];

PurchasePurpose purchasePurposeById(String id) {
  return purchasePurposes.firstWhere(
    (purpose) => purpose.id == id,
    orElse: () => purchasePurposes.firstWhere(
      (purpose) => purpose.id == defaultPurchasePurposeId,
    ),
  );
}
