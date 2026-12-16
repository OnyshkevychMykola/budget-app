import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../core/money/calc.dart';
import '../../core/money/money_format.dart';

/// Calculator (UI-SPEC §3.4). Pops the last valid result in [currencyCode]
/// minor units via the «←» button, or null via system back.
class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key, required this.currencyCode, this.initial});
  final String currencyCode;
  final int? initial;

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  late String _expr = widget.initial == null ? '' : formatPlain(widget.initial!, widget.currencyCode);
  late int? _result = widget.initial;

  void _key(String k) {
    setState(() {
      switch (k) {
        case 'C':
          _expr = '';
          _result = null;
        case '⌫':
          if (_expr.isNotEmpty) _expr = _expr.substring(0, _expr.length - 1);
        case '±':
          _expr = _expr.startsWith('-') ? _expr.substring(1) : '-$_expr';
        case '=':
          final v = evalExpression(_expr, widget.currencyCode);
          if (v != null) {
            _result = v;
            _expr = formatPlain(v, widget.currencyCode);
          }
        default:
          _expr += k;
      }
      if (k != '=' && k != 'C') {
        final v = evalExpression(_expr, widget.currencyCode);
        if (v != null) _result = v;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    const rows = [
      ['C', '±', '%', '÷'],
      ['7', '8', '9', '×'],
      ['4', '5', '6', '−'],
      ['1', '2', '3', '+'],
      [',', '0', '⌫', '='],
    ];
    Widget key(String k) {
      final eq = k == '=';
      return Expanded(
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Material(
            color: eq ? AppColors.secondary : AppPalette.of(context).card,
            borderRadius: BorderRadius.circular(20),
            child: InkWell(
              key: Key('calc-$k'),
              borderRadius: BorderRadius.circular(20),
              onTap: () => _key(k == '−' ? '-' : k),
              child: SizedBox(
                height: 72,
                child: Center(
                  child: Text(k,
                      style: TextStyle(
                          fontSize: 32, color: eq ? AppColors.onSecondary : AppPalette.of(context).accentText, fontWeight: FontWeight.w500)),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Калькулятор'),
        centerTitle: false,
        leading: IconButton(
          tooltip: 'Готово',
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(_result),
        ),
      ),
      body: SafeArea(
        child: Column(children: [
          const Spacer(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Text(_expr.isEmpty ? '0' : _expr, style: TextStyle(fontSize: 22, color: AppPalette.of(context).textSecondary)),
              Container(
                key: const Key('calc-result'),
                child: Text(_result == null ? '0' : formatPlain(_result!, widget.currencyCode),
                    style: TextStyle(fontSize: 56, color: AppPalette.of(context).text)),
              ),
            ]),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(children: [for (final r in rows) Row(children: [for (final k in r) key(k)])]),
          ),
          const SizedBox(height: 12),
        ]),
      ),
    );
  }
}
