import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/icons.dart';
import '../../app/bottom_action_bar.dart';
import '../../app/theme.dart';
import '../../core/money/currency.dart';
import '../../core/money/money_format.dart';
import '../../core/period/labels.dart';
import '../../core/period/period.dart';
import '../../data/ai/ai_entry.dart';
import '../../data/db/app_database.dart';
import '../../data/repo/txn_repo.dart';
import '../../providers.dart';
import '../home/filter_widgets.dart';

/// Add / edit a transaction (UI-SPEC §3.3, §3A «Форма транзакції»).
class TxnFormScreen extends ConsumerStatefulWidget {
  const TxnFormScreen({super.key, this.editUid, this.initialType = 'Expense', this.accountUid, this.prefill});
  final String? editUid;

  /// From «Швидке введення»: fields the assistant filled in.
  final TxnPrefill? prefill;
  final String initialType;
  final String? accountUid;

  @override
  ConsumerState<TxnFormScreen> createState() => _TxnFormScreenState();
}

class _TxnFormScreenState extends ConsumerState<TxnFormScreen> {
  final _amount = TextEditingController();
  final _comment = TextEditingController();
  late String _type = widget.initialType;
  String? _accountUid;
  String? _currency;
  String? _categoryUid;
  late String _date;
  bool _saving = false;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _date = isoDate(ref.read(todayProvider)());
    _accountUid = widget.accountUid;
    _amount.addListener(() => setState(() {}));
    final p = widget.prefill;
    if (p != null) {
      _currency = p.currencyCode;
      _categoryUid = p.categoryUid;
      if (p.date != null) _date = p.date!;
      if (p.comment != null) _comment.text = p.comment!;
      if (p.amount != null) _amount.text = formatPlain(p.amount!, p.currencyCode ?? _prefillCurrency(p));
    }
    if (widget.editUid != null) {
      _load(widget.editUid!);
    } else if (_accountUid == null) {
      _defaultAccount();
    }
  }

  /// The currency the assistant's amount was read in when it named none.
  String _prefillCurrency(TxnPrefill p) =>
      ref.read(balancesProvider).value?.allAccounts.where((a) => a.uid == p.accountUid).firstOrNull?.currencyCode ??
      'UAH';

  /// Like the old app: preselect the account of the latest transaction.
  Future<void> _defaultAccount() async {
    final uid = await ref.read(txnRepoProvider).lastUsedAccountUid();
    if (uid != null && mounted && _accountUid == null) setState(() => _accountUid = uid);
  }

  Future<void> _load(String uid) async {
    final t = await ref.read(txnRepoProvider).byUid(uid);
    if (t == null || !mounted) return;
    setState(() {
      _type = t.type;
      _accountUid = t.accountUid;
      _currency = t.realCurrencyCode ?? t.accountCurrencyCode;
      _amount.text = formatPlain(t.amountInRealCurrency ?? t.amountInAccountCurrency, _currency!);
      _categoryUid = t.categoryUid;
      _date = t.date;
      _comment.text = t.comment;
      _loaded = true;
    });
  }

  @override
  void dispose() {
    _amount.dispose();
    _comment.dispose();
    super.dispose();
  }

  bool get _isEdit => widget.editUid != null;

  int? _parsedAmount(String currency) {
    try {
      final v = parseMoney(_amount.text, currency);
      return v > 0 ? v : null;
    } on FormatException {
      return null;
    }
  }

  /// Saves to [account] — always the account shown on screen.
  Future<void> _save(Account account, String currency) async {
    final amount = _parsedAmount(currency);
    if (_saving || amount == null || _categoryUid == null) return;
    setState(() => _saving = true);
    final draft = TxnDraft(
      type: _type,
      accountUid: account.uid,
      categoryUid: _categoryUid,
      date: _date,
      amount: amount,
      currencyCode: currency,
      comment: _comment.text.trim(),
    );
    try {
      final repo = ref.read(txnRepoProvider);
      _isEdit ? await repo.update(widget.editUid!, draft) : await repo.create(draft);
      if (!mounted) return;
      context.canPop() ? context.pop() : context.go('/');
    } on MissingRateException catch (e) {
      _fail(e.message);
    } on ArgumentError catch (e) {
      _fail('${e.message}');
    }
  }

  void _fail(String message) {
    if (!mounted) return;
    setState(() => _saving = false);
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message), backgroundColor: AppColors.error));
  }

  @override
  Widget build(BuildContext context) {
    final summary = ref.watch(balancesProvider).value;
    if (summary == null || (_isEdit && !_loaded)) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final accounts = summary.accounts.map((e) => e.$1).toList();
    final account = accounts.where((a) => a.uid == _accountUid).firstOrNull ??
        (_isEdit ? summary.allAccounts.where((a) => a.uid == _accountUid).firstOrNull : null) ??
        accounts.firstOrNull;
    if (account == null) return const Scaffold(body: Center(child: Text('Ще немає рахунків')));
    final currency = _currency ?? account.currencyCode;
    final canSave = !_saving && _categoryUid != null && _parsedAmount(currency) != null;
    final today = ref.read(todayProvider)();

    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        title: Text(_isEdit ? 'Редагувати транзакцію' : 'Додати транзакції'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(52),
          child: TypeTabs(
            type: _type,
            onChanged: (v) => setState(() {
              if (_type != v) _categoryUid = null;
              _type = v;
            }),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        children: [
          Row(children: [
            Expanded(
              child: TextField(
                key: const Key('amount'),
                controller: _amount,
                autofocus: !_isEdit,
                textAlign: TextAlign.center,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                style: TextStyle(fontSize: 40, color: AppPalette.of(context).text),
                decoration: const InputDecoration(hintText: '0'),
              ),
            ),
            TextButton(
              onPressed: () => _pickCurrency(account.currencyCode, summary.baseCurrency),
              child: Text(CurrencyRegistry.of(currency).code.replaceFirst('ct:', ''),
                  style: TextStyle(fontSize: 32, color: AppPalette.of(context).accentText)),
            ),
            IconButton(
              tooltip: 'Калькулятор',
              icon: Icon(Icons.calculate_outlined, size: 32, color: AppPalette.of(context).textSecondary),
              onPressed: () async {
                final v = await context.push<int?>(
                    '/calculator?currency=${Uri.encodeComponent(currency)}&value=${_parsedAmount(currency) ?? ''}');
                if (v != null && v > 0) _amount.text = formatPlain(v, currency);
              },
            ),
          ]),
          const SizedBox(height: 24),
          Text('Рахунок', style: TextStyle(color: AppPalette.of(context).textSecondary, fontSize: 16)),
          InkWell(
            onTap: () => _pickAccount(accounts),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Text(account.title, style: TextStyle(color: AppPalette.of(context).accentText, fontSize: 22)),
            ),
          ),
          const SizedBox(height: 16),
          Text('Категорії', style: TextStyle(color: AppPalette.of(context).textSecondary, fontSize: 16)),
          const SizedBox(height: 8),
          _CategoryGrid(
              type: _type,
              selected: _categoryUid,
              onSelected: (uid) {
                FocusScope.of(context).unfocus();
                setState(() => _categoryUid = uid);
              }),
          const SizedBox(height: 16),
          Row(children: [
            for (final d in [0, 1, 2])
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: _DateChip(
                    date: isoDate(DateTime(today.year, today.month, today.day - d)),
                    today: today,
                    selected: _date == isoDate(DateTime(today.year, today.month, today.day - d)),
                    onTap: (v) {
                      FocusScope.of(context).unfocus();
                      setState(() => _date = v);
                    },
                  ),
                ),
              ),
            IconButton(
              tooltip: 'Дата',
              icon: const Icon(Icons.calendar_month_outlined, color: AppColors.primary, size: 30),
              onPressed: () async {
                final p = await showDatePicker(
                  context: context,
                  initialDate: DateTime.parse(_date),
                  firstDate: DateTime(2000),
                  lastDate: DateTime(today.year + 1, 12, 31),
                );
                if (p != null) setState(() => _date = isoDate(p));
              },
            ),
          ]),
          if (dateChipLabel(_date, today).isEmpty)
            Padding(padding: const EdgeInsets.only(top: 4), child: Text(dayHeader(_date))),
          const SizedBox(height: 16),
          TextField(
            controller: _comment,
            decoration: const InputDecoration(labelText: 'Коментувати'),
          ),
        ],
      ),
      bottomNavigationBar: BottomActionBar(
        child: FilledButton(
          onPressed: canSave ? () => _save(account, currency) : null,
          child: Text(_isEdit ? 'Зберегти' : 'Додати'),
        ),
      ),
    );
  }

  Future<void> _pickAccount(List<Account> accounts) async {
    FocusScope.of(context).unfocus();
    final uid = await showDialog<String>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text('Виберіть рахунок'),
        children: [
          for (final a in accounts)
            SimpleDialogOption(onPressed: () => Navigator.pop(ctx, a.uid), child: Text(a.title)),
        ],
      ),
    );
    if (uid != null) setState(() => _accountUid = uid);
  }

  Future<void> _pickCurrency(String accountCurrency, String base) async {
    final rates = await ref.read(ledgerRepoProvider).ratesTo(base);
    final options = {accountCurrency, base, ...rates.keys}.toList();
    if (!mounted) return;
    final c = await showDialog<String>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text('Виберіть валюту'),
        children: [
          for (final o in options)
            SimpleDialogOption(
                onPressed: () => Navigator.pop(ctx, o), child: Text(CurrencyRegistry.of(o).code.replaceFirst('ct:', ''))),
        ],
      ),
    );
    if (c != null) setState(() => _currency = c);
  }
}

class _DateChip extends StatelessWidget {
  const _DateChip({required this.date, required this.today, required this.selected, required this.onTap});
  final String date;
  final DateTime today;
  final bool selected;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? Colors.white : AppPalette.of(context).text;
    return InkWell(
      onTap: () => onTap(date),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(children: [
            Text('${date.substring(8)}.${date.substring(5, 7)}', style: TextStyle(fontSize: 18, color: color)),
            Text(dateChipLabel(date, today), style: TextStyle(fontSize: 15, color: color)),
          ]),
        ),
      ),
    );
  }
}

/// 4×2 grid: the selected category first (filled square), recent ones
/// next, «Більше» opens the full list.
class _CategoryGrid extends ConsumerWidget {
  const _CategoryGrid({required this.type, required this.selected, required this.onSelected});
  final String type;
  final String? selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return StreamBuilder<List<Category>>(
      stream: ref.watch(categoriesRepoProvider).watchByType(type),
      builder: (context, snap) {
        final all = snap.data ?? const <Category>[];
        final sel = all.where((c) => c.uid == selected).toList();
        final ordered = [...sel, ...all.where((c) => c.uid != selected)];
        final more = ordered.length > 8;
        final shown = more ? ordered.take(7).toList() : ordered;
        return GridView.count(
          crossAxisCount: 4,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: 0.85,
          children: [
            for (final c in shown) _CategoryTile(category: c, selected: c.uid == selected, onTap: () => onSelected(c.uid)),
            if (more)
              InkWell(
                onTap: () async {
                  final uid = await showModalBottomSheet<String>(
                    context: context,
                    builder: (ctx) => GridView.count(
                      crossAxisCount: 4,
                      padding: const EdgeInsets.all(12),
                      children: [
                        for (final c in all)
                          _CategoryTile(category: c, selected: false, onTap: () => Navigator.pop(ctx, c.uid)),
                      ],
                    ),
                  );
                  if (uid != null) onSelected(uid);
                },
                child: const Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  CircleAvatar(radius: 28, backgroundColor: Color(0xFFA4B7B1), child: Icon(Icons.more_horiz, color: Colors.white)),
                  SizedBox(height: 6),
                  Text('Більше', style: TextStyle(fontSize: 15)),
                ]),
              ),
          ],
        );
      },
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({required this.category, required this.selected, required this.onTap});
  final Category category;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = Color(category.color);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: selected ? BoxDecoration(color: color, borderRadius: BorderRadius.circular(16)) : null,
        padding: const EdgeInsets.all(4),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: color,
            child: Icon(iconFor(category.icon), color: Colors.white, size: 30),
          ),
          const SizedBox(height: 6),
          Text(category.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 15, color: selected ? Colors.white : AppPalette.of(context).text)),
        ]),
      ),
    );
  }
}
