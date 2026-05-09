import 'package:intl/intl.dart';

final _currencyFormat = NumberFormat.currency(locale: 'ja_JP', symbol: '¥', decimalDigits: 0);

extension DoubleExtensions on double {
  String toCurrencyString() => _currencyFormat.format(this);
}

extension IntExtensions on int {
  String toCurrencyString() => _currencyFormat.format(this);
}
