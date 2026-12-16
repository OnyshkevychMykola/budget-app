import 'package:flutter_test/flutter_test.dart';
import 'package:obr_budget/data/sync/doc_codec.dart';

import '../support/fake_cloud.dart';

CloudDoc doc(String uid, {String modified = '2026-12-01'}) =>
    CloudDoc(table: 'accounts', uid: uid, modified: modified, isRemoved: false, enc: 0, data: '{}', device: 'a');

void main() {
  test('put stamps increasing serverAt; since pages in order', () async {
    final c = FakeCloudStore();
    expect(await c.isEmpty(), isTrue);
    await c.put([doc('a'), doc('b')]);
    await c.put([doc('c')]);
    expect(await c.isEmpty(), isFalse);
    final all = await c.since(CloudCursor.start);
    expect(all.map((d) => d.uid), ['a', 'b', 'c']);
    expect(all.map((d) => d.serverAt), [1, 1, 2], reason: 'one commit, one server time');
    expect((await c.since(CloudCursor(1, 'accounts~a'), limit: 1)).map((d) => d.uid), ['b']);
  });

  test('re-putting a doc replaces it and moves it to the end', () async {
    final c = FakeCloudStore();
    await c.put([doc('a'), doc('b')]);
    await c.put([doc('a', modified: '2026-12-09')]);
    final all = await c.since(CloudCursor.start);
    expect(all.map((d) => d.uid), ['b', 'a']);
    expect(all.last.modified, '2026-12-09');
  });

  test('a failed put changes nothing; put is limited to 500 docs', () async {
    final c = FakeCloudStore()..failNextPut = true;
    await expectLater(c.put([doc('a')]), throwsA(isA<CloudException>()));
    expect(await c.isEmpty(), isTrue);
    expect(c.putCalls, 1);
    expect(() => c.put([for (var i = 0; i < 501; i++) doc('$i')]), throwsArgumentError);
  });

  test('changes fires after a put; clear empties the store', () async {
    final c = FakeCloudStore();
    var fired = 0;
    final sub = c.changes().listen((_) => fired++);
    await c.put([doc('a')]);
    await Future<void>.delayed(Duration.zero);
    expect(fired, 1);
    await c.clear();
    expect(await c.isEmpty(), isTrue);
    await sub.cancel();
  });
}
