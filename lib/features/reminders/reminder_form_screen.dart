import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/bottom_action_bar.dart';
import '../../app/icons.dart';
import '../../app/theme.dart';
import '../../core/money/currency.dart';
import '../../core/money/money_format.dart';
import '../../core/period/period.dart';
import '../../core/schedule/schedule.dart';
import '../../data/db/app_database.dart';
import '../../data/repo/reminders_repo.dart';
import '../../providers.dart';
import '../home/filter_widgets.dart';
import 'reminders_screen.dart' show dmy;

const kFrequencyLabels = {
  Frequency.once: 'Один раз',
  Frequency.day: 'Щодня',
  Frequency.week: 'Щотижня',
  Frequency.month: 'Щомісяця',
  Frequency.quarter: 'Щокварталу',
  Frequency.year: 'Щороку',
};

/// «Створити нагадування» / «Редагувати нагадування» (UI-SPEC §3A
/// «Регулярний платіж: форма»).
class ReminderFormScreen extends ConsumerStatefulWidget {
  const ReminderFormScreen({super.key, this.editUid});
  final String? editUid;

  @override
  ConsumerState<ReminderFormScreen> createState() => _ReminderFormScreenState();
}

class _ReminderFormScreenState extends ConsumerState<ReminderFormScreen> {
  final _title = TextEditingController();
  final _amount = TextEditingController();
  String _type = 'Expense';
  Frequency _frequency = Frequency.month;
  bool _auto = false;
  bool _enabled = true;
  late String _start;
  String _time = '20:00';
  String? _end;
  String? _accountUid;
  String? _categoryUid;
  bool _submitted = false;
  bool _saving = false;
  bool _loaded = false;

  bool get _isEdit => widget.editUid != null;

  @override
  void initState() {
    super.initState();
    _start = isoDate(ref.read(todayProvider)());
    if (_isEdit) _load(widget.editUid!);
  }

  Future<void> _load(String uid) async {
    final r = await ref.read(remindersRepoProvider).byUid(uid);
    if (r == null || !mounted) return;
    setState(() {
      _type = r.type;
      _title.text = r.title;
      _frequency = Frequency.values.where((f) => f.stored == r.period).firstOrNull ?? Frequency.month;
      _auto = r.addAutomatically;
      _enabled = r.enabled;
      _start = r.startDate;
      _time = r.time;
      _end = r.endDate;
      _accountUid = r.accountUid;
      _categoryUid = r.categoryUid;
      if (r.amount != null && r.currencyCode != null) _amount.text = formatPlain(r.amount!, r.currencyCode!);
      _loaded = true;
    });
  }

  @override
  void dispose() {
    _title.dispose();
    _amount.dispose();
    super.dispose();
  }

  int? _parsedAmount(String currency) {
    try {
      final v = parseMoney(_amount.text, currency);
      return v > 0 ? v : null;
    } on FormatException {
      return null;
    }
  }

  Future<void> _save(Account account) async {
    setState(() => _submitted = true);
    final title = _title.text.trim();
    final amount = _parsedAmount(account.currencyCode);
    if (_saving || title.isEmpty || amount == null) return;
    setState(() => _saving = true);
    final draft = ReminderDraft(
      kind: 'regularPayment',
      title: title,
      type: _type,
      frequency: _frequency,
      startDate: _start,
      time: _time,
      endDate: _end,
      addAutomatically: _auto,
      enabled: _enabled,
      accountUid: account.uid,
      categoryUid: _categoryUid,
      amount: amount,
      currencyCode: account.currencyCode,
    );
    final repo = ref.read(remindersRepoProvider);
    final today = isoDate(ref.read(todayProvider)());
    final String uid;
    if (_isEdit) {
      uid = widget.editUid!;
      await repo.update(uid, draft);
    } else {
      uid = await repo.create(draft);
    }
    if (_auto) {
      await repo.startAutoFrom(uid, today);
      // Book what is already due; a failure (e.g. missing rate) is retried on the next start.
      await autoAddDue(ref.read(databaseProvider), ref.read(txnRepoProvider),
          today: today, onError: (e, st) => debugPrint('auto-add failed: $e\n$st'));
    }
    if (mounted) _done();
  }

  void _done() => context.canPop() ? context.pop() : context.go('/reminders');

  Future<void> _delete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Видалити регулярний платіж?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('НІ')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('ТАК')),
        ],
      ),
    );
    if (ok != true) return;
    await ref.read(remindersRepoProvider).remove(widget.editUid!);
    if (mounted) _done();
  }

  Future<String?> _pickDate(String? initial) async {
    final today = ref.read(todayProvider)();
    final p = await showDatePicker(
      context: context,
      initialDate: DateTime.parse(initial ?? _start),
      firstDate: DateTime(2000),
      lastDate: DateTime(today.year + 20, 12, 31),
    );
    return p == null ? null : isoDate(p);
  }

  Future<void> _pickTime() async {
    final p = _time.split(':');
    final t = await showTimePicker(
        context: context, initialTime: TimeOfDay(hour: int.parse(p[0]), minute: int.parse(p[1])));
    if (t != null) {
      setState(() => _time = '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}');
    }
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

  Future<void> _pickCategory() async {
    FocusScope.of(context).unfocus();
    final cats = await ref.read(categoriesRepoProvider).watchByType(_type).first;
    if (!mounted) return;
    final uid = await showDialog<String>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text('Виберіть категорію'),
        children: [
          for (final c in cats)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(ctx, c.uid),
              child: Row(children: [
                CircleAvatar(
                    radius: 16,
                    backgroundColor: Color(c.color),
                    child: Icon(iconFor(c.icon), size: 18, color: Colors.white)),
                const SizedBox(width: 12),
                Expanded(child: Text(c.title)),
              ]),
            ),
        ],
      ),
    );
    if (uid != null) setState(() => _categoryUid = uid);
  }

  @override
  Widget build(BuildContext context) {
    final summary = ref.watch(balancesProvider).value;
    if (summary == null || (_isEdit && !_loaded)) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final accounts = summary.accounts.map((e) => e.$1).toList();
    final account = accounts.where((a) => a.uid == _accountUid).firstOrNull ??
        summary.allAccounts.where((a) => a.uid == _accountUid).firstOrNull ??
        accounts.firstOrNull;
    if (account == null) return const Scaffold(body: Center(child: Text('Ще немає рахунків')));
    final category = ref.watch(categoriesByUidProvider).value?[_categoryUid];
    final label = TextStyle(color: AppPalette.of(context).textSecondary, fontSize: 16);
    final value = TextStyle(color: AppPalette.of(context).accentText, fontSize: 20);

    Widget field(String title, String text, VoidCallback onTap, {Key? key, Widget? trailing}) => InkWell(
          key: key,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(title, style: label),
                  const SizedBox(height: 4),
                  Text(text, style: value),
                ]),
              ),
              ?trailing,
            ]),
          ),
        );

    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        title: Text(_isEdit ? 'Редагувати нагадування' : 'Створити нагадування'),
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
          TextField(
            key: const Key('title'),
            controller: _title,
            decoration: InputDecoration(
              labelText: 'Назва платежу',
              errorText: _submitted && _title.text.trim().isEmpty ? "Обов'язкове поле" : null,
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 12),
          PopupMenuButton<Frequency>(
            key: const Key('frequency'),
            initialValue: _frequency,
            onSelected: (f) => setState(() => _frequency = f),
            itemBuilder: (_) => [
              for (final e in kFrequencyLabels.entries) PopupMenuItem(value: e.key, child: Text(e.value)),
            ],
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Частота нагадування', style: label),
                    const SizedBox(height: 4),
                    Text(kFrequencyLabels[_frequency]!, style: value),
                  ]),
                ),
                Icon(Icons.arrow_drop_down, color: AppPalette.of(context).textSecondary),
              ]),
            ),
          ),
          SwitchListTile(
            key: const Key('auto'),
            contentPadding: EdgeInsets.zero,
            title: const Text('Додати автоматично'),
            value: _auto,
            onChanged: (v) => setState(() => _auto = v),
          ),
          field('Дата початку нагадування', dmy(_start), () async {
            final d = await _pickDate(_start);
            if (d != null) setState(() => _start = d);
          }),
          field('Час', _time, _pickTime),
          field(
            'Дата завершення нагадування',
            _end == null ? 'Не вибрано' : dmy(_end!),
            () async {
              final d = await _pickDate(_end);
              if (d != null) setState(() => _end = d);
            },
            trailing: _end == null
                ? null
                : IconButton(
                    tooltip: 'Очистити', icon: const Icon(Icons.close), onPressed: () => setState(() => _end = null)),
          ),
          field('Рахунок', account.title, () => _pickAccount(accounts)),
          field('Категорія', category?.title ?? 'Виберіть категорію', _pickCategory),
          const SizedBox(height: 8),
          Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Expanded(
              child: TextField(
                key: const Key('amount'),
                controller: _amount,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: 'Сума',
                  errorText: _submitted && _parsedAmount(account.currencyCode) == null ? "Обов'язкове поле" : null,
                ),
                onChanged: (_) => setState(() {}),
              ),
            ),
            const SizedBox(width: 12),
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(CurrencyRegistry.of(account.currencyCode).code.replaceFirst('ct:', ''),
                  style: TextStyle(fontSize: 20, color: AppPalette.of(context).accentText)),
            ),
          ]),
          if (_isEdit) ...[
            const SizedBox(height: 24),
            Center(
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
        child: FilledButton(
          onPressed: _saving ? null : () => _save(account),
          child: Text(_isEdit ? 'Зберегти' : 'Створити'),
        ),
      ),
    );
  }
}
