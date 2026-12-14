import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'app/router.dart';
import 'app/theme.dart';
import 'providers.dart';

void main() {
  runApp(const ProviderScope(child: ObrBudgetApp()));
}

class ObrBudgetApp extends StatefulWidget {
  const ObrBudgetApp({super.key, this.initialLocation = '/'});

  /// Start route; tests open a specific screen with it.
  final String initialLocation;

  @override
  State<ObrBudgetApp> createState() => _ObrBudgetAppState();
}

class _ObrBudgetAppState extends State<ObrBudgetApp> {
  late final GoRouter _router = buildRouter(initialLocation: widget.initialLocation);

  @override
  void initState() {
    super.initState();
    // Throttled to once per 6 h inside the service; failures are silent.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ProviderScope.containerOf(context).read(ratesServiceProvider).refresh();
    });
  }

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
      locale: const Locale('uk'),
      supportedLocales: const [Locale('uk')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
    );
  }
}
