import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:obr_budget/features/home/donut_chart.dart';

void main() {
  testWidgets('shows the total in the centre', (t) async {
    final h = t.ensureSemantics();
    await t.pumpWidget(const MaterialApp(
      home: Scaffold(
        body: DonutChart(segments: [(300, Color(0xFFFB8A35)), (100, Color(0xFFA98AD8))], centerText: '3\u00A0425\u00A0₴'),
      ),
    ));
    expect(find.text('3\u00A0425\u00A0₴'), findsOneWidget);
    expect(find.bySemanticsLabel('3\u00A0425\u00A0₴'), findsWidgets);
    h.dispose();
  });

  testWidgets('renders with no segments', (t) async {
    await t.pumpWidget(const MaterialApp(home: Scaffold(body: DonutChart(segments: [], centerText: '0\u00A0₴'))));
    expect(t.takeException(), isNull);
    expect(find.text('0\u00A0₴'), findsOneWidget);
  });

  testWidgets('a long total stays inside the hole', (t) async {
    await t.pumpWidget(const MaterialApp(
      home: Scaffold(
        body: Center(
          child: DonutChart(segments: [(1, Color(0xFF2F7AD1))], centerText: '1\u00A0074\u00A0115,18\u00A0₴', size: 220),
        ),
      ),
    ));
    final text = t.getRect(find.text('1\u00A0074\u00A0115,18\u00A0₴'));
    final chart = t.getRect(find.byType(DonutChart));
    final hole = chart.width * (1 - 2 * 0.22); // ring is 22% of the diameter on each side
    expect(text.width, lessThanOrEqualTo(hole * 0.9));
  });
}
