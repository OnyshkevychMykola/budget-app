import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';

import 'legacy_fixture.dart';

void main() {
  test('fixture is 8 prefix bytes + zip with db and meta', () {
    final bytes = buildLegacyBackup();
    expect(bytes.sublist(0, 8), List.filled(8, 0x08));
    expect(bytes.sublist(8, 12), [0x50, 0x4B, 0x03, 0x04]);
    final names = ZipDecoder().decodeBytes(Uint8List.sublistView(bytes, 8)).files.map((f) => f.name);
    expect(names, containsAll(['MyFinance.db', 'backup_meta']));
  });
}
