import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:obr_budget/features/home/filter_widgets.dart';

void main() {
  testWidgets('underline sits under the label only, inside the bar', (t) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(400, 800);
    addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp(
      home: Scaffold(body: TypeTabs(type: 'Expense', onChanged: (_) {})),
    ));
    final line = t.getRect(find.byKey(const Key('type-underline')));
    final label = t.getRect(find.text('ВИТРАТИ'));
    expect(line.left, greaterThanOrEqualTo(label.left - 8));
    expect(line.right, lessThanOrEqualTo(label.right + 8));
    expect(line.left, greaterThan(16));
  });
}
