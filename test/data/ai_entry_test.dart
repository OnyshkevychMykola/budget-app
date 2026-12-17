import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:obr_budget/data/ai/ai_entry.dart';
import 'package:obr_budget/data/db/app_database.dart';

import '../support/seed.dart';

http.Response reply(Map<String, Object?> fields, {String stop = 'end_turn'}) => http.Response(
      jsonEncode({
        'stop_reason': stop,
        'content': [
          {'type': 'thinking', 'thinking': ''},
          {'type': 'text', 'text': jsonEncode(fields)},
        ],
      }),
      200,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );

Map<String, Object?> fields({
  String type = 'Expense',
  String amount = '85',
  String? currency,
  String? account = 'Картка',
  String? category = 'Кафе',
  String date = '2026-12-07',
  String comment = '',
}) =>
    {'type': type, 'amount': amount, 'currency': currency, 'account': account, 'category': category, 'date': date, 'comment': comment};

void main() {
  late AppDatabase db;
  late List<Account> accounts;
  late List<Category> categories;
  final today = DateTime(2026, 12, 7);

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    await seedHomeData(db);
    accounts = await db.select(db.accounts).get();
    categories = await db.select(db.categories).get();
  });
  tearDown(() => db.close());

  Future<TxnPrefill> parse(http.Client c, [String phrase = 'кава 85 з картки']) =>
      AiEntryService(c, 'sk-test').parse(phrase, today: today, accounts: accounts, categories: categories);

  test('request: headers, model, schema, fallbacks and the context sent', () async {
    late http.Request sent;
    await parse(MockClient((r) async {
      sent = r;
      return reply(fields());
    }));
    expect(sent.url.toString(), 'https://api.anthropic.com/v1/messages');
    expect(sent.headers['x-api-key'], 'sk-test');
    expect(sent.headers['anthropic-version'], '2026-10-21');
    expect(sent.headers['anthropic-beta'], 'server-side-fallback-2026-07-01');
    final body = jsonDecode(sent.body) as Map;
    expect(body['model'], 'claude-sonnet-5-5');
    expect(body['fallbacks'], 'default');
    expect(body['output_config']['effort'], 'low');
    expect(body['output_config']['format']['type'], 'json_schema');
    final prompt = jsonEncode(body['messages']);
    for (final s in ['кава 85 з картки', '2026-12-07', 'Картка', 'Долари', 'Кафе', 'Дім', 'Зарплата']) {
      expect(prompt, contains(s));
    }
    expect(prompt.contains('180'), isFalse, reason: 'no amounts or history are sent');
  });

  test('response becomes a prefill with uids and minor units', () async {
    final p = await parse(MockClient((_) async => reply(fields(amount: '1200,50', comment: 'обід'))));
    expect(p.type, 'Expense');
    expect(p.accountUid, 'card');
    expect(p.categoryUid, 'cafe');
    expect(p.amount, 120050);
    expect(p.currencyCode, isNull, reason: 'no currency named: the account decides');
    expect(p.date, '2026-12-07');
    expect(p.comment, 'обід');
  });

  test('names match case-insensitively; another currency is kept', () async {
    final p = await parse(MockClient((_) async => reply(fields(account: 'долари', category: 'кафе', currency: 'USD', amount: '10'))));
    expect(p.accountUid, 'usd');
    expect(p.currencyCode, 'USD');
    expect(p.amount, 1000);
  });

  test('unknown names, a category of the other type and a bad amount stay empty', () async {
    final p = await parse(MockClient((_) async => reply(fields(account: 'Скарбничка', category: 'Зарплата', amount: 'багато', date: 'вчора'))));
    expect(p.accountUid, isNull);
    expect(p.categoryUid, isNull, reason: 'Зарплата is an income category');
    expect(p.amount, isNull);
    expect(p.date, isNull);
  });

  test('errors become Ukrainian messages', () async {
    Future<void> expectMessage(MockClient c, String m) =>
        expectLater(parse(c), throwsA(isA<AiException>().having((e) => e.message, 'message', m)));
    await expectMessage(MockClient((_) async => reply(fields(), stop: 'refusal')), 'ШІ відмовився обробити цю фразу');
    await expectMessage(MockClient((_) async => http.Response('{}', 401)), 'Неправильний API-ключ');
    await expectMessage(MockClient((_) async => http.Response('{}', 429)), 'Забагато запитів, спробуйте за хвилину');
    await expectMessage(MockClient((_) async => throw const SocketException('down')), "Немає з'єднання з інтернетом");
    await expectMessage(MockClient((_) async => http.Response('{}', 500)), 'Помилка сервісу ШІ (500)');
  });
}
