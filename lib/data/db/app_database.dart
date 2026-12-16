import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [Accounts, Categories, Txns, Transfers, Rates, Settings, Reminders, CloudRows])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  /// Opens the app's database file in the documents directory.
  static AppDatabase openFile() {
    return AppDatabase(LazyDatabase(() async {
      final dir = await getApplicationDocumentsDirectory();
      return NativeDatabase.createInBackground(
          File(p.join(dir.path, 'obr_budget.sqlite')));
    }));
  }

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onUpgrade: (m, from, to) async {
          if (from < 2) await m.createTable(reminders);
          if (from < 3) await m.createTable(cloudRows);
        },
      );
}
