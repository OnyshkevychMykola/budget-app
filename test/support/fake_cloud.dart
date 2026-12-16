import 'dart:async';

import 'package:obr_budget/data/sync/cloud_store.dart';
import 'package:obr_budget/data/sync/doc_codec.dart';

export 'package:obr_budget/data/sync/cloud_store.dart' show CloudCursor, CloudException, CloudStore;

/// In-memory [CloudStore]: assigns `serverAt` itself (like the server clock).
class FakeCloudStore implements CloudStore {
  final _docs = <String, CloudDoc>{};
  final _changes = StreamController<void>.broadcast();
  var _clock = 0;
  bool failNextPut = false;

  /// Fails the put that comes after this many successful ones.
  int? failNextPutAfter;
  int putCalls = 0;

  bool failNextClear = false;

  /// While set, reads wait for it (to hold a sync in flight).
  Completer<void>? gate;
  Future<void> _wait() async {
    if (gate != null) await gate!.future;
  }

  /// Ordered like the Firestore query: by server time, then doc id.
  List<CloudDoc> get docs => _docs.values.where((d) => d.table != 'meta').toList()..sort(_order);
  List<CloudDoc> get _all => _docs.values.toList()..sort(_order);
  static int _order(CloudDoc a, CloudDoc b) {
    final c = a.serverAt!.compareTo(b.serverAt!);
    return c != 0 ? c : a.id.compareTo(b.id);
  }

  @override
  Future<bool> isEmpty() async {
    await _wait();
    return _docs.isEmpty;
  }

  @override
  Future<void> put(List<CloudDoc> docs) async {
    if (docs.length > CloudStore.maxBatch) throw ArgumentError('max ${CloudStore.maxBatch} docs per put');
    putCalls++;
    if (failNextPutAfter != null) {
      if (failNextPutAfter == 0) {
        failNextPutAfter = null;
        throw const CloudException('fake failure');
      }
      failNextPutAfter = failNextPutAfter! - 1;
    }
    if (failNextPut) {
      failNextPut = false;
      throw const CloudException('fake failure');
    }
    // Like Firestore: every doc of one commit gets the same server time.
    final at = ++_clock;
    for (final d in docs) {
      _docs.remove(d.id);
      _docs[d.id] = CloudDoc(
          table: d.table, uid: d.uid, modified: d.modified, isRemoved: d.isRemoved,
          enc: d.enc, data: d.data, device: d.device, serverAt: at);
    }
    _changes.add(null);
  }

  @override
  Future<List<CloudDoc>> since(CloudCursor after, {int limit = CloudStore.maxBatch}) async {
    await _wait();
    return _sinceNow(after, limit);
  }

  List<CloudDoc> _sinceNow(CloudCursor after, int limit) => _all
      .where((d) => d.serverAt! > after.serverAt || (d.serverAt == after.serverAt && d.id.compareTo(after.id) > 0))
      .take(limit)
      .toList();

  @override
  Future<CloudDoc?> get(String id) async => _docs[id];

  @override
  Stream<void> changes() => _changes.stream;

  @override
  Future<void> clear() async {
    if (failNextClear) {
      failNextClear = false;
      throw const CloudException('fake failure');
    }
    _docs.clear();
    _changes.add(null);
  }
}
