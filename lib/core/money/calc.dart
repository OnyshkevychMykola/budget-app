import 'currency.dart';

/// Evaluates a calculator expression into [currencyCode] minor units.
/// Supports digits with `,`/`.` decimals, `+ - − × ÷` with the usual
/// precedence, unary minus and `%` (after `a + b%` it means b percent of a,
/// otherwise b/100). Integer arithmetic only; rounded once at the end, half
/// away from zero. Returns null on a syntax error or division by zero.
int? evalExpression(String expr, String currencyCode) {
  final decimals = CurrencyRegistry.of(currencyCode).decimals;
  try {
    final p = _Parser(_tokens(expr), BigInt.from(10).pow(decimals + 6));
    final v = p.expr();
    if (!p.done) return null;
    return _round(v, BigInt.from(10).pow(6)).toInt();
  } on _CalcError {
    return null;
  }
}

class _CalcError implements Exception {}

List<String> _tokens(String s) {
  final out = <String>[];
  final src = s.replaceAll(RegExp(r'[\s\u00A0\u202F]'), '').replaceAll(',', '.').replaceAll('\u2212', '-');
  var i = 0;
  while (i < src.length) {
    final c = src[i];
    if ('0123456789.'.contains(c)) {
      final m = RegExp(r'\d*\.?\d*').matchAsPrefix(src, i)!;
      if (m[0] == '.') throw _CalcError();
      out.add(m[0]!);
      i = m.end;
    } else if ('+-×÷*/%'.contains(c)) {
      out.add(c == '*' ? '×' : (c == '/' ? '÷' : c));
      i++;
    } else {
      throw _CalcError();
    }
  }
  if (out.isEmpty) throw _CalcError();
  return out;
}

BigInt _round(BigInt n, BigInt d) {
  final neg = n.isNegative;
  final a = n.abs();
  var q = a ~/ d;
  if ((a % d) * BigInt.two >= d) q += BigInt.one;
  return neg ? -q : q;
}

class _Parser {
  _Parser(this.t, this.scale);
  final List<String> t;
  final BigInt scale;
  int i = 0;

  bool get done => i == t.length;
  String? get peek => done ? null : t[i];

  BigInt expr() {
    var (v, _) = term();
    while (peek == '+' || peek == '-') {
      final op = t[i++];
      final (r, isPercent) = term();
      final rhs = isPercent ? v * r ~/ scale : r;
      v = op == '+' ? v + rhs : v - rhs;
    }
    return v;
  }

  /// Returns the value and whether it was a bare `n%` (for `a + n%`).
  (BigInt, bool) term() {
    var (v, isPercent) = factor();
    while (peek == '×' || peek == '÷') {
      final op = t[i++];
      final (r, _) = factor();
      if (op == '×') {
        v = v * r ~/ scale;
      } else {
        if (r == BigInt.zero) throw _CalcError();
        v = v * scale ~/ r;
      }
      isPercent = false;
    }
    return (v, isPercent);
  }

  (BigInt, bool) factor() {
    if (peek == '-') {
      i++;
      final (v, p) = factor();
      return (-v, p);
    }
    final tok = peek;
    if (tok == null || !RegExp(r'^\d').hasMatch(tok) && !tok.startsWith('.')) throw _CalcError();
    i++;
    var v = _number(tok);
    if (peek == '%') {
      i++;
      return (v ~/ BigInt.from(100), true);
    }
    return (v, false);
  }

  BigInt _number(String s) {
    final parts = s.split('.');
    final whole = parts[0].isEmpty ? BigInt.zero : BigInt.parse(parts[0]);
    var frac = parts.length > 1 ? parts[1] : '';
    final digits = scale.toString().length - 1;
    if (frac.length > digits) frac = frac.substring(0, digits);
    final fracV = frac.isEmpty ? BigInt.zero : BigInt.parse(frac.padRight(digits, '0'));
    return whole * scale + fracV;
  }
}
