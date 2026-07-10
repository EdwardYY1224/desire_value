import 'package:intl/intl.dart';

class MoneyFormatter {
  MoneyFormatter._();

  static final NumberFormat _currency = NumberFormat.currency(
    locale: 'zh_TW',
    symbol: '\$',
    decimalDigits: 0,
  );

  static String twd(num value) => _currency.format(value);

  static String percent(num value) => '${(value * 100).toStringAsFixed(1)}%';
}
