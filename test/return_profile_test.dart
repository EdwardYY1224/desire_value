import 'package:desire_value/features/calculator/domain/return_profile.dart';
import 'package:test/test.dart';

void main() {
  group('ReturnProfilePackage', () {
    test('parses calibrated trailing returns', () {
      const raw = '''
{
  "calibratedThrough": "2026-05-15",
  "profiles": [
    {
      "id": "sp500",
      "name": "SPY",
      "calibrationStatus": "calibrated",
      "metrics": {
        "startDate": "2016-01-04",
        "endDate": "2026-05-11",
        "maxDrawdown": -0.34,
        "trailingReturns": {
          "3M": 0.0684,
          "10Y": 2.5801
        },
        "annualizedReturns": {
          "3M": 0.3031,
          "10Y": 0.1361
        },
        "maxDrawdowns": {
          "3M": -0.045,
          "10Y": -0.34
        }
      }
    }
  ]
}
''';

      final package = ReturnProfilePackage.fromJsonString(raw);
      final profile = package.profileForPreset('sp500');

      expect(package.calibratedThrough, '2026-05-15');
      expect(profile?.isCalibrated, isTrue);
      expect(profile?.metrics?.trailingReturnForLabel('3M'), 0.0684);
      expect(profile?.metrics?.annualizedReturnForLabel('3M'), 0.3031);
      expect(profile?.metrics?.maxDrawdownForLabel('3M'), -0.045);
      expect(profile?.metrics?.maxDrawdown, -0.34);
    });
  });
}
