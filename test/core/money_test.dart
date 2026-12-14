import 'package:flutter_test/flutter_test.dart';
import 'package:obr_budget/core/money/convert.dart';
import 'package:obr_budget/core/money/currency.dart';
import 'package:obr_budget/core/money/money_format.dart';

const nb = ' ';

void main() {
  group('CurrencyRegistry', () {
    test('known currencies carry decimals and symbol', () {
      expect(CurrencyRegistry.of('UAH').decimals, 2);
      expect(CurrencyRegistry.of('UAH').symbol, '₴');
      expect(CurrencyRegistry.of('ct:BTC').decimals, 8);
      expect(CurrencyRegistry.of('ct:BTC').isCrypto, isTrue);
      expect(CurrencyRegistry.of('ct:ETH').symbol, 'ETH');
    });
    test('unknown currency falls back to 2 decimals and its code', () {
      final c = CurrencyRegistry.of('PLN');
      expect(c.decimals, 2);
      expect(c.symbol, 'PLN');
      expect(c.isCrypto, isFalse);
    });
    test('unknown ct:* currency is crypto with 8 decimals', () {
      final c = CurrencyRegistry.of('ct:DOGE');
      expect(c.decimals, 8);
      expect(c.symbol, 'DOGE');
      expect(c.isCrypto, isTrue);
      expect(formatMoney(161, 'ct:DOGE'), '0,00000161${nb}DOGE');
    });
  });

  group('formatMoney', () {
    test('whole UAH amount omits kopiykas', () {
      expect(formatMoney(2188500, 'UAH'), '21${nb}885$nb₴');
    });
    test('fractional fiat keeps two decimals', () {
      expect(formatMoney(120050, 'USD'), '1${nb}200,50$nb\$');
    });
    test('crypto shows significant decimals', () {
      expect(formatMoney(161, 'ct:BTC'), '0,00000161${nb}BTC');
    });
    test('negative with sign uses U+2212', () {
      expect(formatMoney(-35000, 'UAH', showSign: true), '−350$nb₴');
    });
    test('positive with sign uses plus and space', () {
      expect(formatMoney(500000, 'UAH', showSign: true), '+${nb}5${nb}000$nb₴');
    });
    test('negative without showSign still shows minus', () {
      expect(formatMoney(-35000, 'UAH'), '−350$nb₴');
    });
  });

  group('parseMoney', () {
    test('comma decimal and spaces', () {
      expect(parseMoney('1 200,5', 'UAH'), 120050);
    });
    test('dot decimal for crypto', () {
      expect(parseMoney('0.00000161', 'ct:BTC'), 161);
    });
    test('too many decimals for currency throws', () {
      expect(() => parseMoney('1,234', 'UAH'), throwsFormatException);
    });
    test('garbage throws', () {
      expect(() => parseMoney('abc', 'UAH'), throwsFormatException);
      expect(() => parseMoney('', 'UAH'), throwsFormatException);
      expect(() => parseMoney('1,2,3', 'UAH'), throwsFormatException);
    });
  });

  group('convertMinor', () {
    test('USD to UAH rounds once to kopiykas', () {
      expect(convertMinor(170334, 'USD', 'UAH', 44.547398431931576), 7587937);
    });
    test('BTC satoshi to UAH', () {
      expect(convertMinor(161, 'ct:BTC', 'UAH', 3485608), 561);
    });
    test('same currency is identity', () {
      expect(convertMinor(100, 'UAH', 'UAH', 1), 100);
    });
    test('negative amounts round half away from zero', () {
      expect(convertMinor(-1, 'UAH', 'USD', 0.5), -1); // -0.005 -> -0.01
      expect(convertMinor(1, 'UAH', 'USD', 0.5), 1);
    });
  });

  group('crossRate', () {
    final r = {'USD': 44.5, 'EUR': 51.9};
    test('to base', () => expect(crossRate('USD', 'UAH', r, 'UAH'), 44.5));
    test('from base', () => expect(crossRate('UAH', 'USD', r, 'UAH'), closeTo(1 / 44.5, 1e-12)));
    test('between two foreign', () => expect(crossRate('EUR', 'USD', r, 'UAH'), closeTo(51.9 / 44.5, 1e-12)));
    test('same currency', () => expect(crossRate('GBP', 'GBP', r, 'UAH'), 1));
    test('missing', () => expect(crossRate('GBP', 'UAH', r, 'UAH'), isNull));
  });

  group('formatPlain (input fields)', () {
    test('whole', () => expect(formatPlain(35000, 'UAH'), '350'));
    test('fraction trimmed, no grouping', () => expect(formatPlain(120050, 'UAH'), '1200,5'));
    test('crypto', () => expect(formatPlain(161, 'ct:BTC'), '0,00000161'));
    test('round-trips through parseMoney', () => expect(parseMoney(formatPlain(123456, 'USD'), 'USD'), 123456));
  });
}
