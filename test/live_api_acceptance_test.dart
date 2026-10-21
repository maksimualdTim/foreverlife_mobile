import 'package:flutter_test/flutter_test.dart';
import 'package:foreverlife_mobile/data/api_client.dart';
import 'package:foreverlife_mobile/data/laravel_api.dart';

class _PreviewTokenStore implements TokenStore {
  String? value;
  @override
  Future<String?> read() async => value;
  @override
  Future<void> write(String value) async {
    this.value = value;
  }

  @override
  Future<void> clear() async {
    value = null;
  }
}

void main() {
  test(
      'Flutter client reads and purchases through the live isolated Laravel API',
      () async {
    final store = _PreviewTokenStore();
    final client = ApiClient(
        store: store,
        baseUri: Uri.parse(const String.fromEnvironment('API_BASE_URL',
            defaultValue: 'http://127.0.0.1:8011')));
    addTearDown(client.close);
    final api = LaravelApi(client);
    await client.login('+998909991111', 'password');
    expect(client.hasSession, isTrue);
    expect(client.user?['publicId'], '99911111');
    expect((await api.getPayouts()).period, isNotNull);
    final startingBalance = (await api.getBalance()).current;
    final expectedMinor =
        BigInt.parse(startingBalance.replaceAll('.', '')) - BigInt.from(4500);
    final expectedBalance =
        '${expectedMinor ~/ BigInt.from(100)}.${(expectedMinor % BigInt.from(100)).toString().padLeft(2, '0')}';
    final products =
        await api.getProducts(categoryId: 'perfumery', search: 'AIRIA');
    expect(products.single.name, 'AIRIA');
    await client.request('POST', '/ru/cart', data: {
      'type': 'product_purchase',
      'product_id': int.parse(products.single.id),
      'quantity': 1,
    });
    final checkout = await client.get('/ru/checkout');
    expect(checkout['quote']['total'], '45.00');
    final order = await client.request('POST', '/ru/checkout', data: {
      'idempotency_key': checkout['idempotencyKey'],
      'wallet': 'regular_balance',
      'delivery_method': 'office_pickup',
      'region_id': (checkout['regions'] as List).first['id'],
    });
    expect(order['order']['total'], '45.00');
    expect((await api.getBalance()).current, expectedBalance);
    expect((await client.get('/orders'))['data'], isNotEmpty);
    expect((await api.getTransactions()).items, isNotEmpty);
    expect((await client.get('/ru/cart'))['quote']['lines'], isEmpty);
    await client.saveLocale('kk');
    final restored = ApiClient(store: store, baseUri: client.baseUri);
    addTearDown(restored.close);
    await restored.restore();
    expect(restored.locale, 'kk');
    expect((await restored.get('/auth/me'))['user']['publicId'], '99911111');
    await restored.logout();
    expect(restored.hasSession, isFalse);
    expect(restored.locale, 'kk');
  }, skip: !const bool.fromEnvironment('RUN_LIVE_API'));
}
