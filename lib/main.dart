import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const ProviderScope(child: ObrBudgetApp()));
}

class ObrBudgetApp extends StatelessWidget {
  const ObrBudgetApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ObrBudget',
      home: Scaffold(appBar: AppBar(title: const Text('ObrBudget'))),
    );
  }
}
