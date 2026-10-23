import 'package:flutter/material.dart';
import '../core/app_state.dart';
import '../core/l10n.dart';
import '../core/theme.dart';
import '../data/models.dart';
import '../widgets/ui.dart';
import 'api_screens.dart';

class BalanceScreen extends StatefulWidget {
  const BalanceScreen({super.key, required this.onMenu});
  final VoidCallback onMenu;
  @override
  State<BalanceScreen> createState() => _BalanceScreenState();
}

class _BalanceScreenState extends State<BalanceScreen>
    with WidgetsBindingObserver {
  Future<BalanceSummary>? _summary;
  final ScrollController _scroll = ScrollController();
  final List<MoneyTransaction> _transactions = [];
  String? _cursor;
  bool _loading = false;
  bool _hasMore = true;
  String? _error;
  int _ledgerGeneration = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _scroll.addListener(() {
      if (_scroll.hasClients && _scroll.position.extentAfter < 280) _loadNext();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _summary != null) _reload();
  }

  Future<void> _reload() async {
    if (!mounted) return;
    setState(() {
      _summary = AppScope.watch(context).api.getBalance();
      _ledgerGeneration++;
      _loading = false;
      _transactions.clear();
      _cursor = null;
      _hasMore = true;
    });
    await _loadNext();
    try {
      await _summary;
    } catch (_) {/* The card displays its retry state. */}
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_summary != null) return;
    final api = AppScope.watch(context).api;
    _summary = api.getBalance();
    _loadNext();
  }

  Future<void> _loadNext() async {
    if (_loading || !_hasMore) return;
    final api = AppScope.watch(context).api;
    final generation = _ledgerGeneration;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      DateTime? completingDay;
      do {
        final previousCursor = _cursor;
        final page = await api.getTransactions(cursor: _cursor, limit: 30);
        if (!mounted || generation != _ledgerGeneration) return;
        setState(() {
          final ids = _transactions.map((item) => item.id).toSet();
          _transactions.addAll(page.items.where((item) => ids.add(item.id)));
          _cursor = page.nextCursor;
          _hasMore = _cursor != null &&
              _cursor != previousCursor &&
              page.items.isNotEmpty;
        });
        if (_transactions.isEmpty || !_hasMore) break;
        completingDay ??= _day(_transactions.last);
      } while (_hasMore && _day(_transactions.last) == completingDay);
    } catch (error) {
      if (!mounted || generation != _ledgerGeneration) return;
      setState(() => _error = error.toString());
    } finally {
      if (mounted && generation == _ledgerGeneration) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(children: [
        AppTopBar(onMenu: widget.onMenu),
        Expanded(
            child: ListView(
          controller: _scroll,
          padding: const EdgeInsets.fromLTRB(16, 7, 16, 24),
          children: [
            ScreenTitle(tr(context, 'balance')),
            FutureBuilder<BalanceSummary>(
                future: _summary,
                builder: (context, snapshot) => snapshot.hasData
                    ? _balanceCard(snapshot.data!)
                    : snapshot.hasError
                        ? RetryNotice(
                            error: snapshot.error!,
                            onRetry: () => setState(() {
                                  _summary =
                                      AppScope.watch(context).api.getBalance();
                                }))
                        : const WhiteCard(
                            child: SizedBox(
                                height: 240,
                                child: Center(
                                    child: CircularProgressIndicator(
                                        color: C.purple))))),
            const SizedBox(height: 12),
            FutureBuilder<BalanceSummary>(
                future: _summary,
                builder: (context, snapshot) => snapshot.hasData
                    ? _statsCard(snapshot.data!)
                    : const SizedBox.shrink()),
            const SizedBox(height: 23),
            SectionTitle(tr(context, 'transactions')),
            const SizedBox(height: 10),
            if (_transactions.isEmpty && !_loading)
              WhiteCard(
                  child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 45),
                      child: Column(children: [
                        const Icon(Icons.receipt_long_outlined,
                            size: 45, color: C.muted),
                        const SizedBox(height: 8),
                        Text(tr(context, 'noData'),
                            style: const TextStyle(color: C.muted)),
                      ]))),
            ..._buildDayGroups(context),
            if (_loading)
              const Padding(
                  padding: EdgeInsets.all(20),
                  child: Center(
                      child: CircularProgressIndicator(color: C.purple))),
            if (_error != null)
              TextButton(
                  onPressed: _loadNext,
                  child: Text(_error!, style: const TextStyle(color: C.red))),
            if (_hasMore && !_loading)
              TextButton(
                  onPressed: _loadNext, child: Text(tr(context, 'loadMore'))),
          ],
        )),
      ]);

  Widget _balanceCard(BalanceSummary balance) {
    return WhiteCard(
        padding: const EdgeInsets.fromLTRB(15, 16, 15, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(tr(context, 'balanceCurrent'),
                style: const TextStyle(color: C.muted, fontSize: 16)),
            const SizedBox(height: 7),
            Text('${formatMoney(balance.current)} ${tr(context, 'unit')}',
                textAlign: TextAlign.center,
                style: const TextStyle(
                    color: C.ink,
                    fontSize: 54,
                    height: 1.1,
                    fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Text(
                '${tr(context, 'gift')}: ${formatMoney(balance.gift)} ${tr(context, 'unit')}',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 15)),
            const SizedBox(height: 17),
            Row(children: [
              _action(context, 'topup', Icons.add_circle_outline, true),
              const SizedBox(width: 8),
              _action(context, 'send', Icons.send_outlined, false),
            ]),
          ],
        ));
  }

  Widget _action(
          BuildContext context, String label, IconData icon, bool filled) =>
      Expanded(
        child: InkWell(
          onTap: label == 'withdraw'
              ? null
              : () async {
                  await openWalletAction(context, label);
                  await _reload();
                },
          borderRadius: BorderRadius.circular(13),
          child: Container(
            height: 82,
            decoration: BoxDecoration(
              color: filled ? null : C.lavender,
              gradient: filled ? C.gradient : null,
              borderRadius: BorderRadius.circular(13),
            ),
            child:
                Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(icon, color: filled ? Colors.white : C.purple, size: 26),
              const SizedBox(height: 7),
              FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    child: Text(tr(context, label),
                        style: TextStyle(
                            color: filled ? Colors.white : C.purple,
                            fontWeight: FontWeight.w600,
                            fontSize: 12)),
                  )),
            ]),
          ),
        ),
      );

  Widget _statsCard(BalanceSummary data) => Column(children: [
        if (data.from.isNotEmpty)
          Text(
              monthLabel(
                  DateTime.parse(data.from), AppScope.watch(context).language),
              style: const TextStyle(color: C.muted)),
        WhiteCard(
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 10),
          child: Row(children: [
            _stat('sent', Icons.arrow_upward, data.sent),
            Container(height: 75, width: 1, color: C.border),
            _stat('received', Icons.arrow_downward, data.received),
          ]),
        ),
      ]);

  Widget _stat(String key, IconData icon, String amount) => Expanded(
          child: Column(children: [
        Container(
            height: 40,
            width: 40,
            decoration: BoxDecoration(
                color: C.lavender, borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: C.purple)),
        const SizedBox(height: 6),
        Text(tr(context, key),
            style: const TextStyle(color: C.muted, fontSize: 13)),
        const SizedBox(height: 5),
        Text('${formatMoney(amount)} ${tr(context, 'unit')}',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
      ]));

  /// Groups by day and wallet, so gift-balance operations get their own
  /// card and total instead of being summed with the regular balance.
  List<Widget> _buildDayGroups(BuildContext context) {
    final groups = <(DateTime, String), List<MoneyTransaction>>{};
    for (final item in _transactions) {
      final date = _day(item);
      if (_hasMore && date == _day(_transactions.last)) continue;
      groups.putIfAbsent((date, _wallet(item)), () => []).add(item);
    }
    final language = AppScope.watch(context).language;
    return [
      for (final group in groups.entries) ...[
        Padding(
            padding: const EdgeInsets.fromLTRB(2, 12, 2, 8),
            child: Row(children: [
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text(dayLabel(group.key.$1, language),
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 15)),
                    Text(tr(context, 'commerce.${group.key.$2}'),
                        style: const TextStyle(color: C.muted, fontSize: 12)),
                  ])),
              _dayTotal(group.value),
            ])),
        WhiteCard(
            padding: const EdgeInsets.symmetric(vertical: 3, horizontal: 10),
            child: Column(children: [
              for (var i = 0; i < group.value.length; i++) ...[
                _transactionTile(group.value[i]),
                if (i != group.value.length - 1)
                  const Divider(indent: 49, height: 1, color: C.border),
              ],
            ])),
      ],
    ];
  }

  String _wallet(MoneyTransaction item) =>
      item.wallet == 'gift_balance' ? 'gift_balance' : 'regular_balance';

  DateTime _day(MoneyTransaction item) {
    final date = item.timestamp.toUtc().add(const Duration(hours: 5));
    return DateTime(date.year, date.month, date.day);
  }

  Widget _dayTotal(List<MoneyTransaction> transactions) {
    final total = sumMoney(transactions.map((item) => item.amount));
    final negative = total.startsWith('-');
    return Text(
      '${negative ? '−' : total == '0.00' ? '' : '+'}${formatMoney(total.replaceFirst('-', ''))} ${tr(context, 'unit')}',
      key: ValueKey(
          'day-total-${_day(transactions.first).toIso8601String()}-${_wallet(transactions.first)}'),
      style: TextStyle(
          fontWeight: FontWeight.w700,
          color: negative
              ? C.red
              : total == '0.00'
                  ? C.muted
                  : C.green,
          fontSize: 12),
    );
  }

  Widget _transactionTile(MoneyTransaction transaction) {
    final incoming = transaction.incoming;
    final type = switch (transaction.type) {
      TransactionType.system => ('system', Icons.account_balance_outlined),
      TransactionType.partner => ('partner', Icons.people_outline),
      TransactionType.gift => ('typeGift', Icons.card_giftcard_outlined),
      TransactionType.bonus => ('bonus', Icons.auto_awesome_outlined),
    };
    return Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(children: [
          Container(
            height: 41,
            width: 41,
            decoration: BoxDecoration(
                color: C.lavender, borderRadius: BorderRadius.circular(12)),
            child: Icon(type.$2, color: C.purple, size: 22),
          ),
          const SizedBox(width: 8),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(tr(context, transaction.nameKey),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontWeight: FontWeight.w600, fontSize: 12.5)),
                if (transaction.counterparty != null)
                  Text(transaction.counterparty!,
                      style: const TextStyle(color: C.muted, fontSize: 12)),
                if (transaction.counterpartyId != null)
                  Text('ID ${transaction.counterpartyId}',
                      style: const TextStyle(color: C.muted, fontSize: 12)),
                if (transaction.balanceBefore != null &&
                    transaction.balanceAfter != null)
                  Text(
                      '${formatMoney(transaction.balanceBefore!)} → ${formatMoney(transaction.balanceAfter!)}',
                      style: const TextStyle(color: C.muted, fontSize: 12)),
                const SizedBox(height: 3),
                Text(
                    '${tr(context, type.$1)} · ${officeDate(transaction.timestamp, withTime: true)}',
                    style: const TextStyle(color: C.muted, fontSize: 11.5)),
              ])),
          const SizedBox(width: 6),
          Text(
              '${incoming ? '+' : '−'}${formatMoney(transaction.magnitude)} ${tr(context, 'unit')}',
              style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                  color: incoming ? C.green : C.red)),
        ]));
  }
}
