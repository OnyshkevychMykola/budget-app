import 'currency.dart';

/// Rate precision: the rate is fixed to 12 decimal places before use.
final _rateScale = BigInt.from(10).pow(12);

/// Converts [minor] units of [from] into minor units of [to].
/// [rate] is how many units of [to] one unit of [from] is worth.
/// All arithmetic is integer; the result is rounded once, half away
/// from zero.
int convertMinor(int minor, String from, String to, double rate) {
  if (from == to) return minor;
  final fromDec = CurrencyRegistry.of(from).decimals;
  final toDec = CurrencyRegistry.of(to).decimals;

  final rateInt = _rateToScaled(rate);
  // value_to_minor = minor * rate * 10^toDec / 10^fromDec
  final numerator =
      BigInt.from(minor) * rateInt * BigInt.from(10).pow(toDec);
  final denominator = _rateScale * BigInt.from(10).pow(fromDec);
  return _divRoundHalfAway(numerator, denominator).toInt();
}

BigInt _rateToScaled(double rate) {
  // toStringAsFixed avoids binary->decimal drift beyond 12 places.
  final s = rate.toStringAsFixed(12);
  final neg = s.startsWith('-');
  final parts = (neg ? s.substring(1) : s).split('.');
  final v = BigInt.parse(parts[0] + parts[1]);
  return neg ? -v : v;
}

BigInt _divRoundHalfAway(BigInt n, BigInt d) {
  final neg = (n.isNegative) != (d.isNegative);
  final an = n.abs(), ad = d.abs();
  var q = an ~/ ad;
  if ((an % ad) * BigInt.two >= ad) q += BigInt.one;
  return neg ? -q : q;
}

/// Rate from [from] to [to] using rates into [base]. Null when a needed rate
/// is missing or zero.
double? crossRate(String from, String to, Map<String, double> ratesToBase, String base) {
  if (from == to) return 1;
  double? toBase(String c) => c == base ? 1 : ratesToBase[c];
  final f = toBase(from), t = toBase(to);
  if (f == null || t == null || f == 0 || t == 0) return null;
  return f / t;
}
