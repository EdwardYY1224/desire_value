import 'dart:convert';

class ReturnProfilePackage {
  const ReturnProfilePackage({
    required this.calibratedThrough,
    required this.profiles,
  });

  final String? calibratedThrough;
  final List<ReturnProfile> profiles;

  ReturnProfile? profileForPreset(String presetId) {
    for (final profile in profiles) {
      if (profile.id == presetId) {
        return profile;
      }
    }
    return null;
  }

  factory ReturnProfilePackage.fromJsonString(String raw) {
    final decoded = jsonDecode(raw) as Map<String, Object?>;
    return ReturnProfilePackage.fromJson(decoded);
  }

  factory ReturnProfilePackage.fromJson(Map<String, Object?> json) {
    final rawProfiles = json['profiles'] as List<Object?>? ?? const [];
    return ReturnProfilePackage(
      calibratedThrough: json['calibratedThrough'] as String?,
      profiles: rawProfiles
          .whereType<Map<String, Object?>>()
          .map(ReturnProfile.fromJson)
          .toList(),
    );
  }
}

class ReturnProfile {
  const ReturnProfile({
    required this.id,
    required this.name,
    required this.calibrationStatus,
    required this.metrics,
  });

  final String id;
  final String name;
  final String calibrationStatus;
  final ReturnProfileMetrics? metrics;

  bool get isCalibrated => calibrationStatus == 'calibrated' && metrics != null;

  factory ReturnProfile.fromJson(Map<String, Object?> json) {
    final metricsJson = json['metrics'];
    return ReturnProfile(
      id: json['id'] as String,
      name: json['name'] as String? ?? '',
      calibrationStatus: json['calibrationStatus'] as String? ?? 'unknown',
      metrics: metricsJson is Map<String, Object?>
          ? ReturnProfileMetrics.fromJson(metricsJson)
          : null,
    );
  }
}

class ReturnProfileMetrics {
  const ReturnProfileMetrics({
    required this.startDate,
    required this.endDate,
    required this.maxDrawdown,
    required this.trailingReturns,
    required this.annualizedReturns,
    required this.maxDrawdowns,
  });

  final String startDate;
  final String endDate;
  final double? maxDrawdown;
  final Map<String, double?> trailingReturns;
  final Map<String, double?> annualizedReturns;
  final Map<String, double?> maxDrawdowns;

  double? trailingReturnForLabel(String label) => trailingReturns[label];
  double? annualizedReturnForLabel(String label) => annualizedReturns[label];
  double? maxDrawdownForLabel(String label) =>
      maxDrawdowns[label] ?? maxDrawdown;

  factory ReturnProfileMetrics.fromJson(Map<String, Object?> json) {
    final rawTrailingReturns =
        json['trailingReturns'] as Map<String, Object?>? ?? const {};
    final rawAnnualizedReturns =
        json['annualizedReturns'] as Map<String, Object?>? ?? const {};
    final rawMaxDrawdowns =
        json['maxDrawdowns'] as Map<String, Object?>? ?? const {};
    return ReturnProfileMetrics(
      startDate: json['startDate'] as String? ?? '',
      endDate: json['endDate'] as String? ?? '',
      maxDrawdown: (json['maxDrawdown'] as num?)?.toDouble(),
      trailingReturns: {
        for (final entry in rawTrailingReturns.entries)
          entry.key: (entry.value as num?)?.toDouble(),
      },
      annualizedReturns: {
        for (final entry in rawAnnualizedReturns.entries)
          entry.key: (entry.value as num?)?.toDouble(),
      },
      maxDrawdowns: {
        for (final entry in rawMaxDrawdowns.entries)
          entry.key: (entry.value as num?)?.toDouble(),
      },
    );
  }
}
