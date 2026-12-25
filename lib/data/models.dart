typedef DomainJson = Map<String, dynamic>;

String decimalValue(dynamic value) => value?.toString() ?? '0.00';

class PayoutPeriod {
  const PayoutPeriod(
      {required this.id,
      required this.year,
      required this.month,
      required this.startsAt,
      required this.endsAt,
      required this.status});
  factory PayoutPeriod.fromJson(DomainJson json) => PayoutPeriod(
      id: json['id'] as int,
      year: json['year'] as int,
      month: json['month'] as int,
      startsAt: DateTime.parse(json['starts_at']),
      endsAt: DateTime.parse(json['ends_at']),
      status: json['status'] as String);
  final int id, year, month;
  final DateTime startsAt, endsAt;
  final String status;
}

class PayoutActivity {
  const PayoutActivity(
      {this.active = false,
      this.program = 'A',
      this.personal = '0.00',
      this.personalWithoutUpgrade = '0.00',
      this.left = '0.00',
      this.right = '0.00',
      this.leftWithoutUpgrade = '0.00',
      this.rightWithoutUpgrade = '0.00',
      this.expiresAt,
      this.recalculatedAt});
  factory PayoutActivity.fromJson(DomainJson json) => PayoutActivity(
      active: json['is_active'] == true,
      program: json['program']?.toString() ?? 'A',
      personal: decimalValue(json['personal_pv']),
      personalWithoutUpgrade: decimalValue(json['personal_pv_without_upgrade']),
      left: decimalValue(json['left_pv']),
      right: decimalValue(json['right_pv']),
      leftWithoutUpgrade: decimalValue(json['left_pv_without_upgrade']),
      rightWithoutUpgrade: decimalValue(json['right_pv_without_upgrade']),
      expiresAt: DateTime.tryParse(json['expires_at']?.toString() ?? ''),
      recalculatedAt:
          DateTime.tryParse(json['recalculated_at']?.toString() ?? ''));
  final bool active;
  final String program,
      personal,
      personalWithoutUpgrade,
      left,
      right,
      leftWithoutUpgrade,
      rightWithoutUpgrade;
  final DateTime? expiresAt, recalculatedAt;
}

class RankVolumes {
  const RankVolumes(
      {required this.left,
      required this.right,
      required this.leftWithoutUpgrade,
      required this.rightWithoutUpgrade});
  factory RankVolumes.fromJson(DomainJson json) => RankVolumes(
      left: decimalValue(json['left_volume_with_upgrade']),
      right: decimalValue(json['right_volume_with_upgrade']),
      leftWithoutUpgrade: decimalValue(json['left_volume_without_upgrade']),
      rightWithoutUpgrade: decimalValue(json['right_volume_without_upgrade']));
  final String left, right, leftWithoutUpgrade, rightWithoutUpgrade;
}

/// All financial totals and eligibility values come from Laravel as exact decimals.
class PayoutSummary {
  const PayoutSummary(
      {required this.expected,
      required this.gift,
      required this.cashback,
      required this.invite,
      required this.step,
      this.pool = '0.00',
      required this.leftVolume,
      required this.rightVolume,
      this.localTotal = '0',
      this.currency = 'UZS',
      this.regularBalance = '0.00',
      this.giftBalance = '0.00',
      this.remainingPv = '0.00',
      this.matchedPv = '0.00',
      this.rankCode = 'none',
      this.publicId = '',
      this.source = 'projection',
      this.period,
      this.periods = const [],
      this.isCurrent = true,
      this.activity = const PayoutActivity(),
      this.rankVolumes});
  factory PayoutSummary.fromJson(DomainJson response) {
    final json = response['payouts'] as DomainJson;
    final bonuses = json['bonuses'] as DomainJson;
    final activity =
        PayoutActivity.fromJson(json['activity'] as DomainJson? ?? {});
    return PayoutSummary(
        expected: decimalValue(json['total']),
        gift: decimalValue(bonuses['cashback']),
        cashback: decimalValue(bonuses['cashback']),
        invite: decimalValue(bonuses['invite']),
        step: decimalValue(bonuses['binary']),
        pool: decimalValue(bonuses['pool']),
        leftVolume: activity.left,
        rightVolume: activity.right,
        localTotal: decimalValue(json['localTotal']),
        currency: response['region']?['currency']?.toString() ?? 'UZS',
        regularBalance: decimalValue(json['wallets']?['regular_balance']),
        giftBalance: decimalValue(json['wallets']?['gift_balance']),
        remainingPv: decimalValue(json['remainingPv']),
        matchedPv: decimalValue(json['matchedPv']),
        rankCode: json['rankCode']?.toString() ?? 'none',
        publicId: response['user']?['publicId']?.toString() ?? '',
        source: bonuses['source']?.toString() ?? 'projection',
        period: json['period'] == null
            ? null
            : PayoutPeriod.fromJson(json['period']),
        periods: (json['periods'] as List? ?? [])
            .map((row) => PayoutPeriod.fromJson(row))
            .toList(),
        isCurrent: json['isCurrent'] == true,
        activity: activity,
        rankVolumes: json['rankVolumes'] == null
            ? null
            : RankVolumes.fromJson(json['rankVolumes']));
  }
  final String expected,
      gift,
      cashback,
      invite,
      step,
      pool,
      leftVolume,
      rightVolume,
      localTotal,
      currency,
      regularBalance,
      giftBalance,
      remainingPv,
      matchedPv,
      rankCode,
      publicId,
      source;
  final PayoutPeriod? period;
  final List<PayoutPeriod> periods;
  final bool isCurrent;
  final PayoutActivity activity;
  final RankVolumes? rankVolumes;
}

class BalanceSummary {
  const BalanceSummary(
      {required this.current,
      required this.gift,
      required this.sent,
      required this.received,
      this.from = '',
      this.to = ''});
  final String current, gift, sent, received, from, to;
}

enum TransactionType { system, partner, gift, bonus }

class MoneyTransaction {
  const MoneyTransaction(
      {required this.id,
      required this.timestamp,
      required this.nameKey,
      required this.type,
      required this.amount,
      this.counterparty,
      this.counterpartyId,
      this.wallet = 'regular_balance',
      this.balanceBefore,
      this.balanceAfter});
  final String id, nameKey;
  final DateTime timestamp;
  final TransactionType type;

  /// Positive = income; negative = outcome.
  final String amount;
  final String wallet;
  final String? counterparty, counterpartyId, balanceBefore, balanceAfter;
  bool get incoming => !amount.startsWith('-');
  String get magnitude => amount.replaceFirst(RegExp(r'^[+-]'), '');
}

class TransactionPage {
  const TransactionPage({required this.items, required this.nextCursor});
  final List<MoneyTransaction> items;
  final String? nextCursor;
}

class CatalogCategory {
  const CatalogCategory(this.id, this.titleKey, this.image);
  final String id, titleKey, image;
}

class Product {
  const Product(
      {required this.id,
      required this.name,
      required this.categoryId,
      required this.image,
      required this.price,
      required this.pv,
      required this.gender,
      this.volume = '',
      this.slug = '',
      this.cartId,
      this.available = true});
  final String id, name, categoryId, image, gender, volume, slug;
  final String? cartId;
  final bool available;
  final String price, pv;
}

class Program {
  const Program(
      {required this.id,
      required this.pv,
      required this.months,
      required this.price,
      this.code = '',
      this.packageId,
      this.slug = ''});
  final String id, code, slug;
  final int? packageId;
  final int months;
  final String pv, price;
}

class ProgramVariant {
  const ProgramVariant(
      {required this.id,
      required this.titleKey,
      required this.image,
      required this.contents});
  final String id, titleKey, image;
  final List<String> contents;
}

class CartLine {
  const CartLine({required this.product, required this.quantity});
  final Product product;
  final int quantity;
  CartLine copyWith({int? quantity}) =>
      CartLine(product: product, quantity: quantity ?? this.quantity);
}

class OrderLine {
  OrderLine.fromJson(DomainJson json)
      : name = json['name']?.toString() ?? '',
        type = json['type']?.toString() ?? '',
        image = json['image']?.toString(),
        quantity = json['quantity'] as int? ?? 0,
        price = decimalValue(json['original_price']),
        total = decimalValue(json['line_total']),
        pv = decimalValue(json['pv']),
        activation =
            Map<String, dynamic>.from(json['activation'] as Map? ?? {}),
        contents = (json['contents'] as List? ?? [])
            .map((row) => '${row['name'] ?? ''} ×${row['quantity'] ?? 0}')
            .toList();
  final String name, type, price, total, pv;
  final String? image;
  final int quantity;
  final DomainJson activation;
  final List<String> contents;
}

class OrderDetails {
  OrderDetails.fromJson(DomainJson json)
      : publicId = json['public_id']?.toString() ?? '',
        status = json['status']?.toString() ?? '',
        type = json['type']?.toString() ?? '',
        wallet = json['wallet']?.toString() ?? '',
        total = decimalValue(json['total']),
        localTotal = decimalValue(json['original_total']),
        rate = decimalValue(json['exchange_rate']),
        pv = decimalValue(json['pv']),
        currency = json['currency']?.toString() ?? '',
        deliveryMethod = json['delivery_method']?.toString() ?? '',
        delivery = (json['delivery_snapshot'] as Map? ?? {})
            .values
            .where((value) => value != null && value.toString().isNotEmpty)
            .map((value) => value.toString())
            .join(', '),
        createdAt = DateTime.tryParse(json['created_at']?.toString() ?? ''),
        convertedAt = DateTime.tryParse(json['converted_at']?.toString() ?? ''),
        deliveredAt = DateTime.tryParse(json['delivered_at']?.toString() ?? ''),
        items = (json['items'] as List? ?? [])
            .map((row) => OrderLine.fromJson(row))
            .toList();
  final String publicId,
      status,
      type,
      wallet,
      total,
      localTotal,
      rate,
      pv,
      currency,
      deliveryMethod,
      delivery;
  final DateTime? createdAt, convertedAt, deliveredAt;
  final List<OrderLine> items;
}
