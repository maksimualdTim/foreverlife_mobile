import 'dart:convert';
import 'package:foreverlife_mobile/data/api_contract.dart';
import 'package:foreverlife_mobile/data/models.dart';

class MockForeverApi implements ForeverApi {
  const MockForeverApi();

  Future<T> _mock<T>(T value) async {
    await Future<void>.delayed(const Duration(milliseconds: 170));
    return value;
  }

  @override
  Future<PayoutSummary> getPayouts({int? periodId}) =>
      _mock(const PayoutSummary(
        expected: '2300.00',
        gift: '500.00',
        cashback: '500.00',
        invite: '20.00',
        step: '1780.00',
        leftVolume: '1000.00',
        rightVolume: '2000.00',
      ));

  @override
  Future<BalanceSummary> getBalance() => _mock(const BalanceSummary(
        current: '0.00',
        gift: '0.00',
        sent: '380.00',
        received: '1480.00',
      ));

  static final List<MoneyTransaction> _transactions =
      List<MoneyTransaction>.generate(37, (i) {
    const kinds = <TransactionType>[
      TransactionType.bonus,
      TransactionType.partner,
      TransactionType.system,
      TransactionType.partner,
      TransactionType.gift,
      TransactionType.system,
      TransactionType.bonus,
      TransactionType.partner,
    ];
    const titleKeys = <String>[
      'txCashback',
      'txReceived',
      'txPurchase',
      'txSent',
      'txGift',
      'txDeposit',
      'txStep',
      'txInvite',
    ];
    const amounts = <int>[65, 120, -75, -30, 40, 200, 180, 20];
    final dayOffset = i ~/ 4;
    return MoneyTransaction(
      id: 'txn_${1000 - i}',
      timestamp: DateTime(2026, 10, 17 - dayOffset, 16 - (i % 4), 15),
      nameKey: titleKeys[i % titleKeys.length],
      type: kinds[i % kinds.length],
      amount: amounts[i % amounts.length].toString(),
    );
  });

  @override
  Future<TransactionPage> getTransactions(
      {String? cursor, int limit = 10}) async {
    // Cursor contains the last item ID, not an offset. The client treats it as opaque.
    var start = 0;
    if (cursor != null) {
      try {
        final lastId =
            utf8.decode(base64Url.decode(base64Url.normalize(cursor)));
        final lastIndex = _transactions.indexWhere((item) => item.id == lastId);
        if (lastIndex == -1) throw const FormatException('Unknown cursor');
        start = lastIndex + 1;
      } on FormatException {
        throw const FormatException('Invalid transaction cursor');
      }
    }
    final end = (start + limit).clamp(0, _transactions.length).toInt();
    final items = _transactions.sublist(start, end);
    final next = end >= _transactions.length || items.isEmpty
        ? null
        : base64Url.encode(utf8.encode(items.last.id));
    return _mock(TransactionPage(items: items, nextCursor: next));
  }

  static const categories = <CatalogCategory>[
    CatalogCategory('perfumery', 'perfumery', 'category_perfume.jpg'),
    CatalogCategory('face', 'face', 'category_face.jpg'),
    CatalogCategory('hair', 'hair', 'category_hair.jpg'),
    CatalogCategory('health', 'health', 'category_health.jpg'),
  ];

  @override
  Future<List<CatalogCategory>> getCategories() => _mock(categories);

  static const products = <Product>[
    Product(
        id: 'eclat',
        name: 'Éclat',
        categoryId: 'perfumery',
        image: 'eclat.jpg',
        price: '390000',
        pv: '25',
        gender: 'women'),
    Product(
        id: 'rose',
        name: 'Velvet Rose',
        categoryId: 'perfumery',
        image: 'rose.jpg',
        price: '420000',
        pv: '28',
        gender: 'women'),
    Product(
        id: 'noir',
        name: 'Noir',
        categoryId: 'perfumery',
        image: 'noir.jpg',
        price: '450000',
        pv: '30',
        gender: 'men'),
    Product(
        id: 'pure',
        name: 'Pure',
        categoryId: 'perfumery',
        image: 'pure.jpg',
        price: '360000',
        pv: '23',
        gender: 'unisex'),
    Product(
        id: 'serum',
        name: 'Forever Serum',
        categoryId: 'face',
        image: 'category_face.jpg',
        price: '270000',
        pv: '20',
        gender: 'unisex'),
    Product(
        id: 'cream',
        name: 'Forever Cream',
        categoryId: 'face',
        image: 'kit_face.jpg',
        price: '290000',
        pv: '21',
        gender: 'unisex'),
    Product(
        id: 'hairkit',
        name: 'Hair Repair',
        categoryId: 'hair',
        image: 'category_hair.jpg',
        price: '310000',
        pv: '22',
        gender: 'unisex'),
    Product(
        id: 'vitamins',
        name: 'Vita Complex',
        categoryId: 'health',
        image: 'category_health.jpg',
        price: '240000',
        pv: '17',
        gender: 'unisex'),
  ];

  @override
  Future<List<Product>> getProducts(
      {String? categoryId, String? search, String? gender}) {
    final matches = products.where((product) {
      if (categoryId != null && product.categoryId != categoryId) return false;
      if (gender != null && gender != 'all' && product.gender != gender) {
        return false;
      }
      if (search != null &&
          search.trim().isNotEmpty &&
          !product.name.toLowerCase().contains(search.trim().toLowerCase())) {
        return false;
      }
      return true;
    }).toList();
    return _mock(matches);
  }

  static const programs = <Program>[
    Program(id: 'PRO', pv: '250', months: 8, price: '2500000'),
    Program(id: 'ELITE', pv: '500', months: 18, price: '5000000'),
  ];

  @override
  Future<List<Program>> getPrograms() => _mock(programs);

  static const variants = <ProgramVariant>[
    ProgramVariant(
        id: 'perfume',
        titleKey: 'onlyPerfume',
        image: 'kit_perfume.jpg',
        contents: ['Éclat', 'Velvet Rose']),
    ProgramVariant(
        id: 'perfume_face',
        titleKey: 'perfumeFace',
        image: 'kit_mixed_face.jpg',
        contents: ['Éclat', 'cream', 'serum']),
    ProgramVariant(
        id: 'face',
        titleKey: 'onlyFace',
        image: 'kit_face.jpg',
        contents: ['cream', 'serum']),
    ProgramVariant(
        id: 'perfume_hair',
        titleKey: 'perfumeHair',
        image: 'kit_hair.jpg',
        contents: ['Éclat', 'Hair Repair']),
    ProgramVariant(
        id: 'health',
        titleKey: 'health',
        image: 'kit_health.jpg',
        contents: ['vitamins', 'collagen']),
    ProgramVariant(
        id: 'health_face',
        titleKey: 'healthCare',
        image: 'kit_health_face.jpg',
        contents: ['vitamins', 'collagen', 'serum', 'cream']),
  ];

  @override
  Future<List<ProgramVariant>> getProgramVariants(String programId) =>
      _mock(variants);
}
