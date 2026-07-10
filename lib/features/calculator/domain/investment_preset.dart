enum InvestmentRiskLevel { medium, mediumHigh, custom }

class InvestmentPreset {
  const InvestmentPreset({
    required this.id,
    required this.name,
    required this.annualReturn,
    required this.riskLevel,
    required this.description,
  });

  final String id;
  final String name;
  final double annualReturn;
  final InvestmentRiskLevel riskLevel;
  final String description;

  bool get isCustom => id == 'custom';

  String get riskLabel {
    switch (riskLevel) {
      case InvestmentRiskLevel.medium:
        return 'Medium';
      case InvestmentRiskLevel.mediumHigh:
        return 'Medium-high';
      case InvestmentRiskLevel.custom:
        return 'Custom';
    }
  }
}

const investmentPresets = [
  InvestmentPreset(
    id: 'sp500',
    name: 'SPY.US',
    annualReturn: 0.08,
    riskLevel: InvestmentRiskLevel.medium,
    description: 'US large-cap ETF using historical trailing returns.',
  ),
  InvestmentPreset(
    id: 'nasdaq',
    name: 'QQQ.US',
    annualReturn: 0.10,
    riskLevel: InvestmentRiskLevel.mediumHigh,
    description: 'US growth ETF using historical trailing returns.',
  ),
  InvestmentPreset(
    id: 'vt',
    name: 'VT.US',
    annualReturn: 0.07,
    riskLevel: InvestmentRiskLevel.medium,
    description: 'Global stock ETF using historical trailing returns.',
  ),
  InvestmentPreset(
    id: 'tw0050',
    name: '0050.TW',
    annualReturn: 0.07,
    riskLevel: InvestmentRiskLevel.medium,
    description: 'Taiwan large-cap ETF using historical trailing returns.',
  ),
  InvestmentPreset(
    id: 'high_dividend',
    name: '0056.TW',
    annualReturn: 0.05,
    riskLevel: InvestmentRiskLevel.medium,
    description: 'Taiwan high-dividend ETF using historical trailing returns.',
  ),
  InvestmentPreset(
    id: 'custom',
    name: 'Custom',
    annualReturn: 0.08,
    riskLevel: InvestmentRiskLevel.custom,
    description: 'User-defined annual return.',
  ),
];

InvestmentPreset investmentPresetById(String id) {
  return investmentPresets.firstWhere(
    (preset) => preset.id == id,
    orElse: () => investmentPresets.first,
  );
}
