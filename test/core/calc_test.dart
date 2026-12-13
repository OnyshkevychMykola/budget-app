import 'package:flutter_test/flutter_test.dart';
import 'package:obr_budget/core/money/calc.dart';

void main() {
  test('precedence', () => expect(evalExpression('100+50×2', 'UAH'), 20000));
  test('comma decimals and spaces', () => expect(evalExpression('1 200,5−0,5', 'UAH'), 120000));
  test('percent of left operand', () => expect(evalExpression('200+10%', 'UAH'), 22000));
  test('division rounds once', () => expect(evalExpression('10÷3', 'UAH'), 333));
  test('unary minus', () => expect(evalExpression('-5+10', 'UAH'), 500));
  test('division by zero', () => expect(evalExpression('1÷0', 'UAH'), isNull));
  test('syntax error', () => expect(evalExpression('2++', 'UAH'), isNull));
  test('crypto precision', () => expect(evalExpression('0,000001', 'ct:BTC'), 100));
}
