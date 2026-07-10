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
    id: 'practical',
    label: 'Practical / 實用必需',
    description:
        '日常生活、健康照護、工作學習或故障汰換的必需品。只要能解決真實痛點，就是合理支出。',
  ),
  PurchaseCategory(
    id: 'experience',
    label: 'Experience / 生活體驗',
    description:
        '旅行、社交聚會或特別的生命體驗。在對的時期花錢買回憶是非常有價值的。',
  ),
  PurchaseCategory(
    id: 'reward_self',
    label: 'Reward / 犒賞自己',
    description:
        '犒賞辛勞的計畫性獎勵。確認它符合預算頻率，讓享受的同時不會帶來新的壓力。',
  ),
  PurchaseCategory(
    id: 'impulse',
    label: 'Impulse / 衝動購物',
    description:
        '受促銷、跟風或當下情緒驅使的消費。暫停一下能幫你分清「想要」與「需要」。',
  ),
];

PurchaseCategory purchaseCategoryById(String id) {
  final mappedId = switch (id) {
    'daily' || 'health' || 'work' || 'replace_broken' || 'practical' => 'practical',
    'experience' => 'experience',
    'reward_self' => 'reward_self',
    'impulse' || 'limited_time_hype' || 'luxury' => 'impulse',
    _ => 'impulse',
  };
  return purchaseCategories.firstWhere(
    (category) => category.id == mappedId,
    orElse: () => purchaseCategories.firstWhere(
      (category) => category.id == defaultPurchaseCategoryId,
    ),
  );
}
