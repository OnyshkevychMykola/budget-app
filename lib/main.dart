import 'package:cloud_firestore/cloud_firestore.dart' show FirebaseFirestore, Settings;
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'app/router.dart';
import 'core/period/period.dart';
import 'data/repo/reminders_repo.dart';
import 'data/repo/settings_repo.dart';
import 'app/theme.dart';
import 'platform/firebase_auth_service.dart';
import 'platform/firestore_cloud_store.dart';
import 'providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  var firebase = false;
  try {
    // google-services.json configures the default app on Android.
    await Firebase.initializeApp();
    // The app's own database is the offline copy; Firestore keeps no cache.
    FirebaseFirestore.instance.settings = const Settings(persistenceEnabled: false);
    firebase = true;
  } catch (e, st) {
    debugPrint('Firebase unavailable, sync disabled: $e\n$st');
  }
  runApp(ProviderScope(
    overrides: [
      if (firebase) ...[
        authServiceProvider.overrideWithValue(FirebaseAuthService()),
        cloudStoreProvider.overrideWith((ref, household) => FirestoreCloudStore(household)),
      ],
    ],
    child: const ObrBudgetApp(),
  ));
}

class ObrBudgetApp extends StatefulWidget {
  const ObrBudgetApp({super.key, this.initialLocation = '/'});

  /// Start route; tests open a specific screen with it.
  final String initialLocation;

  @override
  State<ObrBudgetApp> createState() => _ObrBudgetAppState();
}

class _ObrBudgetAppState extends State<ObrBudgetApp> with WidgetsBindingObserver {
  late final GoRouter _router = buildRouter(initialLocation: widget.initialLocation);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Throttled to once per 6 h inside the service; failures are silent.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ProviderScope.containerOf(context).read(ratesServiceProvider).refresh();
      _autoAdd();
      _sync();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _autoAdd();
      _sync();
    }
  }

  /// Starts the sync controller (it signs in from the stored session) or syncs now.
  void _sync() {
    if (!mounted) return;
    ProviderScope.containerOf(context).read(syncControllerProvider.notifier).syncNow();
  }

  /// Books due regular payments; failures never reach the UI.
  bool _autoAdding = false;

  Future<void> _autoAdd() async {
    if (!mounted || _autoAdding) return;
    _autoAdding = true;
    final c = ProviderScope.containerOf(context);
    try {
      await autoAddDue(c.read(databaseProvider), c.read(txnRepoProvider),
          today: isoDate(c.read(todayProvider)()),
          onError: (e, st) => debugPrint('auto-add failed: $e\n$st'));
    } catch (e, st) {
      debugPrint('auto-add failed: $e\n$st');
    } finally {
      _autoAdding = false;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer(builder: (context, ref, _) => MaterialApp.router(
      title: 'ObrBudget',
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      themeMode: switch (ref.watch(prefsProvider)?.theme ?? AppTheme.system) {
        AppTheme.light => ThemeMode.light,
        AppTheme.dark => ThemeMode.dark,
        AppTheme.system => ThemeMode.system,
      },
      routerConfig: _router,
      debugShowCheckedModeBanner: false,
      locale: const Locale('uk'),
      supportedLocales: const [Locale('uk')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
    ));
  }
}
