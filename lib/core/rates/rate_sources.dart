import 'dart:convert';

const nbuUrl = 'https://bank.gov.ua/NBUStatService/v1/statdirectory/exchange?json';
const coinGeckoUrl = 'https://api.coingecko.com/api/v3/simple/price?ids=bitcoin,ethereum,solana&vs_currencies=uah';

/// App currency code -> CoinGecko coin id.
const kCryptoIds = {'ct:BTC': 'bitcoin', 'ct:ETH': 'ethereum', 'ct:SOL': 'solana'};

/// `[{"cc":"USD","rate":41.5,...}]` -> `{'USD': 41.5}`. Throws [FormatException].
Map<String, double> parseNbu(String json) {
  final data = jsonDecode(json);
  if (data is! List) throw const FormatException('NBU: expected a list');
  final out = <String, double>{};
  for (final e in data) {
    if (e is! Map || e['cc'] is! String || e['rate'] is! num) {
      throw const FormatException('NBU: bad entry');
    }
    out[e['cc'] as String] = (e['rate'] as num).toDouble();
  }
  return out;
}

/// `{"bitcoin":{"uah":3485608}}` -> `{'ct:BTC': 3485608.0}`. Throws [FormatException].
Map<String, double> parseCoinGecko(String json) {
  final data = jsonDecode(json);
  if (data is! Map) throw const FormatException('CoinGecko: expected an object');
  final out = <String, double>{};
  for (final e in kCryptoIds.entries) {
    final coin = data[e.value];
    if (coin == null) continue;
    if (coin is! Map || coin['uah'] is! num) throw const FormatException('CoinGecko: bad entry');
    out[e.key] = (coin['uah'] as num).toDouble();
  }
  if (out.isEmpty) throw const FormatException('CoinGecko: no rates');
  return out;
}
