import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../data/sync/sync_controller.dart';
import '../../data/sync/sync_engine.dart';
import '../../providers.dart';

String _two(int v) => v.toString().padLeft(2, '0');

/// «Синхронізація»: one household login shared by the family.
class SyncScreen extends ConsumerStatefulWidget {
  const SyncScreen({super.key});

  @override
  ConsumerState<SyncScreen> createState() => _SyncScreenState();
}

class _SyncScreenState extends ConsumerState<SyncScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _asking = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  SyncController get _c => ref.read(syncControllerProvider.notifier);

  Future<void> _ask(FirstSignIn kind) async {
    if (_asking) return;
    _asking = true;
    final choice = await showDialog<FirstSignInChoice>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: Text(kind == FirstSignIn.choose
            ? "У хмарі вже є дані цієї сім'ї."
            : "На цьому телефоні дані іншої сім'ї. Їх буде замінено."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Скасувати')),
          if (kind == FirstSignIn.choose)
            TextButton(onPressed: () => Navigator.pop(ctx, FirstSignInChoice.merge), child: const Text("Об'єднати")),
          TextButton(
              onPressed: () => Navigator.pop(ctx, FirstSignInChoice.replace), child: const Text('Замінити даними з хмари')),
        ],
      ),
    );
    _asking = false;
    choice == null ? await _c.signOut() : await _c.resolve(choice);
  }

  Future<void> _confirmReupload() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Хмару буде перезаписано даними цього телефона. Записи, яких тут немає, зникнуть з хмари. '
            'Робіть це лише після скидання пароля.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('НІ')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('ТАК')),
        ],
      ),
    );
    if (ok == true) await _c.reupload(_password.text);
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(syncControllerProvider);
    ref.listen(syncControllerProvider.select((s) => s.ask), (_, ask) {
      if (ask != null) WidgetsBinding.instance.addPostFrameCallback((_) => _ask(ask));
    });
    final p = AppPalette.of(context);
    final user = s.user;
    return Scaffold(
      appBar: AppBar(title: const Text('Синхронізація')),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        if (user == null) ...[
          Text("Один обліковий запис на всю сім'ю: увійдіть з ним на кожному телефоні.",
              style: TextStyle(color: p.textSecondary)),
          const SizedBox(height: 16),
          TextField(
              key: const Key('email'),
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'Email')),
          TextField(
              key: const Key('password'),
              controller: _password,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Пароль')),
          const SizedBox(height: 20),
          FilledButton(onPressed: () => _c.signIn(_email.text, _password.text), child: const Text('Увійти')),
          TextButton(
              onPressed: () => _c.register(_email.text, _password.text),
              child: const Text("Створити обліковий запис сім'ї")),
          TextButton(onPressed: () => _c.resetPassword(_email.text), child: const Text('Забули пароль?')),
        ] else if (s.needsPassword) ...[
          Text(user.email, style: TextStyle(fontSize: 20, color: p.text)),
          const SizedBox(height: 8),
          Text("Введіть пароль сім'ї, щоб розшифрувати дані. Якщо пароль скидали через email, "
              'завантажте дані з цього телефона в хмару заново.',
              style: TextStyle(color: p.textSecondary)),
          TextField(
              key: const Key('unlock-password'),
              controller: _password,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Пароль')),
          if (s.busy) const Padding(padding: EdgeInsets.only(top: 12), child: LinearProgressIndicator()),
          const SizedBox(height: 20),
          FilledButton(onPressed: s.busy ? null : () => _c.unlock(_password.text), child: const Text('Підтвердити')),
          TextButton(
              onPressed: s.busy ? null : _confirmReupload,
              child: const Text('Завантажити дані з цього телефона в хмару заново')),
          TextButton(onPressed: _c.signOut, child: const Text('Вийти')),
        ] else ...[
          Text(user.email, style: TextStyle(fontSize: 20, color: p.text)),
          const SizedBox(height: 8),
          Text(
            s.lastSync == null
                ? 'Остання синхронізація: ще не було'
                : 'Остання синхронізація: ${_two(s.lastSync!.hour)}:${_two(s.lastSync!.minute)}',
            style: TextStyle(color: p.textSecondary),
          ),
          if (s.busy) const Padding(padding: EdgeInsets.only(top: 12), child: LinearProgressIndicator()),
          const SizedBox(height: 20),
          FilledButton(onPressed: s.busy ? null : _c.syncNow, child: const Text('Синхронізувати зараз')),
          TextButton(onPressed: _c.signOut, child: const Text('Вийти')),
        ],
        if (s.error != null)
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Text(s.error!, style: const TextStyle(color: AppColors.error, fontSize: 16)),
          ),
      ]),
    );
  }
}
