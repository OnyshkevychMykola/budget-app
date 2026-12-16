import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/bottom_action_bar.dart';
import '../../app/theme.dart';
import '../../core/money/convert.dart';
import '../../core/money/money_format.dart';
import '../../core/period/labels.dart';
import '../../core/period/period.dart';
import '../../data/db/app_database.dart';
import '../../data/repo/transfer_repo.dart';
import '../../providers.dart';
import 'delete_transfer.dart';

/// Create / edit a transfer (UI-SPEC §3A «Переказ»).
class TransferFormScreen extends ConsumerStatefulWidget {
  const TransferFormScreen({super.key, this.editUid});
  final String? editUid;

  @override
  ConsumerState<TransferFormScreen> createState() => _TransferFormScreenState();
}

class _TransferFormScreenState extends ConsumerState<TransferFormScreen> {
  final _from = TextEditingController();
  final _to = TextEditingController();
  final _comment = TextEditingController();
  String? _fromUid, _toUid;
  late String _date;
  bool _toEdited = false;
  bool _saving = false;
  bool _loaded = false;
  Map<String, double> _rates = const {};
  String _base = 'UAH';

  bool get _isEdit => widget.editUid != null;

  @override
  void initState() {
    super.initState();
    _date = isoDate(ref.read(todayProvider)());
    _loadRates();
    if (_isEdit) _load();
  }

  Future<void> _loadRates() async {
    final base = (await ref.read(balancesProvider.future)).baseCurrency;
    final r = await ref.read(ledgerRepoProvider).ratesTo(base);
    if (mounted) {
      setState(() {
        _base = base;
        _rates = r;
      });
    }
  }

  Future<void> _load() async {
    final t = await ref.read(transferRepoProvider).byUid(widget.editUid!);
    if (t == null || !mounted) return;
    setState(() {
      _fromUid = t.fromAccountUid;
      _toUid = t.toAccountUid;
      _from.text = formatPlain(t.fromAmount, t.fromCurrencyCode);
      _to.text = formatPlain(t.toAmount, t.toCurrencyCode);
      _toEdited = true;
      _date = t.date;
      _comment.text = t.comment;
      _loaded = true;
    });
  }

  @override
  void dispose() {
    _from.dispose();
    _to.dispose();
    _comment.dispose();
    super.dispose();
  }

  void _done() => context.canPop() ? context.pop() : context.go('/accounts');

  void _snack(String m) => ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(m), backgroundColor: AppColors.error));

  /// Re-derives the received amount from the sent one while the user has not
  /// typed it themselves.
  void _prefill(Account? from, Account? to) {
    if (_toEdited || from == null || to == null || from.currencyCode == to.currencyCode) return;
    int? sent;
    try {
      sent = parseMoney(_from.text, from.currencyCode);
    } on FormatException {
      sent = null;
    }
    final rate = crossRate(from.currencyCode, to.currencyCode, _rates, _base);
    _to.text = sent == null || rate == null ? '' : formatPlain(convertMinor(sent, from.currencyCode, to.currencyCode, rate), to.currencyCode);
  }

  Future<void> _save(Account? from, Account? to) async {
    if (_saving) return;
    if (from == null || to == null) return _snack('Виберіть рахунки');
    int fromAmount, toAmount;
    try {
      fromAmount = parseMoney(_from.text, from.currencyCode);
      toAmount = from.currencyCode == to.currencyCode ? fromAmount : parseMoney(_to.text, to.currencyCode);
    } on FormatException {
      return _snack('Некоректна сума');
    }
    setState(() => _saving = true);
    final draft = TransferDraft(
      fromAccountUid: from.uid,
      toAccountUid: to.uid,
      fromAmount: fromAmount,
      toAmount: toAmount,
      date: _date,
      comment: _comment.text.trim(),
    );
    try {
      final repo = ref.read(transferRepoProvider);
      _isEdit ? await repo.update(widget.editUid!, draft) : await repo.create(draft);
      if (mounted) _done();
    } on TransferValidationException catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      _snack(e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final summary = ref.watch(balancesProvider).value;
    if (summary == null || (_isEdit && !_loaded)) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final title = Text(_isEdit ? 'Редагувати переказ' : 'Створити переказ');
    if (summary.accounts.length < 2 && !_isEdit) {
      return Scaffold(
        appBar: AppBar(centerTitle: false, title: title),
        body: Center(
          child: AlertDialog(
            content: const Text('Для створення переказу потрібно щонайменше два активні рахунки.'),
            actions: [TextButton(onPressed: _done, child: const Text('Закрити'))],
          ),
        ),
      );
    }
    final byUid = {for (final a in summary.allAccounts) a.uid: a};
    final from = byUid[_fromUid], to = byUid[_toUid];
    final differ = from != null && to != null && from.currencyCode != to.currencyCode;
    final label = TextStyle(fontSize: 16, color: AppPalette.of(context).textSecondary);

    Widget accountField(String caption, Account? a, ValueChanged<String> onPick) => InkWell(
          onTap: () async {
            final uid = await showDialog<String>(
              context: context,
              builder: (ctx) => SimpleDialog(
                title: const Text('Виберіть рахунок'),
                children: [
                  for (final (acc, bal) in summary.accounts)
                    SimpleDialogOption(
                      onPressed: () => Navigator.pop(ctx, acc.uid),
                      child: ListTile(title: Text(acc.title), subtitle: Text(formatMoney(bal, acc.currencyCode))),
                    ),
                ],
              ),
            );
            if (uid != null) setState(() => onPick(uid));
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(caption, style: label),
              const SizedBox(height: 4),
              Text(a?.title ?? 'Не вибрано',
                  style: TextStyle(fontSize: 20, color: a == null ? AppPalette.of(context).textSecondary : AppPalette.of(context).accentText)),
              if (a != null)
                Text(formatMoney(summary.allBalances[a.uid] ?? 0, a.currencyCode),
                    style: TextStyle(color: AppPalette.of(context).textSecondary)),
            ]),
          ),
        );

    Widget amountField(Key key, TextEditingController c, String currency, {ValueChanged<String>? onChanged}) => Row(
          children: [
            Expanded(
              child: TextField(
                key: key,
                controller: c,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                style: const TextStyle(fontSize: 30),
                decoration: const InputDecoration(hintText: '0'),
                onChanged: onChanged,
              ),
            ),
            const SizedBox(width: 12),
            Text(currency.replaceFirst('ct:', ''), style: TextStyle(fontSize: 24, color: AppPalette.of(context).accentText)),
          ],
        );

    return Scaffold(
      appBar: AppBar(centerTitle: false, title: title),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        children: [
          // A new currency pair makes the old received amount meaningless:
          // forget the manual value and derive it again.
          accountField('Переказ з рахунку', from, (uid) {
            if (byUid[uid]?.currencyCode != from?.currencyCode) _toEdited = false;
            _fromUid = uid;
            _prefill(byUid[uid], to);
          }),
          accountField('Перевести на рахунок', to, (uid) {
            if (byUid[uid]?.currencyCode != to?.currencyCode) _toEdited = false;
            _toUid = uid;
            _prefill(from, byUid[uid]);
          }),
          const SizedBox(height: 12),
          Text('Сума переказу', style: label),
          amountField(const Key('fromAmount'), _from, from?.currencyCode ?? 'UAH',
              onChanged: (_) => setState(() => _prefill(from, to))),
          if (differ) ...[
            const SizedBox(height: 16),
            Text('Сума зарахування', style: label),
            amountField(const Key('toAmount'), _to, to.currencyCode, onChanged: (_) => _toEdited = true),
          ],
          const SizedBox(height: 16),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text('Дата', style: label),
            subtitle: Text(dateChipLabel(_date, ref.read(todayProvider)()) == 'сьогодні'
                ? 'Сьогодні, ${dayHeader(_date)}'
                : dayHeader(_date), style: TextStyle(fontSize: 18, color: AppPalette.of(context).text)),
            trailing: const Icon(Icons.calendar_month_outlined, color: AppColors.primary),
            onTap: () async {
              final now = ref.read(todayProvider)();
              final p = await showDatePicker(
                context: context,
                initialDate: DateTime.parse(_date),
                firstDate: DateTime(2000),
                lastDate: DateTime(now.year + 1, 12, 31),
              );
              if (p != null) setState(() => _date = isoDate(p));
            },
          ),
          TextField(controller: _comment, decoration: const InputDecoration(labelText: 'Коментувати')),
          if (_isEdit) ...[
            const SizedBox(height: 24),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                style: TextButton.styleFrom(foregroundColor: AppColors.error),
                onPressed: () async {
                  if (await confirmDeleteTransfer(context, ref, widget.editUid!) && mounted) _done();
                },
                child: const Text('ВИДАЛИТИ', style: TextStyle(fontSize: 18)),
              ),
            ),
          ],
        ],
      ),
      bottomNavigationBar: BottomActionBar(
        child: FilledButton(
          onPressed: _saving ? null : () => _save(from, to),
          child: Text(_isEdit ? 'Зберегти' : 'Додати'),
        ),
      ),
    );
  }
}
