import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('financial data is excluded from Android cloud backup', () {
    final m = File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
    expect(m, contains('android:allowBackup="false"'));
    expect(m, contains('android:fullBackupContent="false"'));
    expect(m, contains('android:dataExtractionRules="@xml/data_extraction_rules"'));
    final rules = File('android/app/src/main/res/xml/data_extraction_rules.xml').readAsStringSync();
    expect(rules, contains('<cloud-backup>'));
    expect(rules, contains('<exclude domain="root"'));
    expect(rules, contains('<device-transfer>'));
  });
}
