import 'package:flutter_test/flutter_test.dart';
import 'package:obr_budget/data/sync/crypto_codec.dart';
import 'package:obr_budget/data/sync/doc_codec.dart';

CloudDoc docOf(DocCodec c, Map<String, Object?> row, {String uid = 'a1'}) => CloudDoc(
    table: 'accounts', uid: uid, modified: 'm', isRemoved: false, enc: c.enc,
    data: c.encode(row, table: 'accounts', uid: uid, modified: 'm'), device: 'd');

void main() {
  late List<int> key, other;
  setUpAll(() async {
    key = await deriveKey('сімейний пароль', 'h1', memory: 64, iterations: 1);
    other = await deriveKey('інший пароль', 'h1', memory: 64, iterations: 1);
  });

  test('background derivation gives the same key', () async {
    expect(await deriveKeyInBackground('сімейний пароль', 'h1', memory: 64, iterations: 1), key);
  });

  test('derivation is deterministic per password and household', () async {
    expect(key, hasLength(32));
    expect(await deriveKey('сімейний пароль', 'h1', memory: 64, iterations: 1), key);
    expect(await deriveKey('сімейний пароль', 'h2', memory: 64, iterations: 1), isNot(key));
    expect(other, isNot(key));
  });

  test('round trip; a fresh nonce every time; plaintext not visible', () {
    final c = CryptoCodec(key);
    expect(c.enc, 1);
    final row = {'uid': 'a1', 'title': 'Картка', 'balance': 2500000};
    final d1 = docOf(c, row), d2 = docOf(c, row);
    expect(c.decode(d1), row);
    expect(d1.data, isNot(d2.data));
    expect(d1.data.contains('Картка'), isFalse);
  });

  test('wrong key, tampering or a moved doc fail with CryptoFailure', () {
    final d = docOf(CryptoCodec(key), {'uid': 'a1'});
    expect(() => CryptoCodec(other).decode(d), throwsA(isA<CryptoFailure>()));
    final bytes = d.data.codeUnits.toList()..[20] ^= 1;
    final tampered = CloudDoc(table: d.table, uid: d.uid, modified: d.modified, isRemoved: false, enc: 1,
        data: String.fromCharCodes(bytes), device: 'd');
    expect(() => CryptoCodec(key).decode(tampered), throwsA(isA<CryptoFailure>()));
    final older = CloudDoc(table: d.table, uid: d.uid, modified: 'later', isRemoved: false, enc: 1, data: d.data, device: 'd');
    expect(() => CryptoCodec(key).decode(older), throwsA(isA<CryptoFailure>()), reason: 'modified is bound too');
    final moved = CloudDoc(table: d.table, uid: 'a2', modified: d.modified, isRemoved: false, enc: 1, data: d.data, device: 'd');
    expect(() => CryptoCodec(key).decode(moved), throwsA(isA<CryptoFailure>()));
  });
}
