import 'package:flutter_test/flutter_test.dart';
import 'package:obr_budget/core/rates/rate_sources.dart';

void main() {
  test('parseNbu', () {
    expect(parseNbu('[{"r030":840,"cc":"USD","rate":41.5,"txt":"x"},{"cc":"EUR","rate":45}]'),
        {'USD': 41.5, 'EUR': 45.0});
  });
  test('parseNbu malformed', () {
    expect(() => parseNbu('nope'), throwsFormatException);
    expect(() => parseNbu('{"a":1}'), throwsFormatException);
    expect(() => parseNbu('[{"cc":"USD"}]'), throwsFormatException);
  });
  test('parseCoinGecko', () {
    expect(parseCoinGecko('{"bitcoin":{"uah":3485608},"ethereum":{"uah":100000.5},"other":{"uah":1}}'),
        {'ct:BTC': 3485608.0, 'ct:ETH': 100000.5});
  });
  test('parseCoinGecko malformed', () {
    expect(() => parseCoinGecko('[]'), throwsFormatException);
    expect(() => parseCoinGecko('{"bitcoin":{"usd":1}}'), throwsFormatException);
  });
}
