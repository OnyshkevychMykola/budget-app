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
}
