enum EstimateMode { historical, custom, unavailable }

extension EstimateModeLabel on EstimateMode {
  String get id {
    switch (this) {
      case EstimateMode.historical:
        return 'historical';
      case EstimateMode.custom:
        return 'custom';
      case EstimateMode.unavailable:
        return 'unavailable';
    }
  }

  String get label {
    switch (this) {
      case EstimateMode.historical:
        return 'Historical';
      case EstimateMode.custom:
        return 'Custom';
      case EstimateMode.unavailable:
        return 'Unavailable';
    }
  }
}
