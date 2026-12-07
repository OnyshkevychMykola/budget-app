import 'package:go_router/go_router.dart';

import '../features/accounts/accounts_screen.dart';
import '../features/import/import_screen.dart';

GoRouter buildRouter() => GoRouter(
      initialLocation: '/accounts',
      routes: [
        GoRoute(path: '/accounts', builder: (_, _) => const AccountsScreen()),
        GoRoute(path: '/import', builder: (_, _) => const ImportScreen()),
      ],
    );
