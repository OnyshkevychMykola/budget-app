import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'app/router.dart';
import 'app/theme.dart';

void main() {
  runApp(const ProviderScope(child: ObrBudgetApp()));
}

class ObrBudgetApp extends StatefulWidget {
  const ObrBudgetApp({super.key});

  @override
  State<ObrBudgetApp> createState() => _ObrBudgetAppState();
}

class _ObrBudgetAppState extends State<ObrBudgetApp> {
  late final GoRouter _router = buildRouter();

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'ObrBudget',
      theme: buildTheme(),
      routerConfig: _router,
      debugShowCheckedModeBanner: false,
    );
  }
}
