import '../../core/period/period.dart';
import '../db/app_database.dart';

enum AppTheme { system, light, dark }

int _parseFirstWeekday(String? s) {
  final v = int.tryParse(s ?? '');
  return v != null && v >= DateTime.monday && v <= DateTime.sunday ? v : DateTime.monday;
}

AppTheme _parseTheme(String? s) => AppTheme.values.where((t) => t.name == s).firstOrNull ?? AppTheme.system;

PeriodKind _parseDefaultPeriod(String? s) => PeriodKind.values.where((k) => k.name == s).firstOrNull ?? PeriodKind.week;

/// The display preferences, parsed from a `settings` snapshot (unknown
/// values fall back to the defaults, like [SettingsRepo]).
class Prefs {
  const Prefs({this.firstWeekday = DateTime.monday, this.defaultPeriod = PeriodKind.week, this.theme = AppTheme.system});

  factory Prefs.fromMap(Map<String, String> m) => Prefs(
        firstWeekday: _parseFirstWeekday(m[SettingsRepo._firstWeekday]),
        defaultPeriod: _parseDefaultPeriod(m[SettingsRepo._defaultPeriod]),
        theme: _parseTheme(m[SettingsRepo._theme]),
      );

  final int firstWeekday;
  final PeriodKind defaultPeriod;
  final AppTheme theme;

  @override
  bool operator ==(Object other) =>
      other is Prefs && other.firstWeekday == firstWeekday && other.defaultPeriod == defaultPeriod && other.theme == theme;

  @override
  int get hashCode => Object.hash(firstWeekday, defaultPeriod, theme);
}

/// Typed access to the key/value `settings` table.
class SettingsRepo {
  SettingsRepo(this._db);

  final AppDatabase _db;

  static const _firstWeekday = 'firstWeekday';
  static const _defaultPeriod = 'defaultPeriod';
  static const _theme = 'theme';
  static const _pinHash = 'pinHash';
  static const _pinSalt = 'pinSalt';
  static const ratesUpdatedAtKey = 'ratesUpdatedAt';
  static const _ratesUpdatedAt = ratesUpdatedAtKey;

  Future<String?> _get(String key) async =>
      (await (_db.select(_db.settings)..where((s) => s.key.equals(key))).getSingleOrNull())?.value;

  Future<void> _set(String key, String value) =>
      _db.into(_db.settings).insertOnConflictUpdate(SettingsCompanion.insert(key: key, value: value));

  Future<void> _remove(String key) =>
      (_db.delete(_db.settings)..where((s) => s.key.equals(key))).go();

  Stream<Map<String, String>> watchAll() =>
      _db.select(_db.settings).watch().map((rows) => {for (final r in rows) r.key: r.value});

  Future<int> firstWeekday() async => _parseFirstWeekday(await _get(_firstWeekday));

  Future<void> setFirstWeekday(int v) => _set(_firstWeekday, '$v');

  Future<PeriodKind> defaultPeriod() async => _parseDefaultPeriod(await _get(_defaultPeriod));

  Future<void> setDefaultPeriod(PeriodKind k) => _set(_defaultPeriod, k.name);

  Future<AppTheme> theme() async => _parseTheme(await _get(_theme));

  Future<void> setTheme(AppTheme t) => _set(_theme, t.name);

  /// Local only (the settings table is never synced).
  Future<void> setAiEnabled(bool on) => _set('ai.enabled', on ? '1' : '0');

  Future<String?> pinHash() => _get(_pinHash);

  Future<String?> pinSalt() => _get(_pinSalt);

  Future<void> setPin(String hash, String salt) => _db.transaction(() async {
        await _set(_pinHash, hash);
        await _set(_pinSalt, salt);
      });

  Future<void> clearPin() => _db.transaction(() async {
        await _remove(_pinHash);
        await _remove(_pinSalt);
      });

  Future<DateTime?> ratesUpdatedAt() async {
    final v = await _get(_ratesUpdatedAt);
    return v == null ? null : DateTime.tryParse(v);
  }

  Future<void> setRatesUpdatedAt(DateTime t) => _set(_ratesUpdatedAt, t.toUtc().toIso8601String());
}
