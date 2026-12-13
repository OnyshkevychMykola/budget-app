import 'currency.dart';

const _nbsp = ' ';
const _minus = '−';

/// Formats [minor] units of [currencyCode] the uk_UA way:
/// `21 885 ₴`, `1 200,50 $`, `0,00000161 BTC` (NBSP as separators).
/// Whole amounts drop the fraction; fiat fractions keep all decimals,
/// crypto fractions are trimmed of trailing zeros.
String formatMoney(int minor, String currencyCode, {bool showSign = false}) {
  final c = CurrencyRegistry.of(currencyCode);
  final negative = minor < 0;
  final abs = minor.abs();
  final scale = BigInt.from(10).pow(c.decimals);
  final whole = BigInt.from(abs) ~/ scale;
  final frac = BigInt.from(abs) % scale;

  final wholeStr = _groupThousands(whole.toString());
  var body = wholeStr;
  if (frac != BigInt.zero) {
    var fracStr = frac.toString().padLeft(c.decimals, '0');
    if (c.isCrypto) fracStr = fracStr.replaceFirst(RegExp(r'0+$'), '');
    body = '$wholeStr,$fracStr';
  }

  final String sign;
  if (negative) {
    sign = _minus;
  } else if (showSign && minor > 0) {
    sign = '+$_nbsp';
  } else {
    sign = '';
  }
  return '$sign$body$_nbsp${c.symbol}';
}

String _groupThousands(String digits) {
  final out = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) out.write(_nbsp);
    out.write(digits[i]);
  }
  return out.toString();
}

/// Parses user input into minor units. Accepts `,` or `.` as the decimal
/// separator and ignores spaces. Throws [FormatException] on anything else
/// or on more fractional digits than the currency allows.
int parseMoney(String input, String currencyCode) {
  final c = CurrencyRegistry.of(currencyCode);
  final s = input.replaceAll(RegExp(r'[\s  ]'), '').replaceAll(',', '.');
  final m = RegExp(r'^(-?)(\d+)(?:\.(\d*))?$').firstMatch(s);
  if (m == null) throw FormatException('Некоректна сума', input);
  final frac = m.group(3) ?? '';
  if (frac.length > c.decimals) {
    throw FormatException('Забагато знаків після коми', input);
  }
  final digits = m.group(2)! + frac.padRight(c.decimals, '0');
  final value = int.parse(digits);
  return m.group(1) == '-' ? -value : value;
}

/// Amount for an input field: no grouping, `,` decimals, trailing zeros
/// trimmed (`1200,5`). Round-trips through [parseMoney].
String formatPlain(int minor, String currencyCode) {
  final c = CurrencyRegistry.of(currencyCode);
  final sign = minor < 0 ? '-' : '';
  final scale = BigInt.from(10).pow(c.decimals);
  final abs = BigInt.from(minor.abs());
  final whole = abs ~/ scale, frac = abs % scale;
  if (frac == BigInt.zero) return '$sign$whole';
  final f = frac.toString().padLeft(c.decimals, '0').replaceFirst(RegExp(r'0+$'), '');
  return '$sign$whole,$f';
}
