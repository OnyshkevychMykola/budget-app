import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/bottom_action_bar.dart';
import '../../app/icons.dart';
import '../../app/theme.dart';
import '../../core/money/money_format.dart';
import '../../data/repo/categories_repo.dart';
import '../../providers.dart';
import '../accounts/account_form_screen.dart' show kAccountColors;

/// The account colours plus three more.
const kCategoryColors = [...kAccountColors, 0xFFA98AD8, 0xFF43BEA8, 0xFFFB8A35];

const _inlineIcons = 15;

/// Create / edit a category (UI-SPEC §3.8, §3A «Редагування категорії»).
class CategoryFormScreen extends ConsumerStatefulWidget {
  const CategoryFormScreen({super.key, this.editUid, this.initialType = 'Expense'});
  final String? editUid;
  final String initialType;

  @override
  ConsumerState<CategoryFormScreen> createState() => _CategoryFormScreenState();
}

class _CategoryFormScreenState extends ConsumerState<CategoryFormScreen> {
  final _title = TextEditingController();
  final _limit = TextEditingController();
  late String _type = widget.initialType;
  String _icon = kCategoryIconKeys.first;
  int _color = kCategoryColors.first;
  bool _archived = false;
  int _position = 0;
  bool _tried = false;
  bool _saving = false;
  bool _loaded = false;

  bool get _isEdit => widget.editUid != null;

  @override
  void initState() {
    super.initState();
    if (_isEdit) _load();
  }

  Future<void> _load() async {
    final c = await ref.read(categoriesRepoProvider).byUid(widget.editUid!);
    if (c == null || !mounted) return;
    setState(() {
      _type = c.type;
      _title.text = c.title;
      _icon = c.icon;
      _color = c.color;
      _archived = c.isArchived;
      _position = c.position;
      _limit.text = c.limitAmount == null ? '' : formatPlain(c.limitAmount!, 'UAH');
      _loaded = true;
    });
  }

  @override
  void dispose() {
    _title.dispose();
    _limit.dispose();
    super.dispose();
  }

  void _done() => context.canPop() ? context.pop() : context.go('/categories');

  Future<void> _save() async {
    setState(() => _tried = true);
    if (_saving || _title.text.trim().isEmpty) return;
    int? limit;
    if (_limit.text.trim().isNotEmpty) {
      try {
        limit = parseMoney(_limit.text, 'UAH');
      } on FormatException {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Некоректна сума'), backgroundColor: AppColors.error));
        return;
      }
      if (limit <= 0) limit = null;
    }
    setState(() => _saving = true);
    final draft = CategoryDraft(
        type: _type, title: _title.text.trim(), icon: _icon, color: _color, limitAmount: limit, position: _position);
    final repo = ref.read(categoriesRepoProvider);
    _isEdit ? await repo.update(widget.editUid!, draft) : await repo.create(draft);
    if (mounted) _done();
  }

  Future<void> _toggleArchive() async {
    await ref.read(categoriesRepoProvider).setArchived(widget.editUid!, !_archived);
    if (mounted) _done();
  }

  Future<void> _delete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Видалити категорію? Операції залишаться з її назвою.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('НІ')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('ТАК')),
        ],
      ),
    );
    if (ok != true) return;
    await ref.read(categoriesRepoProvider).remove(widget.editUid!);
    if (mounted) _done();
  }

  Widget _iconTile(String k) => InkWell(
        key: Key('icon-$k'),
        onTap: () => setState(() => _icon = k),
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(6),
          decoration: _icon == k
              ? BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 6, offset: Offset(0, 2))],
                )
              : null,
          child: CircleAvatar(
            radius: 26,
            backgroundColor: Color(_color),
            child: Icon(iconFor(k), color: Colors.white, size: 28),
          ),
        ),
      );

  Future<void> _allIcons() async {
    final k = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => SizedBox(
        height: MediaQuery.of(ctx).size.height * 0.7,
        child: GridView.count(
          crossAxisCount: 5,
          padding: const EdgeInsets.all(12),
          children: [
            for (final k in kCategoryIconKeys)
              IconButton(
                key: Key('all-icon-$k'),
                icon: Icon(iconFor(k), size: 30, color: AppColors.text),
                onPressed: () => Navigator.pop(ctx, k),
              ),
          ],
        ),
      ),
    );
    if (k != null) setState(() => _icon = k);
  }

  @override
  Widget build(BuildContext context) {
    if (_isEdit && !_loaded) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    const label = TextStyle(fontSize: 16, color: AppColors.textSecondary);
    final titleMissing = _tried && _title.text.trim().isEmpty;
    final inline = kCategoryIconKeys.take(_inlineIcons).toList();
    if (!inline.contains(_icon)) inline.add(_icon);

    return Scaffold(
      appBar: AppBar(centerTitle: false, title: Text(_isEdit ? 'Редагувати категорію' : 'Нова категорія')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        children: [
          const Text('Назва категорії', style: label),
          TextField(
            key: const Key('title'),
            controller: _title,
            style: const TextStyle(fontSize: 20),
            decoration: InputDecoration(
              hintText: 'Наприклад, Кафе',
              errorText: titleMissing ? 'Введіть назву категорії' : null,
            ),
            onChanged: (_) => setState(() {}),
          ),
          if (!_isEdit) ...[
            const SizedBox(height: 20),
            const Text('Тип', style: label),
            const SizedBox(height: 8),
            Wrap(spacing: 8, children: [
              ChoiceChip(
                  label: const Text('Витрати'), selected: _type == 'Expense', onSelected: (_) => setState(() => _type = 'Expense')),
              ChoiceChip(
                  label: const Text('Дохід'), selected: _type == 'Income', onSelected: (_) => setState(() => _type = 'Income')),
            ]),
          ],
          const SizedBox(height: 20),
          const Text('Плановані витрати', style: label),
          Row(children: [
            Expanded(
              child: TextField(
                key: const Key('limit'),
                controller: _limit,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                style: const TextStyle(fontSize: 20),
                decoration: const InputDecoration(hintText: 'Без ліміту'),
              ),
            ),
            const SizedBox(width: 12),
            const Text('UAH на місяць', style: label),
          ]),
          const SizedBox(height: 20),
          const Text('Значки', style: label),
          const SizedBox(height: 8),
          Wrap(spacing: 10, runSpacing: 10, children: [
            for (final k in inline) _iconTile(k),
            InkWell(
              key: const Key('all-icons'),
              onTap: _allIcons,
              customBorder: const CircleBorder(),
              child: const Padding(
                padding: EdgeInsets.all(6),
                child: CircleAvatar(
                    radius: 26, backgroundColor: Color(0xFFA4B7B1), child: Text('•••', style: TextStyle(color: Colors.white))),
              ),
            ),
          ]),
          const SizedBox(height: 20),
          const Text('Колір', style: label),
          const SizedBox(height: 8),
          Wrap(spacing: 10, runSpacing: 10, children: [
            for (final (i, c) in kCategoryColors.indexed)
              InkWell(
                key: Key('color-$i'),
                onTap: () => setState(() => _color = c),
                customBorder: const CircleBorder(),
                child: CircleAvatar(
                  radius: 22,
                  backgroundColor: Color(c),
                  child: _color == c ? const Icon(Icons.check, color: Colors.white) : null,
                ),
              ),
          ]),
          if (_isEdit) ...[
            const SizedBox(height: 24),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: _toggleArchive,
                child: Text(_archived ? 'З АРХІВУ' : 'В АРХІВ', style: const TextStyle(fontSize: 18)),
              ),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                style: TextButton.styleFrom(foregroundColor: AppColors.error),
                onPressed: _delete,
                child: const Text('ВИДАЛИТИ', style: TextStyle(fontSize: 18)),
              ),
            ),
          ],
        ],
      ),
      bottomNavigationBar: BottomActionBar(
        child: FilledButton(onPressed: _saving ? null : _save, child: Text(_isEdit ? 'Зберегти' : 'Додати')),
      ),
    );
  }
}
