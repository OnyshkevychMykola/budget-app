/// A currency as the app understands it. Amounts are always stored as
/// integers in minor units: `amount / 10^decimals` is the human value.
class Currency {
  const Currency(this.code, this.decimals, this.symbol, {this.isCrypto = false});

  /// Code as stored in data, e.g. `UAH`, `USD`, `ct:BTC`.
  final String code;
  final int decimals;
  final String symbol;
  final bool isCrypto;
}

class CurrencyRegistry {
  CurrencyRegistry._();

  static const _known = <String, Currency>{
    'UAH': Currency('UAH', 2, '₴'),
    'USD': Currency('USD', 2, r'$'),
    'EUR': Currency('EUR', 2, '€'),
    'GBP': Currency('GBP', 2, '£'),
    'ct:BTC': Currency('ct:BTC', 8, 'BTC', isCrypto: true),
    'ct:ETH': Currency('ct:ETH', 8, 'ETH', isCrypto: true),
    'ct:SOL': Currency('ct:SOL', 8, 'SOL', isCrypto: true),
  };

  /// Unknown `ct:*` codes are crypto with 8 decimals; other unknown codes
  /// are fiat with 2.
  static Currency of(String code) =>
      _known[code] ??
      (code.startsWith('ct:') ? Currency(code, 8, code.substring(3), isCrypto: true) : Currency(code, 2, code));
}
