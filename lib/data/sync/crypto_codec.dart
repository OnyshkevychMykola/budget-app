import 'dart:convert';
import 'dart:isolate';
import 'dart:math';

import 'package:cryptography/cryptography.dart';
import 'package:cryptography/dart.dart';

import 'doc_codec.dart';

/// The doc cannot be decrypted: wrong key (password changed) or damaged.
class CryptoFailure implements Exception {
  const CryptoFailure();

  @override
  String toString() => 'CryptoFailure';
}

/// 256-bit key from the household password (Argon2id). The salt is tied to
/// the household, so the same password gives different keys per household.
Future<List<int>> deriveKey(String password, String householdId, {int memory = 65536, int iterations = 3}) async {
  final algo = DartArgon2id(parallelism: 1, memory: memory, iterations: iterations, hashLength: 32);
  final key = await algo.deriveKey(
    secretKey: SecretKey(utf8.encode(password)),
    nonce: utf8.encode('obrbudget:$householdId'),
  );
  return key.extractBytes();
}

/// [deriveKey] off the UI thread (Argon2id with 64 MiB takes seconds on a phone).
Future<List<int>> deriveKeyInBackground(String password, String householdId, {int memory = 65536, int iterations = 3}) =>
    Isolate.run(() => deriveKey(password, householdId, memory: memory, iterations: iterations));

/// Step 2: AES-256-GCM, random 12-byte nonce, `data = base64(nonce|cipher|tag)`,
/// bound to `table~uid~modified` so a doc cannot be moved or replayed under
/// another id or stamp.
class CryptoCodec implements DocCodec {
  CryptoCodec(List<int> key) : _key = SecretKeyData(key);

  final SecretKeyData _key;
  static final _aes = DartAesGcm.with256bits();
  static final _random = Random.secure();

  @override
  int get enc => 1;

  @override
  String encode(Map<String, Object?> row, {required String table, required String uid, required String modified}) {
    final nonce = List<int>.generate(12, (_) => _random.nextInt(256));
    final box = _aes.encryptSync(utf8.encode(jsonEncode(row)),
        secretKeyData: _key, nonce: nonce, aad: utf8.encode('$table~$uid~$modified'));
    return base64.encode(box.concatenation());
  }

  @override
  Map<String, Object?> decode(CloudDoc doc) {
    try {
      final box = SecretBox.fromConcatenation(base64.decode(doc.data), nonceLength: 12, macLength: 16);
      final clear = _aes.decryptSync(box, secretKeyData: _key, aad: utf8.encode('${doc.table}~${doc.uid}~${doc.modified}'));
      return (jsonDecode(utf8.decode(clear)) as Map).cast<String, Object?>();
    } catch (_) {
      throw const CryptoFailure();
    }
  }
}
