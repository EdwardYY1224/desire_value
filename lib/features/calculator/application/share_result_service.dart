import 'package:desire_value/core/formatting/money_formatter.dart';
import 'package:desire_value/features/calculator/domain/future_value_simulation.dart';

class ShareResultContent {
  const ShareResultContent({
    required this.title,
    required this.text,
    required this.url,
  });

  final String title;
  final String text;
  final String url;
}

class ShareResultService {
  const ShareResultService();

  static const appUrl = 'https://edwardyy1224.github.io/desire_value/';

  ShareResultContent build({
    required String productName,
    required FutureValueSimulation simulation,
  }) {
    final cleanedProductName = productName.trim();
    final purchaseTarget = cleanedProductName.isEmpty
        ? '\u9019\u7B46 ${_formatCurrency(simulation.presentValue)} '
              '\u7684\u6D88\u8CBB'
        : '${_formatCurrency(simulation.presentValue)}'
              '\u7684$cleanedProductName';
    final sourceLabel = simulation.preset.isCustom
        ? '\u81EA\u8A02\u5831\u916C\u5047\u8A2D'
        : simulation.preset.name;
    final horizonLabel = _formatHorizon(simulation.selectedHorizonMonths);
    final futureValue = _formatCurrency(simulation.selectedFutureValue);

    return ShareResultContent(
      title: 'Desire Value \u5206\u4EAB\u7D50\u679C',
      text:
          '\u6211\u525B\u525B\u5FCD\u4F4F\u6C92\u8CB7$purchaseTarget'
          '\uFF0C\u56E0\u70BA$horizonLabel\u5F8C\u5B83\u5728$sourceLabel'
          '\u53EF\u80FD\u6703\u8B8A\u6210$futureValue\uFF01'
          '\u4F60\u4E5F\u4F86\u6212\u885D\u52D5\u8CFC\u7269\uFF1A$appUrl',
      url: appUrl,
    );
  }

  static String _formatCurrency(num value) {
    return MoneyFormatter.twd(value).replaceFirst(r'$', 'NT');
  }

  static String _formatHorizon(int months) {
    if (months < 12) {
      return '$months\u500B\u6708';
    }

    final years = months ~/ 12;
    return '$years\u5E74';
  }
}
