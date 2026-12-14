import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'icons.dart';
import 'theme.dart';

/// Side menu of the top-level screens (UI-SPEC §2, Plan 2 subset).
class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    void go(String path, {bool push = false}) {
      Navigator.of(context).pop();
      push ? context.push(path) : context.go(path);
    }

    Widget item(IconData icon, String title, VoidCallback onTap) => ListTile(
          leading: Icon(icon, color: Colors.white, size: 28),
          title: Text(title, style: const TextStyle(color: Colors.white, fontSize: 18)),
          onTap: onTap,
        );

    return Drawer(
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.primaryDark, Color(0xFF76AF8E)],
          ),
        ),
        child: SafeArea(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(24, 32, 24, 24),
                child: Text('ObrBudget',
                    style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w600)),
              ),
              const Divider(color: Colors.white38, height: 1),
              item(AppIcons.house, 'Головна', () => go('/')),
              item(AppIcons.money, 'Рахунки', () => go('/accounts')),
              item(AppIcons.chartBar, 'Діаграми', () => go('/charts')),
              item(AppIcons.tag, 'Категорії', () => go('/categories')),
              item(AppIcons.repeat, 'Регулярні платежі', () => go('/reminders')),
              item(AppIcons.downloadSimple, 'Імпорт з бекапу', () => go('/import', push: true)),
              item(AppIcons.gear, 'Налаштування', () => go('/settings')),
            ],
          ),
        ),
      ),
    );
  }
}
