import 'package:drift/drift.dart';

import '../db/app_database.dart';

/// A table that syncs, read and written as raw rows (SQL column → value) so
/// one implementation serves every table.
class SyncedTable {
  const SyncedTable(this.name, this._table, {this.localOnly = const {}});

  final String name;
  final TableInfo Function(AppDatabase db) _table;

  /// Columns that never leave the phone and are never overwritten from the cloud.
  final Set<String> localOnly;

  Map<String, Object?> _strip(Map<String, Object?> row) =>
      localOnly.isEmpty ? row : {for (final e in row.entries) if (!localOnly.contains(e.key)) e.key: e.value};

  /// Rows the cloud does not hold at their current `modified`.
  Future<List<Map<String, Object?>>> pending(AppDatabase db) async => [
        for (final r in await db.customSelect(
          'select t.* from "$name" t left join cloud_rows c on c.table_name = ? and c.uid = t.uid '
          'where c.modified is null or c.modified <> t.modified',
          variables: [Variable(name)],
          readsFrom: {_table(db), db.cloudRows},
        ).get())
          _strip(r.data),
      ];

  Future<Map<String, Object?>?> local(AppDatabase db, String uid) async {
    final r = await db.customSelect('select * from "$name" where uid = ?', variables: [Variable(uid)]).getSingleOrNull();
    return r == null ? null : _strip(r.data);
  }

  /// Inserts or updates [row]; local-only and unknown columns are left alone.
  Future<void> apply(AppDatabase db, Map<String, Object?> row) async {
    final table = _table(db);
    final known = {for (final c in table.$columns) c.name};
    final cols = [for (final k in row.keys) if (known.contains(k) && !localOnly.contains(k)) k];
    final set = [for (final c in cols) if (c != 'uid') '"$c" = excluded."$c"'].join(', ');
    await db.customInsert(
      'insert into "$name" (${cols.map((c) => '"$c"').join(', ')}) values (${List.filled(cols.length, '?').join(', ')}) '
      'on conflict(uid) do update set $set',
      variables: [for (final c in cols) Variable(row[c])],
      updates: {table},
    );
  }
}

/// Apply order: what others point to comes first.
final syncedTables = <SyncedTable>[
  SyncedTable('accounts', (db) => db.accounts),
  SyncedTable('categories', (db) => db.categories, localOnly: {'use_count', 'last_use'}),
  SyncedTable('reminders', (db) => db.reminders),
  SyncedTable('txns', (db) => db.txns),
  SyncedTable('transfers', (db) => db.transfers),
];

SyncedTable synced(String name) => syncedTables.firstWhere((t) => t.name == name);

/// Records that the cloud holds [uid] of [table] at [modified].
Future<void> markSynced(AppDatabase db, String table, String uid, String modified) => db
    .into(db.cloudRows)
    .insertOnConflictUpdate(CloudRowsCompanion.insert(tableName_: table, uid: uid, modified: modified));
