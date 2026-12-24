import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/program_name.dart';
import '../core/app_state.dart';
import '../core/l10n.dart';
import '../core/theme.dart';
import '../data/api_client.dart';
import '../data/laravel_api.dart';
import '../data/models.dart';
import '../widgets/ui.dart';
import '../widgets/partner_suggest.dart';

Future<void> openExternal(String value) async {
  final url = Uri.parse(value);
  if (url.scheme != 'https' && url.scheme != 'http') {
    throw const ApiException(400, 'Invalid link.');
  }
  await const MethodChannel('foreverlife/links')
      .invokeMethod<void>('open', value);
}

ApiClient clientOf(BuildContext context) => AppScope.watch(context).client!;

class ApiPage extends StatefulWidget {
  const ApiPage(
      {super.key,
      required this.path,
      required this.title,
      this.subtitle,
      required this.onMenu,
      this.loader,
      required this.builder});
  final String path, title;
  final String? subtitle;
  final VoidCallback onMenu;
  final Future<JsonMap> Function(ApiClient)? loader;
  final List<Widget> Function(BuildContext, JsonMap, VoidCallback) builder;
  @override
  State<ApiPage> createState() => _ApiPageState();
}

class _ApiPageState extends State<ApiPage> {
  Future<JsonMap>? pending;
  String? locale;
  String? loadedPath;
  Future<JsonMap> load() {
    locale = AppScope.watch(context).language.name;
    loadedPath = widget.path;
    return widget.loader?.call(clientOf(context)) ??
        clientOf(context).get(widget.path);
  }

  void reload() => setState(() {
        pending = load();
      });
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final language = AppScope.watch(context).language;
    if (pending == null ||
        locale != language.name ||
        loadedPath != widget.path) {
      locale = language.name;
      pending = load();
    }
  }

  @override
  void didUpdateWidget(covariant ApiPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.path != widget.path) reload();
  }

  @override
  Widget build(BuildContext context) => Material(
      key: const ValueKey('api-page-surface'),
      color: C.bg,
      child: Column(children: [
        AppTopBar(onMenu: widget.onMenu),
        Expanded(
            child: FutureBuilder<JsonMap>(
                future: pending,
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return Center(
                        child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(snapshot.error.toString(),
                                      textAlign: TextAlign.center),
                                  const SizedBox(height: 12),
                                  TextButton(
                                      onPressed: reload,
                                      child: Text(tr(context, 'retry'))),
                                ])));
                  }
                  if (!snapshot.hasData) {
                    return const Center(
                        child: CircularProgressIndicator(color: C.purple));
                  }
                  return RefreshIndicator(
                      onRefresh: () async {
                        reload();
                        await pending;
                      },
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                        children: [
                          if (Navigator.of(context).canPop())
                            BackLabel(labelKey: 'backToShop'),
                          ScreenTitle(widget.title, subtitle: widget.subtitle),
                          ...widget.builder(context, snapshot.data!, reload)
                        ],
                      ));
                })),
      ]));
}

Widget field(
        BuildContext context, String label, TextEditingController controller,
        {bool secret = false,
        TextInputType? keyboard,
        String? errorText,
        ValueChanged<String>? onChanged,
        bool enabled = true}) =>
    Padding(
        key: ObjectKey(controller),
        padding: const EdgeInsets.only(bottom: 14),
        child: TextField(
            controller: controller,
            obscureText: secret,
            keyboardType: keyboard,
            enabled: enabled,
            onChanged: onChanged,
            decoration: InputDecoration(
                labelText: label, errorText: errorText, errorMaxLines: 5),
            autocorrect: !secret,
            enableSuggestions: !secret));
void notice(BuildContext context, Object error) =>
    showNotice(context, message: error.toString());

class ServerProductScreen extends StatelessWidget {
  const ServerProductScreen(
      {super.key, required this.product, required this.onMenu});
  final Product product;
  final VoidCallback onMenu;
  @override
  Widget build(BuildContext context) => ApiPage(
      path: '/catalog/products/${product.slug}',
      title: product.name,
      onMenu: onMenu,
      builder: (context, data, reload) {
        final item = data['product'] as JsonMap;
        return [
          SizedBox(
              height: 280,
              child: PageView(
                  children: [
                (item['images'] as List)
                    .map(
                        (image) => ProductPicture(filename: imageSource(image)))
                    .toList()
              ].expand((x) => x).toList())),
          const SizedBox(height: 16),
          WhiteCard(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text('${item['price'] ?? '—'} ${data['region']['currency']}',
                    style: Theme.of(context).textTheme.headlineMedium),
                Text('${item['points'] ?? '—'} Б',
                    style: const TextStyle(color: C.purple)),
                const SizedBox(height: 12),
                Text(item['description']
                        ?.toString()
                        .replaceAll(RegExp(r'</p>|<br\s*/?>|</li>'), '\n')
                        .replaceAll(RegExp('<[^>]*>'), '') ??
                    ''),
              ])),
          for (final section in item['sections'] as List? ?? []) ...[
            const SizedBox(height: 12),
            WhiteCard(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text(section['title']?.toString() ?? '',
                      style: Theme.of(context).textTheme.titleMedium),
                  Text((section['content'] ?? section['text'] ?? '')
                      .toString()
                      .replaceAll(RegExp(r'</p>|<br\s*/?>|</li>'), '\n')
                      .replaceAll(RegExp('<[^>]*>'), '')),
                ])),
          ],
          const SizedBox(height: 16),
          PrimaryButton(
              label: tr(context, 'addToCart'),
              onTap: item['inStock'] != true
                  ? null
                  : () async {
                      try {
                        await AppScope.watch(context).addToCart(product);
                        if (context.mounted) {
                          notice(context, tr(context, 'addedToCart'));
                        }
                      } catch (error) {
                        if (context.mounted) notice(context, error);
                      }
                    }),
        ];
      });
}

/// Warns that the package being bought extends or lowers the running one. The
/// text comes from the server.
class PackageNotice extends StatelessWidget {
  const PackageNotice(this.notice, {super.key});
  final dynamic notice;
  @override
  Widget build(BuildContext context) => notice == null
      ? const SizedBox.shrink()
      : Container(
          width: double.infinity,
          margin: const EdgeInsets.only(top: 12),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
              color: notice['type'] == 'downgrade'
                  ? const Color(0xFFFEF2F2)
                  : const Color(0xFFFFFBEB),
              borderRadius: BorderRadius.circular(12)),
          child: Text(notice['message'].toString(),
              style: TextStyle(
                  color: notice['type'] == 'downgrade'
                      ? const Color(0xFF991B1B)
                      : const Color(0xFF78350F))));
}

class ServerProgramVariantScreen extends StatelessWidget {
  const ServerProgramVariantScreen(
      {super.key,
      required this.onMenu,
      required this.program,
      required this.variant});
  final VoidCallback onMenu;
  final Program program;
  final ProgramVariant variant;
  @override
  Widget build(BuildContext context) => ApiPage(
      path:
          '/catalog/programs/${program.id.toLowerCase()}/variants/${variant.id}',
      title: variant.titleKey,
      onMenu: onMenu,
      builder: (context, data, reload) {
        final item = data['variant'] as JsonMap;
        // On a running PRO an ELITE set is sold only as an upgrade; the server
        // puts the upgrade in the cart instead of the full-price set.
        final upgrade = data['upgrade'] as JsonMap?;
        final upgradeOnly = data['upgradeOnly'] == true;
        final expires =
            DateTime.tryParse(upgrade?['expiresAt']?.toString() ?? '');
        return [
          ProductPicture(filename: imageSource(item['image']), height: 240),
          const SizedBox(height: 16),
          if (upgrade != null)
            Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(tr(context, 'commerce.additionalProducts'),
                    style: Theme.of(context).textTheme.titleMedium)),
          for (final content in (upgrade ?? item)['contents'] as List)
            WhiteCard(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                    leading: SizedBox(
                        width: 50,
                        child: ProductPicture(
                            filename: imageSource(content['image']))),
                    title: Text(content['name']),
                    trailing: Text('×${content['quantity']}'))),
          Text(
              '${upgrade?['localTotal'] ?? item['price'] ?? '—'} ${data['region']['currency']}',
              style: Theme.of(context).textTheme.headlineMedium),
          if (upgrade != null) ...[
            const SizedBox(height: 6),
            Text(tr(context, 'commerce.upgradeOnRunningPro')),
            Text(
                '${formatMoney(upgrade['unitsTotal'])} ${tr(context, 'unit')} · +${formatMoney(upgrade['points'])} ${tr(context, 'shell.units.points')}'),
            if (expires != null)
              Text(
                  '${tr(context, 'commerce.expiration')}: ${officeDate(expires)}'),
          ] else if (upgradeOnly) ...[
            const SizedBox(height: 6),
            Text(tr(context, 'commerce.upgradeUnavailable'),
                style: const TextStyle(color: C.red)),
          ],
          PackageNotice(data['notice']),
          const SizedBox(height: 16),
          PrimaryButton(
              label: tr(
                  context, upgrade == null ? 'addToCart' : 'commerce.upgrade'),
              onTap: (upgradeOnly ? upgrade == null : item['available'] != true)
                  ? null
                  : () async {
                      try {
                        await clientOf(context).request(
                            'POST', '/${clientOf(context).locale}/cart',
                            data: {
                              'type': 'package_purchase',
                              'package_variant_id': int.parse(variant.id),
                              'quantity': 1
                            });
                        if (context.mounted) {
                          await AppScope.watch(context).reloadCart();
                          if (context.mounted) {
                            Navigator.of(context).push(CupertinoPageRoute<void>(
                                builder: (_) =>
                                    ServerCartScreen(onMenu: onMenu)));
                          }
                        }
                      } catch (error) {
                        if (context.mounted) notice(context, error);
                      }
                    }),
        ];
      });
}

class ServerCartScreen extends StatelessWidget {
  const ServerCartScreen({super.key, required this.onMenu});
  final VoidCallback onMenu;
  @override
  Widget build(BuildContext context) => ApiPage(
      path: '/${clientOf(context).locale}/cart',
      title: tr(context, 'cart'),
      onMenu: onMenu,
      builder: (context, data, reload) {
        final quote = data['quote'] as JsonMap;
        final lines = quote['lines'] as List;
        return [
          if (lines.isEmpty) WhiteCard(child: Text(tr(context, 'emptyCart'))),
          for (final line in lines)
            WhiteCard(
                margin: const EdgeInsets.only(bottom: 12),
                child: Column(children: [
                  Row(children: [
                    SizedBox(
                        width: 85,
                        height: 85,
                        child: ProductPicture(
                            filename: imageSource(line['image']))),
                    const SizedBox(width: 12),
                    Expanded(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                          Text(line['name'],
                              style: Theme.of(context).textTheme.titleMedium),
                          Text(
                              '${line['lineTotal'] ?? '—'} ${quote['currency']}'),
                          Text('${line['linePoints'] ?? '—'} Б',
                              style: const TextStyle(color: C.purple))
                        ]))
                  ]),
                  if (line['program'] != null)
                    Text(
                        '${tr(context, 'commerce.program')} ${line['program']['label']} · ${line['program']['months']} ${tr(context, 'commerce.periods')}'),
                  for (final content in line['contents'] as List? ?? [])
                    Text('${content['name']} ×${content['quantity']}'),
                  PackageNotice(line['notice']),
                  if (line['error'] != null)
                    Text(line['error'].toString(),
                        style: const TextStyle(color: C.red)),
                  Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                    IconButton(
                        onPressed: () => _quantity(context, line,
                            (line['quantity'] as int) - 1, reload),
                        icon: const Icon(Icons.remove)),
                    Text('${line['quantity']}'),
                    IconButton(
                        onPressed: line['type'] != 'product_purchase'
                            ? null
                            : () => _quantity(context, line,
                                (line['quantity'] as int) + 1, reload),
                        icon: const Icon(Icons.add)),
                  ]),
                ])),
          if (lines.isNotEmpty) ...[
            WhiteCard(
                child: Column(children: [
              Text(
                  '${tr(context, 'total')}: ${quote['localTotal'] ?? '—'} ${quote['currency']}'),
              Text('${quote['points']} Б')
            ])),
            const SizedBox(height: 16),
            PrimaryButton(
                label: tr(context, 'checkout'),
                onTap: quote['available'] != true
                    ? null
                    : () => Navigator.of(context).push(CupertinoPageRoute<void>(
                        builder: (_) => ServerCheckoutScreen(onMenu: onMenu)))),
          ],
        ];
      });
  Future<void> _quantity(BuildContext context, JsonMap line, int quantity,
      VoidCallback reload) async {
    try {
      await clientOf(context).request(
          'PATCH', '/${clientOf(context).locale}/cart/${line['id']}',
          data: {'quantity': quantity});
      if (context.mounted) {
        await AppScope.watch(context).reloadCart();
        reload();
      }
    } catch (error) {
      if (context.mounted) notice(context, error);
    }
  }
}

class ServerCheckoutScreen extends StatefulWidget {
  const ServerCheckoutScreen({super.key, required this.onMenu});
  final VoidCallback onMenu;
  @override
  State<ServerCheckoutScreen> createState() => _ServerCheckoutScreenState();
}

class _ServerCheckoutScreenState extends State<ServerCheckoutScreen> {
  String wallet = 'regular_balance', delivery = 'office_pickup';
  int? region, district;
  List<dynamic> districts = [];
  final address = TextEditingController(), postal = TextEditingController();
  bool busy = false;
  String? idempotency;
  @override
  void dispose() {
    address.dispose();
    postal.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ApiPage(
      path: '/${clientOf(context).locale}/checkout',
      title: tr(context, 'checkout'),
      onMenu: widget.onMenu,
      builder: (context, data, reload) {
        idempotency ??= data['idempotencyKey'];
        final quote = data['quote'];
        return [
          WhiteCard(
              child: Column(children: [
            Text(
                '${tr(context, 'total')}: ${quote['localTotal']} ${quote['currency']}',
                style: Theme.of(context).textTheme.titleLarge),
            Text(
                '${quote['total']} ${tr(context, 'unit')} · ${quote['points']} Б')
          ])),
          for (final line in quote['lines'] as List? ?? [])
            WhiteCard(
                margin: const EdgeInsets.only(top: 10),
                child: ListTile(
                  title: Text(line['name']),
                  subtitle: Text(
                      '×${line['quantity']} · ${line['linePoints']} ${tr(context, 'shell.units.points')}'),
                  trailing: Text(
                      '${formatMoney(line['lineTotal'] ?? '0')} ${quote['currency']}'),
                )),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
              initialValue: wallet,
              decoration:
                  InputDecoration(labelText: tr(context, 'paymentMethod')),
              items: [
                DropdownMenuItem(
                    value: 'regular_balance',
                    child: Text(
                        '${tr(context, 'balance')} (${data['wallets']['regular_balance']})')),
                DropdownMenuItem(
                    enabled: quote['hasUpgrade'] != true,
                    value: 'gift_balance',
                    child: Text(
                        '${tr(context, 'gift')} (${data['wallets']['gift_balance']})'))
              ],
              onChanged:
                  busy ? null : (value) => setState(() => wallet = value!)),
          Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Text(
                  tr(
                      context,
                      quote['hasUpgrade'] == true
                          ? 'commerce.upgradeRegularOnly'
                          : wallet == 'gift_balance'
                              ? 'commerce.giftRule'
                              : 'commerce.cartPvRule'),
                  style: const TextStyle(color: C.muted))),
          const SizedBox(height: 14),
          DropdownButtonFormField<String>(
              initialValue: delivery,
              decoration:
                  InputDecoration(labelText: tr(context, 'deliveryMethod')),
              items: [
                DropdownMenuItem(
                    value: 'office_pickup',
                    child: Text(tr(context, 'officePickup'))),
                DropdownMenuItem(
                    value: 'delivery', child: Text(tr(context, 'delivery')))
              ],
              onChanged:
                  busy ? null : (value) => setState(() => delivery = value!)),
          const SizedBox(height: 14),
          DropdownButtonFormField<int>(
              initialValue: region,
              decoration: InputDecoration(labelText: tr(context, 'region')),
              items: (data['regions'] as List)
                  .map((row) => DropdownMenuItem<int>(
                      value: row['id'] as int, child: Text(row['name'])))
                  .toList(),
              onChanged: busy
                  ? null
                  : (value) async {
                      setState(() {
                        region = value;
                        district = null;
                        districts = [];
                      });
                      try {
                        final result = await clientOf(context).request('GET',
                            '/${clientOf(context).locale}/checkout/regions/$value/districts');
                        if (mounted && region == value) {
                          setState(() => districts = result['districts']);
                        }
                      } catch (error) {
                        if (context.mounted) notice(context, error);
                      }
                    }),
          if (delivery == 'delivery') ...[
            const SizedBox(height: 14),
            DropdownButtonFormField<int>(
                key: ValueKey(region),
                initialValue: district,
                decoration: InputDecoration(labelText: tr(context, 'district')),
                items: districts
                    .map((row) => DropdownMenuItem<int>(
                        value: row['id'] as int, child: Text(row['name'])))
                    .toList(),
                onChanged:
                    busy ? null : (value) => setState(() => district = value)),
            const SizedBox(height: 14),
            field(context, tr(context, 'address'), address),
            field(context, tr(context, 'postalCode'), postal),
          ],
          // Paid from the gift balance, a package activates nothing.
          if (wallet == 'regular_balance')
            for (final line in quote['lines'] as List? ?? [])
              PackageNotice(line['notice']),
          const SizedBox(height: 20),
          PrimaryButton(
              label: tr(context, 'pay'),
              onTap: busy ? null : () => _pay(context)),
        ];
      });
  Future<void> _pay(BuildContext context) async {
    setState(() => busy = true);
    try {
      final client = clientOf(context);
      final result =
          await client.request('POST', '/${client.locale}/checkout', data: {
        'idempotency_key': idempotency,
        'wallet': wallet,
        'delivery_method': delivery,
        'region_id': region,
        'district_id': district,
        'address': address.text,
        'postal_code': postal.text
      });
      if (!context.mounted) return;
      await AppScope.watch(context).reloadCart();
      if (!context.mounted) return;
      final target = '/orders/${result['order']['public_id']}';
      await Navigator.of(context).pushReplacement(CupertinoPageRoute<void>(
          builder: (_) =>
              OrderConfirmation(path: target, onMenu: widget.onMenu)));
    } catch (error) {
      if (context.mounted) notice(context, error);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }
}

class OrderConfirmation extends StatelessWidget {
  const OrderConfirmation(
      {super.key, required this.path, required this.onMenu});
  final String path;
  final VoidCallback onMenu;
  @override
  Widget build(BuildContext context) => ApiPage(
      path: path,
      title: tr(context, 'orderHistory'),
      onMenu: onMenu,
      builder: (context, data, reload) {
        final order = OrderDetails.fromJson(data['data'] as JsonMap);
        return [
          WhiteCard(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(order.publicId,
                    style: Theme.of(context).textTheme.titleLarge),
                InfoBadge(tr(context, 'commerce.${order.status}')),
                const SizedBox(height: 12),
                Text(tr(context, 'commerce.${order.type}')),
                if (order.createdAt case final date?)
                  Text(officeDate(date, withTime: true)),
              ])),
          for (final line in order.items) ...[
            const SizedBox(height: 12),
            WhiteCard(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  if (line.image case final image?)
                    ProductPicture(filename: image, height: 100),
                  Text(line.name,
                      style: Theme.of(context).textTheme.titleLarge),
                  Text(tr(context, 'commerce.${line.type}')),
                  Text(
                      '${line.quantity} × ${formatMoney(line.price)} ${order.currency}'),
                  Text(
                      '${formatMoney(line.pv)} ${tr(context, 'shell.units.points')}'),
                  Text('${formatMoney(line.total)} ${tr(context, 'unit')}'),
                  if (line.activation['program'] != null) ...[
                    const Divider(),
                    Text(
                        '${tr(context, 'commerce.program')} ${programName(line.activation['program'])}'),
                    Text(
                        '${tr(context, 'commerce.qualifyingPv')}: ${line.activation['granted_pv'] ?? '0'} ${tr(context, 'shell.units.points')}'),
                    if (line.activation['bonus_eligible'] == true) ...[
                      Text(
                          '${tr(context, 'commerce.duration')}: ${line.activation['activity_periods']} ${tr(context, 'commerce.periods')}'),
                      if (DateTime.tryParse(
                              line.activation['expires_at']?.toString() ?? '')
                          case final expiry?)
                        Text(
                            '${tr(context, 'commerce.expiration')}: ${officeDate(expiry, withTime: true)}'),
                    ] else
                      Text(tr(context, 'commerce.giftRule')),
                    if (line.activation['source'] case final source?)
                      Text(
                          '${tr(context, 'commerce.sourcePackage')}: ${source['name'] ?? ''} / ${source['variant'] ?? ''}'),
                    if (DateTime.tryParse(
                            line.activation['original_start']?.toString() ?? '')
                        case final start?)
                      Text(
                          '${tr(context, 'commerce.originalStart')}: ${officeDate(start, withTime: true)}'),
                  ],
                  for (final content in line.contents) Text(content),
                ])),
          ],
          const SizedBox(height: 12),
          WhiteCard(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                SectionTitle(tr(context, 'commerce.${order.deliveryMethod}')),
                Text(order.delivery),
                if (order.deliveredAt case final date?)
                  Text(
                      '${tr(context, 'commerce.delivered')}: ${officeDate(date, withTime: true)}'),
              ])),
          const SizedBox(height: 12),
          WhiteCard(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                SectionTitle(tr(context, 'total')),
                Text('${formatMoney(order.total)} ${tr(context, 'unit')}',
                    style: Theme.of(context).textTheme.headlineLarge),
                Text(
                    '${tr(context, 'commerce.payment')}: ${tr(context, 'commerce.${order.wallet}')}'),
                Text(
                    '${tr(context, 'commerce.qualifyingPv')}: ${formatMoney(order.pv)} ${tr(context, 'shell.units.points')}'),
                Text(
                    '${tr(context, 'commerce.originalAmount')}: ${formatMoney(order.localTotal)} ${order.currency}'),
                Text(
                    '${tr(context, 'commerce.rate')}: ${formatMoney(order.rate)} ${order.currency}'),
                if (order.convertedAt case final date?)
                  Text('Tashkent: ${officeDate(date, withTime: true)}'),
              ])),
        ];
      });
}

Future<void> openWalletAction(BuildContext context, String action) =>
    showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        builder: (_) =>
            WalletAction(action: action, client: clientOf(context)));

class WalletAction extends StatefulWidget {
  const WalletAction({super.key, required this.action, required this.client});
  final String action;
  final ApiClient client;
  @override
  State<WalletAction> createState() => _WalletActionState();
}

class _WalletActionState extends State<WalletAction> {
  final amount = TextEditingController();
  final idempotency = requestId();
  int? recipient;
  bool busy = false;
  String? error, recipientError;
  JsonMap? quote;
  String? quoteAmount;
  @override
  void initState() {
    super.initState();
    amount.addListener(_amountChanged);
  }

  void _amountChanged() {
    if (quote != null) setState(() => quote = null);
  }

  @override
  void dispose() {
    amount.removeListener(_amountChanged);
    amount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
          20, 20, 20, MediaQuery.viewInsetsOf(context).bottom + 24),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Text(tr(context, widget.action),
            style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 18),
        if (widget.action == 'send')
          PartnerSuggest(
            label: tr(context, 'recipient'),
            enabled: !busy,
            errorText: recipientError,
            search: (query) async {
              final result = await widget.client.get(
                  '/balance/recipients?q=${Uri.encodeQueryComponent(query)}');
              return (result['data'] as List).cast<JsonMap>();
            },
            onSelected: (partner) => setState(() {
              recipient = partner?['id'] as int?;
              recipientError = null;
            }),
          ),
        field(context, tr(context, 'amount'), amount,
            keyboard: const TextInputType.numberWithOptions(decimal: true)),
        if (quote != null)
          WhiteCard(
              child: Column(children: [
            Text(
                '${tr(context, 'paymentTotal')}: ${quote!['payment_amount']} ${quote!['currency']}',
                style: Theme.of(context).textTheme.titleMedium),
            Text('${tr(context, 'paymentFee')}: ${quote!['fee_percent']}%'),
            Text(
                '1 ${tr(context, 'unit')} = ${quote!['exchange_rate']} ${quote!['currency']}'),
          ])),
        if (error != null) Text(error!, style: const TextStyle(color: C.red)),
        PrimaryButton(
            label: tr(
                context,
                widget.action == 'topup' && quote == null
                    ? 'paymentQuote'
                    : widget.action),
            onTap: busy
                ? null
                : () async {
                    if (widget.action == 'send' && recipient == null) {
                      setState(
                          () => recipientError = tr(context, 'selectPartner'));
                      return;
                    }
                    setState(() {
                      busy = true;
                      error = null;
                    });
                    try {
                      if (widget.action == 'topup') {
                        if (quote == null || quoteAmount != amount.text) {
                          final requested = amount.text;
                          final result = await widget.client.request('GET',
                              '/balance/top-ups/quote?amount=${Uri.encodeQueryComponent(requested)}');
                          if (mounted && amount.text == requested) {
                            setState(() {
                              quote = result;
                              quoteAmount = requested;
                            });
                          }
                          return;
                        }
                        final result = await widget.client.request(
                            'POST', '/balance/top-ups',
                            data: {'amount': amount.text});
                        await openExternal(result['checkout_url']);
                      } else {
                        await widget.client
                            .request('POST', '/balance/transfers', data: {
                          'recipient_id': recipient,
                          'amount': amount.text,
                          'request_id': idempotency,
                          'wallet': 'regular_balance'
                        });
                      }
                      if (context.mounted) Navigator.pop(context);
                    } catch (e) {
                      if (mounted) setState(() => error = e.toString());
                    } finally {
                      if (mounted) setState(() => busy = false);
                    }
                  }),
      ]));
}

class ServerUpgradesScreen extends StatelessWidget {
  const ServerUpgradesScreen(
      {super.key, required this.packageSlug, required this.onMenu});
  final String packageSlug;
  final VoidCallback onMenu;

  @override
  Widget build(BuildContext context) => ApiPage(
        path: '/${clientOf(context).locale}/packages/$packageSlug/upgrade',
        title: tr(context, 'commerce.upgrade'),
        onMenu: onMenu,
        builder: (context, data, reload) => [
          if ((data['options'] as List? ?? []).isEmpty)
            WhiteCard(child: Text(tr(context, 'commerce.noUpgrades'))),
          for (final option in data['options'] as List? ?? [])
            WhiteCard(
                margin: const EdgeInsets.only(bottom: 12),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(option['name'],
                          style: Theme.of(context).textTheme.titleLarge),
                      Text(
                          '${tr(context, 'commerce.sourcePackage')}: ${option['source']}'),
                      Text(
                          '${formatMoney(option['unitsTotal'])} ${tr(context, 'unit')}'),
                      Text(
                          '${formatMoney(option['localTotal'])} ${data['currency']}'),
                      Text(
                          '${formatMoney(option['points'])} ${tr(context, 'shell.units.points')}'),
                      if (DateTime.tryParse(
                              option['expiresAt']?.toString() ?? '')
                          case final expires?)
                        Text(
                            '${tr(context, 'commerce.expiration')}: ${officeDate(expires, withTime: true)}'),
                      for (final content in option['contents'] as List? ?? [])
                        Text('${content['name']} ×${content['quantity']}'),
                      const SizedBox(height: 12),
                      PrimaryButton(
                          label: tr(context, 'addToCart'),
                          onTap: () async {
                            try {
                              await clientOf(context).request(
                                  'POST', '/${clientOf(context).locale}/cart',
                                  data: {
                                    'type': 'package_upgrade',
                                    'upgrade_rule_id': option['ruleId'],
                                    'entitlement_id': option['entitlementId'],
                                    'quantity': 1,
                                  });
                              if (!context.mounted) return;
                              await AppScope.watch(context).reloadCart();
                              if (context.mounted) {
                                Navigator.of(context).push(
                                    CupertinoPageRoute<void>(
                                        builder: (_) =>
                                            ServerCartScreen(onMenu: onMenu)));
                              }
                            } catch (error) {
                              if (context.mounted) notice(context, error);
                            }
                          }),
                    ])),
        ],
      );
}
