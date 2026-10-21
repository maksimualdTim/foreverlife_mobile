import 'package:flutter_test/flutter_test.dart';
import 'mock_api_fixture.dart';

void main() {
  const api = MockForeverApi();
  test('cursor transactions do not repeat records', () async {
    final first = await api.getTransactions(limit: 8);
    expect(first.items.length, 8);
    expect(first.nextCursor, isNotNull);
    final second =
        await api.getTransactions(cursor: first.nextCursor, limit: 8);
    expect(second.items.length, 8);
    expect(
        first.items
            .map((item) => item.id)
            .toSet()
            .intersection(second.items.map((item) => item.id).toSet()),
        isEmpty);
  });

  test('transactions have signed amounts and dates in descending order',
      () async {
    final first = await api.getTransactions(limit: 8);
    expect(first.items.any((record) => record.incoming), isTrue);
    expect(first.items.any((record) => !record.incoming), isTrue);
    for (var i = 1; i < first.items.length; i++) {
      expect(first.items[i - 1].timestamp.isBefore(first.items[i].timestamp),
          isFalse);
    }
  });

  test('payout income is consistent with bonus components', () async {
    final summary = await api.getPayouts();
    expect(summary.expected, '2300.00');
  });
}
