import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/icons.dart';
import '../../app/theme.dart';
import '../../core/money/currency.dart';
import '../../core/money/money_format.dart';
import '../../data/repo/accounts_repo.dart';
import '../../data/repo/summary.dart';
import '../../providers.dart';

const kAccountIcons = [
  'money', 'wallet', 'creditCard', 'bank', 'gift', 'piggyBank', 'vault', 'coins', //
  'currencyDollar', 'currencyEur', 'currencyGbp', 'currencyBtc', 'currencyEth', 'deviceMobile',
];
const kAccountColors = [0xFFF4333F, 0xFF6AAE43, 0xFF2F7AD1, 0xFFF0B20C, 0xFFE05C94, 0xFF9BB38C, 0xFF4A94E0];
const kAccountCurrencies = ['UAH', 'USD', 'EUR', 'GBP', 'ct:BTC', 'ct:ETH', 'ct:SOL'];

/// Create / edit an account (UI-SPEC §3.6, §3A «Додати рахунок»).
class AccountFormScreen extends ConsumerStatefulWidget {
  const AccountFormScreen({super.key, this.editUid});
  final String? editUid;

  @override
  ConsumerState<AccountFormScreen> createState() => _AccountFormScreenState();
}

class _AccountFormScreenState extends ConsumerState<AccountFormScreen> {
  final _title = TextEditingController();
  final _opening = TextEditingController();
  final _note = TextEditingController();
  String _icon = 'money';
  int? _color;
  String _currency = 'UAH';
  bool _ignore = false;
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
    final a = (await ref.read(accountsRepoProvider).all()).where((x) => x.uid == widget.editUid).firstOrNull;
    if (a == null || !mounted) return;
    setState(() {
      _title.text = a.title;
      _icon = a.icon;
      _color = a.color;
      _currency = a.currencyCode;
      _ignore = a.ignoreInBalance;
      _archived = a.isArchived;
      _note.text = a.comment ?? '';
      _position = a.position;
      _loaded = true;
    });
  }

  @override
  void dispose() {
    _title.dispose();
    _opening.dispose();
    _note.dispose();
    super.dispose();
  }

  AccountDraft _draft() => AccountDraft(
        title: _title.text.trim(),
        icon: _icon,
        color: _color!,
        currencyCode: _currency,
        ignoreInBalance: _ignore,
        isArchived: _archived,
        comment: _note.text.trim().isEmpty ? null : _note.text.trim(),
        position: _position,
      );

  void _done() => context.canPop() ? context.pop() : context.go('/accounts');

  void _snack(String m) => ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(m), backgroundColor: AppColors.error));

  Future<void> _save() async {
    setState(() => _tried = true);
    if (_saving || _title.text.trim().isEmpty || _color == null) return;
    int opening = 0;
    if (!_isEdit && _opening.text.trim().isNotEmpty) {
      try {
        opening = parseMoney(_opening.text, _currency);
      } on FormatException {
        _snack('Некоректна сума');
        return;
      }
    }
    setState(() => _saving = true);
    final repo = ref.read(accountsRepoProvider);
    _isEdit ? await repo.update(widget.editUid!, _draft()) : await repo.create(_draft(), openingBalance: opening);
    if (mounted) _done();
  }

  Future<void> _toggleArchive() async {
    await ref.read(accountsRepoProvider).setArchived(widget.editUid!, !_archived);
    if (mounted) _done();
  }

  Future<void> _delete() async {
    final summary = await computeSummary(ref.read(databaseProvider));
    if (!mounted) return;
    if ((summary.allBalances[widget.editUid] ?? 0) != 0) {
      _snack('Спочатку обнуліть баланс рахунку');
      return;
    }
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Видалити рахунок?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('НІ')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('ТАК')),
        ],
      ),
    );
    if (ok != true) return;
    await ref.read(accountsRepoProvider).remove(widget.editUid!);
    if (mounted) _done();
  }

  @override
  Widget build(BuildContext context) {
    if (_isEdit && !_loaded) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    const label = TextStyle(fontSize: 16, color: AppColors.textSecondary);
    const hint = TextStyle(fontSize: 15, color: AppColors.error);
    final titleMissing = _tried && _title.text.trim().isEmpty;
    final colorMissing = _tried && _color == null;

    return Scaffold(
      appBar: AppBar(centerTitle: false, title: Text(_isEdit ? 'Редагувати рахунок' : 'Додати рахунок')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        children: [
          if (!_isEdit)
            Row(children: [
              Expanded(
                child: TextField(
                  key: const Key('opening'),
                  controller: _opening,
                  textAlign: TextAlign.center,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                  style: const TextStyle(fontSize: 36),
                  decoration: const InputDecoration(hintText: '0'),
                ),
              ),
              TextButton(
                onPressed: _pickCurrency,
                child: Text(_currency.replaceFirst('ct:', ''),
                    style: const TextStyle(fontSize: 30, color: AppColors.accentText)),
              ),
            ]),
          const SizedBox(height: 16),
          const Text('Назва рахунку', style: label),
          TextField(
            key: const Key('title'),
            controller: _title,
            style: const TextStyle(fontSize: 20),
            decoration: InputDecoration(
              hintText: 'Наприклад, Картка',
              errorText: titleMissing ? 'Введіть назву рахунку' : null,
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 20),
          const Text('Значки', style: label),
          const SizedBox(height: 8),
          Wrap(spacing: 10, runSpacing: 10, children: [
            for (final k in kAccountIcons)
              InkWell(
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
                    backgroundColor: const Color(0xFFA4B7B1),
                    child: Icon(iconFor(k), color: Colors.white, size: 28),
                  ),
                ),
              ),
          ]),
          const SizedBox(height: 20),
          Wrap(spacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
            const Text('Колір', style: label),
            if (colorMissing) const Text('Виберіть колір рахунку', style: hint),
          ]),
          const SizedBox(height: 8),
          Wrap(spacing: 10, runSpacing: 10, children: [
            for (final (i, c) in kAccountColors.indexed)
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
          const SizedBox(height: 12),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Не включати до загального балансу', style: TextStyle(fontSize: 17)),
            value: _ignore,
            onChanged: (v) => setState(() => _ignore = v),
          ),
          TextField(controller: _note, decoration: const InputDecoration(labelText: 'Примітка')),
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
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(48, 8, 48, 16),
          child: FilledButton(onPressed: _saving ? null : _save, child: Text(_isEdit ? 'Зберегти' : 'Додати')),
        ),
      ),
    );
  }

  Future<void> _pickCurrency() async {
    final c = await showDialog<String>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text('Виберіть валюту'),
        children: [
          for (final code in kAccountCurrencies)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(ctx, code),
              child: Text('${code.replaceFirst('ct:', '')}  ${CurrencyRegistry.of(code).symbol}'),
            ),
        ],
      ),
    );
    if (c != null) setState(() => _currency = c);
  }
}

