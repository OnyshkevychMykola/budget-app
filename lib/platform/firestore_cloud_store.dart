import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../data/sync/cloud_store.dart';
import '../data/sync/doc_codec.dart';

/// [CloudStore] over `households/{household}/rows`. Reads go to the server
/// (the app's own database is the offline copy); calls time out instead of
/// hanging while offline.
class FirestoreCloudStore implements CloudStore {
  FirestoreCloudStore(String household, [FirebaseFirestore? db])
      : _rows = (db ?? FirebaseFirestore.instance).collection('households').doc(household).collection('rows'),
        _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;
  final CollectionReference<Map<String, dynamic>> _rows;
  static const _timeout = Duration(seconds: 30);
  static const _server = GetOptions(source: Source.server);

  Future<T> _call<T>(Future<T> Function() f) async {
    try {
      return await f().timeout(_timeout);
    } on TimeoutException {
      throw const CloudException("немає з'єднання");
    } on FirebaseException catch (e) {
      throw CloudException(e.message ?? e.code);
    }
  }

  static CloudDoc _doc(QueryDocumentSnapshot<Map<String, dynamic>> s) => _fromMap(s.data());

  static CloudDoc _fromMap(Map<String, dynamic> d) => CloudDoc(
        table: d['table'] as String,
        uid: d['uid'] as String,
        modified: d['modified'] as String,
        isRemoved: d['isRemoved'] as bool? ?? false,
        enc: d['enc'] as int? ?? 0,
        data: d['data'] as String,
        device: d['device'] as String? ?? '',
        serverAt: (d['serverAt'] as Timestamp?)?.microsecondsSinceEpoch,
      );

  @override
  Future<bool> isEmpty() => _call(() async => (await _rows.limit(1).get(_server)).docs.isEmpty);

  @override
  Future<void> put(List<CloudDoc> docs) => _call(() {
        if (docs.length > CloudStore.maxBatch) throw ArgumentError('max ${CloudStore.maxBatch} docs per put');
        final batch = _db.batch();
        for (final d in docs) {
          batch.set(_rows.doc(d.id), {
            'table': d.table,
            'uid': d.uid,
            'modified': d.modified,
            'isRemoved': d.isRemoved,
            'enc': d.enc,
            'data': d.data,
            'device': d.device,
            'serverAt': FieldValue.serverTimestamp(),
          });
        }
        return batch.commit();
      });

  @override
  Future<List<CloudDoc>> since(CloudCursor after, {int limit = CloudStore.maxBatch}) => _call(() async {
        var q = _rows.orderBy('serverAt').orderBy(FieldPath.documentId).limit(limit);
        if (after.serverAt > 0) {
          q = q.startAfter([Timestamp.fromMicrosecondsSinceEpoch(after.serverAt), after.id]);
        }
        return [for (final s in (await q.get(_server)).docs) _doc(s)];
      });

  @override
  Future<CloudDoc?> get(String id) => _call(() async {
        final s = await _rows.doc(id).get(_server);
        return s.exists ? _fromMap(s.data()!) : null;
      });

  @override
  Stream<void> changes() => _rows
      .orderBy('serverAt', descending: true)
      .limit(1)
      .snapshots()
      .where((s) => !s.metadata.hasPendingWrites && !s.metadata.isFromCache)
      .skip(1) // the first snapshot is the current state, not a change
      .map((_) {});

  @override
  Future<void> clear() => _call(() async {
        while (true) {
          final page = await _rows.limit(CloudStore.maxBatch).get(_server);
          if (page.docs.isEmpty) return;
          final batch = _db.batch();
          for (final s in page.docs) {
            batch.delete(s.reference);
          }
          await batch.commit();
        }
      });
}
