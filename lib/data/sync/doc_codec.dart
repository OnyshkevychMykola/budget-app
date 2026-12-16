import 'dart:convert';

/// One synced row as stored in the cloud. The merge fields stay readable;
/// [data] holds the row, plain (`enc` 0) or encrypted (`enc` 1).
class CloudDoc {
  const CloudDoc({
    required this.table,
    required this.uid,
    required this.modified,
    required this.isRemoved,
    required this.enc,
    required this.data,
    required this.device,
    this.serverAt,
  });

  final String table, uid, modified, data, device;
  final bool isRemoved;
  final int enc;

  /// Set by the cloud when stored (monotonic per household).
  final int? serverAt;

  String get id => '$table~$uid';
}

/// Turns a row (SQL column → value) into [CloudDoc.data] and back.
abstract class DocCodec {
  int get enc;
  /// [table], [uid] and [modified] are the doc's readable fields; an
  /// encrypting codec binds the data to them.
  String encode(Map<String, Object?> row, {required String table, required String uid, required String modified});
  Map<String, Object?> decode(CloudDoc doc);
}

/// Step 1: the row as JSON.
class PlainCodec implements DocCodec {
  const PlainCodec();

  @override
  int get enc => 0;

  @override
  String encode(Map<String, Object?> row, {required String table, required String uid, required String modified}) =>
      jsonEncode(row);

  @override
  Map<String, Object?> decode(CloudDoc doc) => (jsonDecode(doc.data) as Map).cast<String, Object?>();
}
