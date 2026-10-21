import 'api_client.dart';
import 'api_contract.dart';
import 'models.dart';

String imageSource(dynamic value) =>
    value is Map ? value['src']?.toString() ?? '' : value?.toString() ?? '';

class LaravelApi implements ForeverApi {
  LaravelApi(this.client);
  final ApiClient client;
  Future<JsonMap>? _catalogRequest;
  String? _catalogLocale;
  Future<JsonMap> _catalog() {
    if (_catalogLocale != client.locale || _catalogRequest == null) {
      _catalogLocale = client.locale;
      _catalogRequest = client.get('/catalog').whenComplete(() {
        _catalogRequest = null;
      });
    }
    return _catalogRequest!;
  }

  Product product(JsonMap row, {String category = '', String? cartId}) =>
      Product(
          id: row['id'].toString(),
          name: row['name']?.toString() ?? '',
          categoryId: category,
          image: imageSource(row['image']),
          price: decimalValue(row['price'] ?? row['unitPrice']),
          pv: decimalValue(row['points']),
          gender: '',
          volume: row['subtitle']?.toString() ?? '',
          slug: row['slug']?.toString() ?? '',
          cartId: cartId,
          available: row['available'] != false &&
              row['inStock'] != false &&
              (row['price'] != null || row['unitPrice'] != null));
  @override
  Future<PayoutSummary> getPayouts({int? periodId}) async {
    final data = await client
        .get('/dashboard${periodId == null ? '' : '?period=$periodId'}');
    return PayoutSummary.fromJson(data);
  }

  @override
  Future<BalanceSummary> getBalance() async {
    final data = await client.get('/balance');
    return BalanceSummary(
        current: decimalValue(data['wallet']['balance']),
        gift: decimalValue(data['wallet']['gift_balance']),
        sent: decimalValue(data['summary']['expense']),
        received: decimalValue(data['summary']['income']),
        from: data['summary']['from'],
        to: data['summary']['to']);
  }

  @override
  Future<TransactionPage> getTransactions(
      {String? cursor, int limit = 10}) async {
    final query = Uri(queryParameters: {
      'limit': '$limit',
      if (cursor != null) 'cursor': cursor
    }).query;
    final data = await client.request('GET', '/transactions?$query');
    return TransactionPage(
        items: (data['data'] as List).map((raw) {
          final row = raw as JsonMap;
          final debit = row['direction'] == 'debit';
          return MoneyTransaction(
              id: '${row['id']}:${row['wallet']}',
              timestamp: DateTime.parse(row['occurred_at']).toLocal(),
              nameKey: switch (row['type']) {
                'order_payment' => 'commerce.order',
                'cashback_bonus' || 'cashback' => 'cabinet.bonuses.cashback',
                'invite_bonus' => 'cabinet.bonuses.invite',
                'binary_bonus' => 'cabinet.bonuses.step',
                'balance_top_up' => 'ui.topUpHistory',
                'legacy_import' => 'commerce.legacyImport',
                _ => row['description']?.toString() ??
                    row['counterparty']?['name']?.toString() ??
                    'system',
              },
              type: row['wallet'] == 'gift_balance'
                  ? TransactionType.gift
                  : row['counterparty']?['type'] == 'user'
                      ? TransactionType.partner
                      : TransactionType.system,
              amount: '${debit ? '-' : ''}${decimalValue(row['amount'])}',
              wallet: row['wallet']?.toString() ?? 'regular_balance',
              counterparty: row['counterparty']?['name']?.toString(),
              counterpartyId: row['counterparty']?['public_id']?.toString(),
              balanceBefore: row['balance_before']?.toString(),
              balanceAfter: row['balance_after']?.toString());
        }).toList(),
        nextCursor: data['meta']['next_cursor']);
  }

  @override
  Future<List<CatalogCategory>> getCategories() async {
    final data = await _catalog();
    return (data['categories'] as List)
        .map((row) => CatalogCategory(
            row['slug'], row['name'], imageSource(row['image'])))
        .toList();
  }

  @override
  Future<List<Product>> getProducts(
      {String? categoryId, String? search, String? gender}) async {
    const path = '/catalog/products';
    String? cursor;
    final items = <Product>[];
    do {
      final query = Uri(queryParameters: {
        'q': search ?? '',
        if (categoryId != null) 'category': categoryId,
        if (cursor != null) 'cursor': cursor,
      }).query;
      final data = await client.get('$path?$query');
      final page = data['products'] as JsonMap;
      items.addAll((page['data'] as List)
          .map((row) => product(row, category: categoryId ?? '')));
      final next = page['next_cursor'] as String?;
      if (next == cursor) break;
      cursor = next;
    } while (cursor != null);
    return items;
  }

  @override
  Future<List<Program>> getPrograms() async {
    final data = await _catalog();
    return (data['programs'] as List)
        .map((row) => Program(
            id: row['label'],
            code: row['code'],
            packageId: row['id'] as int?,
            slug: row['slug']?.toString() ?? '',
            pv: decimalValue(row['points']),
            months: row['months'],
            price: decimalValue(row['price'])))
        .toList();
  }

  @override
  Future<List<ProgramVariant>> getProgramVariants(String programId) async {
    final data =
        await client.get('/catalog/programs/${programId.toLowerCase()}');
    return (data['variants'] as List)
        .map((row) => ProgramVariant(
            id: row['id'].toString(),
            titleKey: row['name'],
            image: imageSource(row['image']),
            contents: const []))
        .toList();
  }
}
