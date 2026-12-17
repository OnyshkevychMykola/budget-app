import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../core/money/money_format.dart';
import '../../core/period/period.dart';
import '../db/app_database.dart';

/// What the transaction form opens with; every field may be empty.
class TxnPrefill {
  const TxnPrefill({
    required this.type,
    this.accountUid,
    this.categoryUid,
    this.currencyCode,
    this.amount,
    this.date,
    this.comment,
  });

  /// `Expense` or `Income`.
  final String type;
  final String? accountUid, categoryUid, currencyCode, date, comment;

  /// Only when the phrase names a currency; otherwise the account's.
  /// [amount] is in minor units of [currencyCode] or of the account's currency.
  final int? amount;
}

class AiException implements Exception {
  const AiException(this.message);
  final String message;

  @override
  String toString() => message;
}

const _endpoint = 'https://api.anthropic.com/v1/messages';
const kAiModel = 'claude-sonnet-5-5';

final _isoDay = RegExp(r'^\d{4}-\d{2}-\d{2}$');

/// Turns a phrase like «кава 85 з монобанку» into a [TxnPrefill] with one
/// Claude call. Only the phrase, today's date and the names of accounts
/// and categories are sent.
class AiEntryService {
  AiEntryService(this._http, this._apiKey);

  final http.Client _http;
  final String _apiKey;

  static const _schema = {
    'type': 'object',
    'properties': {
      'type': {
        'type': 'string',
        'enum': ['Expense', 'Income'],
      },
      'amount': {'type': 'string', 'description': 'Amount as written, digits with optional decimal part, no currency'},
      'currency': {
        'type': ['string', 'null'],
        'description': 'ISO code only if the phrase names a currency different from the account',
      },
      'account': {'type': ['string', 'null']},
      'category': {'type': ['string', 'null']},
      'date': {'type': 'string', 'description': 'YYYY-MM-DD'},
      'comment': {'type': 'string'},
    },
    'required': ['type', 'amount', 'currency', 'account', 'category', 'date', 'comment'],
    'additionalProperties': false,
  };

  String _prompt(String phrase, DateTime today, List<Account> accounts, List<Category> categories) {
    String names(String type) => [for (final c in categories) if (c.type == type) c.title].join(', ');
    return 'Розбери фразу користувача з особистого бюджету на одну операцію.\n'
        'Сьогодні: ${isoDate(today)} (${const ['', 'пн', 'вт', 'ср', 'чт', 'пт', 'сб', 'нд'][today.weekday]}).\n'
        'Рахунки: ${[for (final a in accounts) '${a.title} (${a.currencyCode})'].join(', ')}.\n'
        'Категорії витрат: ${names('Expense')}.\n'
        'Категорії доходу: ${names('Income')}.\n'
        'Обирай рахунок і категорію лише з цих списків, точно як написано; якщо не підходить жоден — null. '
        'Відносні дати («вчора», «в п\'ятницю») переводь у дату. У comment — те, що не увійшло в інші поля, або порожньо.\n'
        'Фраза: $phrase';
  }

  Future<TxnPrefill> parse(String phrase,
      {required DateTime today, required List<Account> accounts, required List<Category> categories}) async {
    final http.Response res;
    try {
      res = await _http
          .post(
            Uri.parse(_endpoint),
            headers: {
              'x-api-key': _apiKey,
              'anthropic-version': '2026-10-21',
              'anthropic-beta': 'server-side-fallback-2026-07-01',
              'content-type': 'application/json',
            },
            body: jsonEncode({
              'model': kAiModel,
              'max_tokens': 2048,
              // A policy decline is re-run on a fallback model inside the same call.
              'fallbacks': 'default',
              'output_config': {
                'effort': 'low',
                'format': {'type': 'json_schema', 'schema': _schema},
              },
              'messages': [
                {'role': 'user', 'content': _prompt(phrase, today, accounts, categories)},
              ],
            }),
          )
          .timeout(const Duration(seconds: 45));
    } on SocketException {
      throw const AiException("Немає з'єднання з інтернетом");
    } on http.ClientException {
      throw const AiException("Немає з'єднання з інтернетом");
    } on TimeoutException {
      throw const AiException('ШІ не відповів вчасно, спробуйте ще раз');
    }
    switch (res.statusCode) {
      case 200:
        break;
      case 401 || 403:
        throw const AiException('Неправильний API-ключ');
      case 429:
        throw const AiException('Забагато запитів, спробуйте за хвилину');
      default:
        throw AiException('Помилка сервісу ШІ (${res.statusCode})');
    }
    final body = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    final stop = body['stop_reason'];
    if (stop == 'refusal') throw const AiException('ШІ відмовився обробити цю фразу');
    if (stop == 'max_tokens') throw const AiException('ШІ не встиг відповісти, спробуйте коротшу фразу');
    final text = [
      for (final b in (body['content'] as List? ?? const []))
        if (b is Map && b['type'] == 'text') b['text'] as String,
    ].join();
    final Map<String, dynamic> f;
    try {
      f = jsonDecode(text) as Map<String, dynamic>;
    } on FormatException {
      throw const AiException('ШІ повернув незрозумілу відповідь');
    }
    return _toPrefill(f, accounts, categories);
  }

  static TxnPrefill _toPrefill(Map<String, dynamic> f, List<Account> accounts, List<Category> categories) {
    String? norm(Object? s) => s is String && s.trim().isNotEmpty ? s.trim().toLowerCase() : null;
    final type = f['type'] == 'Income' ? 'Income' : 'Expense';
    final account = accounts.where((a) => a.title.toLowerCase() == norm(f['account'])).firstOrNull;
    final category =
        categories.where((c) => c.type == type && c.title.toLowerCase() == norm(f['category'])).firstOrNull;
    final named = (f['currency'] as String?)?.trim().toUpperCase();
    final explicit = named == null || named.isEmpty ? null : named;
    final currency = explicit ?? account?.currencyCode ?? 'UAH';
    int? amount;
    try {
      final v = parseMoney((f['amount'] as String? ?? '').replaceAll(RegExp(r'\s'), ''), currency);
      amount = v > 0 ? v : null;
    } on FormatException {
      amount = null;
    }
    final date = f['date'] as String?;
    final comment = (f['comment'] as String?)?.trim();
    return TxnPrefill(
      type: type,
      accountUid: account?.uid,
      categoryUid: category?.uid,
      currencyCode: explicit,
      amount: amount,
      date: date != null && _isoDay.hasMatch(date) ? date : null,
      comment: comment == null || comment.isEmpty ? null : comment,
    );
  }
}
