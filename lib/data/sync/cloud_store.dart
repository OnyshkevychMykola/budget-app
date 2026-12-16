import 'doc_codec.dart';

/// A cloud call that failed (network, permissions); nothing was written.
class CloudException implements Exception {
  const CloudException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Position in the household's change feed: server time, then doc id. Docs
/// of one commit share a server time, so the id breaks ties.
class CloudCursor {
  const CloudCursor(this.serverAt, this.id);
  final int serverAt;
  final String id;

  static const start = CloudCursor(0, '');

  String encode() => '$serverAt|$id';
  static CloudCursor decode(String? s) {
    final i = s?.indexOf('|') ?? -1;
    if (s == null || i < 0) return start;
    return CloudCursor(int.tryParse(s.substring(0, i)) ?? 0, s.substring(i + 1));
  }
}

/// One household's rows in the cloud.
abstract class CloudStore {
  Future<bool> isEmpty();

  /// Stores up to [maxBatch] docs at once, all or nothing; each gets a new
  /// `serverAt`. Throws [CloudException] on failure.
  Future<void> put(List<CloudDoc> docs);

  /// Docs after [after] in (serverAt, id) order, read from the server.
  Future<List<CloudDoc>> since(CloudCursor after, {int limit = maxBatch});

  Future<CloudDoc?> get(String id);

  /// Fires when the household's docs change (e.g. the other phone pushed).
  Stream<void> changes();

  /// Removes every doc of the household.
  Future<void> clear();

  static const maxBatch = 500;
}
