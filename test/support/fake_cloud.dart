import 'dart:async';

import 'package:obr_budget/data/sync/cloud_store.dart';
import 'package:obr_budget/data/sync/doc_codec.dart';

export 'package:obr_budget/data/sync/cloud_store.dart' show CloudException, CloudStore;

/// In-memory [CloudStore]: assigns `serverAt` itself (like the server clock).
class FakeCloudStore implements CloudStore {
  final _docs = <String, CloudDoc>{};
  final _changes = StreamController<void>.broadcast();
  var _clock = 0;
  bool failNextPut = false;

  /// Fails the put that comes after this many successful ones.
  int? failNextPutAfter;
  int putCalls = 0;

  List<CloudDoc> get docs => _docs.values.toList()..sort((a, b) => a.serverAt!.compareTo(b.serverAt!));

  @override
  Future<bool> isEmpty() async => _docs.isEmpty;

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
    for (final d in docs) {
      _docs[d.id] = CloudDoc(
          table: d.table, uid: d.uid, modified: d.modified, isRemoved: d.isRemoved,
          enc: d.enc, data: d.data, device: d.device, serverAt: ++_clock);
    }
    _changes.add(null);
  }

  @override
  Future<List<CloudDoc>> since(int serverAt, {int limit = CloudStore.maxBatch}) async =>
      docs.where((d) => d.serverAt! > serverAt).take(limit).toList();

  @override
  Stream<void> changes() => _changes.stream;

  @override
  Future<void> clear() async {
    _docs.clear();
    _changes.add(null);
  }
}
