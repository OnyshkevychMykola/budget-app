import 'package:flutter_test/flutter_test.dart';
import 'package:obr_budget/core/balance/shares.dart';

void main() {
  test('sorted with rounded percents', () {
    expect(sharesOf({'a': 1200, 'b': 650, 'c': 480}).map((s) => (s.categoryUid, s.percent)),
        [('a', 52), ('b', 28), ('c', 21)]);
  });
  test('empty or zero total', () {
    expect(sharesOf({}), isEmpty);
    expect(sharesOf({'a': 0}), isEmpty);
  });
}
