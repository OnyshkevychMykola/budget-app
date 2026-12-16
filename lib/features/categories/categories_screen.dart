import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_drawer.dart';
import '../../app/icons.dart';
import '../../app/theme.dart';
import '../../data/db/app_database.dart';
import '../../providers.dart';
import '../home/filter_widgets.dart';

/// Category management (UI-SPEC §3.8): grid per type, archive section, FAB → new.
class CategoriesScreen extends ConsumerStatefulWidget {
  const CategoriesScreen({super.key});

  @override
  ConsumerState<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends ConsumerState<CategoriesScreen> {
  String _type = 'Expense';

  @override
  Widget build(BuildContext context) {
    final repo = ref.watch(categoriesRepoProvider);
    return Scaffold(
      drawer: const AppDrawer(),
      appBar: AppBar(
        title: const Text('Категорії'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(52),
          child: TypeTabs(type: _type, onChanged: (v) => setState(() => _type = v)),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Нова категорія',
        onPressed: () => context.push('/categories/new?type=$_type'),
        child: const Icon(Icons.add, size: 32),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      body: StreamBuilder<List<Category>>(
        stream: repo.watchByType(_type),
        builder: (context, active) => StreamBuilder<List<Category>>(
          stream: repo.watchArchived(_type),
          builder: (context, archived) {
            final arch = archived.data ?? const <Category>[];
            return ListView(
              padding: const EdgeInsets.fromLTRB(12, 16, 12, 96),
              children: [
                _Grid(active.data ?? const []),
                if (arch.isNotEmpty)
                  ExpansionTile(
                    title: Text('Архів (${arch.length})', style: TextStyle(color: AppPalette.of(context).textSecondary)),
                    children: [_Grid(arch)],
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Grid extends StatelessWidget {
  const _Grid(this.items);
  final List<Category> items;

  @override
  Widget build(BuildContext context) => GridView.count(
        crossAxisCount: 4,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        childAspectRatio: 0.85,
        children: [
          for (final c in items)
            InkWell(
              key: Key('cat-${c.uid}'),
              onTap: () => context.push('/categories/${c.uid}/edit'),
              borderRadius: BorderRadius.circular(16),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: Color(c.color),
                  child: Icon(iconFor(c.icon), color: Colors.white, size: 30),
                ),
                const SizedBox(height: 6),
                Text(c.title,
                    maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 15)),
              ]),
            ),
        ],
      );
}
