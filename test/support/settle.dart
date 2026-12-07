import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Lets real (non-fake-async) database work finish, then rebuilds.
/// pumpAndSettle alone never sees drift queries complete in widget tests.
Future<void> settleDb(WidgetTester t, {int rounds = 20}) async {
  for (var i = 0; i < rounds; i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await t.pump();
    if (find.byType(CircularProgressIndicator).evaluate().isEmpty && i >= 2) break;
  }
}

/// Unmounts the app and closes [db]. drift's close waits on a stream-cleanup
/// timer that lives in the test's fake clock, so pump before awaiting it.
Future<void> disposeDb(WidgetTester t, Future<void> Function() close) async {
  await t.pumpWidget(const SizedBox());
  final closing = close();
  await t.pump(const Duration(seconds: 1));
  await t.runAsync(() => closing);
}
