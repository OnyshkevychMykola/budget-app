import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../core/period/period.dart';
import '../../core/schedule/schedule.dart';
import '../db/app_database.dart';
import 'clock.dart';
import 'txn_repo.dart';

class ReminderDraft {
  const ReminderDraft({
    required this.kind,
    required this.title,
    required this.type,
    required this.frequency,
    required this.startDate,
    required this.time,
    required this.addAutomatically,
    this.accountUid,
    this.categoryUid,
    this.amount,
    this.currencyCode,
    this.endDate,
    this.enabled = true,
    this.comment = '',
  });

  /// `reminding` or `regularPayment`.
  final String kind;
  final String title;

  /// `Expense` or `Income`.
  final String type;
  final String? accountUid;
  final String? categoryUid;
  final int? amount;
  final String? currencyCode;
  final Frequency frequency;
  final String startDate;
  final String time;
  final String? endDate;
  final bool addAutomatically;
  final bool enabled;
  final String comment;
}

class RemindersRepo {
  RemindersRepo(this.db, {this.clock = systemClock});

  final AppDatabase db;
  final Clock clock;

  Future<String> create(ReminderDraft d) async {
    final uid = const Uuid().v4();
    final now = stamp(clock);
    await db.into(db.reminders).insert(RemindersCompanion.insert(
          uid: uid,
          created: now,
          modified: now,
          kind: d.kind,
          title: d.title,
          type: d.type,
          accountUid: Value(d.accountUid),
          categoryUid: Value(d.categoryUid),
          amount: Value(d.amount),
          currencyCode: Value(d.currencyCode),
          period: d.frequency.stored,
          startDate: d.startDate,
          time: d.time,
          endDate: Value(d.endDate),
          addAutomatically: d.addAutomatically,
          enabled: Value(d.enabled),
          comment: Value(d.comment),
        ));
    return uid;
  }

  /// Rewrites every user-editable field; `lastAddedDate` is kept.
  Future<void> update(String uid, ReminderDraft d) =>
      (db.update(db.reminders)..where((r) => r.uid.equals(uid))).write(RemindersCompanion(
        modified: Value(stamp(clock)),
        kind: Value(d.kind),
        title: Value(d.title),
        type: Value(d.type),
        accountUid: Value(d.accountUid),
        categoryUid: Value(d.categoryUid),
        amount: Value(d.amount),
        currencyCode: Value(d.currencyCode),
        period: Value(d.frequency.stored),
        startDate: Value(d.startDate),
        time: Value(d.time),
        endDate: Value(d.endDate),
        addAutomatically: Value(d.addAutomatically),
        enabled: Value(d.enabled),
        comment: Value(d.comment),
      ));

  Future<void> remove(String uid) => (db.update(db.reminders)..where((r) => r.uid.equals(uid)))
      .write(RemindersCompanion(isRemoved: const Value(true), modified: Value(stamp(clock))));

  Future<void> setEnabled(String uid, bool enabled) => (db.update(db.reminders)..where((r) => r.uid.equals(uid)))
      .write(RemindersCompanion(enabled: Value(enabled), modified: Value(stamp(clock))));

  /// Auto-add books from [today] on: a reminder that has never booked is
  /// marked as booked up to yesterday, so a past start date does not
  /// back-fill payments the user already entered by hand.
  Future<void> startAutoFrom(String uid, String today) =>
      (db.update(db.reminders)..where((r) => r.uid.equals(uid) & r.lastAddedDate.isNull()))
          .write(RemindersCompanion(lastAddedDate: Value(_dayBefore(today))));

  Future<Reminder?> byUid(String uid) =>
      (db.select(db.reminders)..where((r) => r.uid.equals(uid))).getSingleOrNull();

  /// Not-removed reminders, soonest next occurrence first (finished ones
  /// last). [today] defaults to the clock's local date.
  Stream<List<Reminder>> watchAll({String? today}) {
    final t = today ?? isoDate(clock().toLocal());
    return (db.select(db.reminders)..where((r) => r.isRemoved.not())).watch().map((rows) {
      String? next(Reminder r) {
        try {
          return nextOccurrence(r.startDate, Frequency.fromStored(r.period), after: _dayBefore(t), endDate: r.endDate);
        } catch (_) {
          return null; // corrupt row: listed last instead of breaking the stream
        }
      }
      final keyed = [for (final r in rows) (r, next(r))]..sort((a, b) {
          if (a.$2 == null || b.$2 == null) {
            if (a.$2 == b.$2) return a.$1.title.compareTo(b.$1.title);
            return a.$2 == null ? 1 : -1;
          }
          final c = a.$2!.compareTo(b.$2!);
          return c != 0 ? c : a.$1.title.compareTo(b.$1.title);
        });
      return [for (final e in keyed) e.$1];
    });
  }
}

const _autoTxnNamespace = '6f9b0c1e-8d4a-4e2b-9a57-0b1d2c3e4f50';

/// The uid of the transaction a reminder books on [date]: the same on every
/// phone, so two phones auto-adding the same payment make one row.
String autoTxnUid(String reminderUid, String date) => const Uuid().v5(_autoTxnNamespace, '$reminderUid|$date');

String _dayBefore(String iso) {
  final p = iso.split('-');
  return isoDate(DateTime.utc(int.parse(p[0]), int.parse(p[1]), int.parse(p[2]) - 1));
}

/// Books every due occurrence of the enabled automatic regular payments in
/// `(lastAddedDate ?? day before startDate, today]` and moves `lastAddedDate`
/// to [today]. One DB transaction per reminder: a failure (e.g. a missing
/// rate) rolls that reminder back and leaves it for the next run. Returns
/// the number of transactions booked.
Future<int> autoAddDue(AppDatabase db, TxnRepo txns, {required String today, void Function(Object, StackTrace)? onError}) async {
  final due = await (db.select(db.reminders)
        ..where((r) =>
            r.kind.equals('regularPayment') & r.enabled & r.addAutomatically & r.isRemoved.not()))
      .get();
  var booked = 0;
  for (final due0 in due) {
    try {
      final n = await db.transaction(() async {
        // Re-read inside the transaction: a concurrent run may have booked already.
        final r = await (db.select(db.reminders)..where((x) => x.uid.equals(due0.uid))).getSingleOrNull();
        if (r == null || r.isRemoved || !r.enabled || !r.addAutomatically) return 0;
        final accountUid = r.accountUid, amount = r.amount, currency = r.currencyCode;
        if (accountUid == null || amount == null || currency == null) return 0;
        final dates = occurrencesBetween(r.startDate, Frequency.fromStored(r.period),
            afterExclusive: r.lastAddedDate ?? _dayBefore(r.startDate), untilInclusive: today, endDate: r.endDate);
        var added = 0;
        for (final date in dates) {
          final uid = autoTxnUid(r.uid, date);
          // Already booked here or synced from the other phone, maybe deleted: never again.
          if (await (db.select(db.txns)..where((t) => t.uid.equals(uid))).getSingleOrNull() != null) continue;
          await txns.create(uid: uid, at: '${date}T00:00:00.000Z', TxnDraft(
            type: r.type,
            accountUid: accountUid,
            categoryUid: r.categoryUid,
            date: date,
            amount: amount,
            currencyCode: currency,
            comment: r.title,
          ));
          added++;
        }
        await (db.update(db.reminders)..where((x) => x.uid.equals(r.uid)))
            .write(RemindersCompanion(lastAddedDate: Value(today)));
        return added;
      });
      booked += n;
    } catch (e, st) {
      // Rolled back; retried on the next start/resume.
      onError?.call(e, st);
    }
  }
  return booked;
}
