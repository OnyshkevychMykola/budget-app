import 'doc_codec.dart';

/// A cloud call that failed (network, permissions); nothing was written.
class CloudException implements Exception {
  const CloudException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// One household's rows in the cloud.
abstract class CloudStore {
  Future<bool> isEmpty();

  /// Stores up to [maxBatch] docs at once, all or nothing; each gets a new
  /// `serverAt`. Throws [CloudException] on failure.
  Future<void> put(List<CloudDoc> docs);

  /// Docs with `serverAt` greater than [serverAt], oldest first.
  Future<List<CloudDoc>> since(int serverAt, {int limit = maxBatch});

  /// Fires when the household's docs change (e.g. the other phone pushed).
  Stream<void> changes();

  /// Removes every doc of the household.
  Future<void> clear();

  static const maxBatch = 500;
}
