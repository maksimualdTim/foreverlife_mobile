import 'dart:async';
import 'package:flutter/material.dart';
import '../core/program_name.dart';
import '../core/app_state.dart';
import '../core/l10n.dart';
import '../core/theme.dart';
import '../data/models.dart';
import '../widgets/ui.dart';

class PayoutsScreen extends StatefulWidget {
  const PayoutsScreen(
      {super.key,
      required this.onMenu,
      this.onStatus,
      this.onBalance,
      this.active = true});
  final VoidCallback onMenu;
  final VoidCallback? onStatus, onBalance;
  final bool active;

  @override
  State<PayoutsScreen> createState() => _PayoutsScreenState();
}

class _PayoutsScreenState extends State<PayoutsScreen>
    with WidgetsBindingObserver {
  Future<PayoutSummary>? _request;
  PayoutSummary? _value;
  Timer? _polling;
  AppLanguage? _language;
  bool _loading = false;
  bool _foreground = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final language = AppScope.watch(context).language;
    if (_request == null || language != _language) {
      _language = language;
      _request = _load();
    }
  }

  @override
  void didUpdateWidget(covariant PayoutsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.active != widget.active) _schedulePolling();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _foreground = state == AppLifecycleState.resumed;
    if (_foreground && widget.active) _refresh();
    _schedulePolling();
  }

  Future<PayoutSummary> _load() async {
    _loading = true;
    try {
      final value = await AppScope.watch(context).api.getPayouts();
      if (mounted) {
        _value = value;
        _schedulePolling();
      }
      return value;
    } finally {
      _loading = false;
    }
  }

  Future<void> _refresh() async {
    if (_loading || !mounted) return;
    setState(() {
      _request = _load();
    });
    try {
      await _request;
    } catch (_) {
      // FutureBuilder exposes the failed request and its retry action.
    }
  }

  void _schedulePolling() {
    _polling?.cancel();
    if (widget.active &&
        _foreground &&
        _value?.isCurrent == true &&
        _value?.period != null) {
      _polling = Timer.periodic(const Duration(seconds: 15), (_) => _refresh());
    }
  }

  @override
  void dispose() {
    _polling?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(children: [
        AppTopBar(onMenu: widget.onMenu),
        Expanded(
            child: FutureBuilder<PayoutSummary>(
          future: _request,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Center(
                  child:
                      RetryNotice(error: snapshot.error!, onRetry: _refresh));
            }
            final value = snapshot.data;
            if (value == null) {
              return const Center(
                  child: CircularProgressIndicator(color: C.purple));
            }
            return RefreshIndicator(
              onRefresh: _refresh,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
                children: [
                  ScreenTitle(tr(context, 'expectedPayouts')),
                  _incomeCard(value),
                  const SizedBox(height: 12),
                  WhiteCard(
                      child: Column(children: [
                    _row('cashback', value.cashback),
                    const Divider(),
                    _row('invite', value.invite),
                    const Divider(),
                    _row('stepBonus', value.step),
                    const Divider(),
                    _row('cabinet.bonuses.pool', value.pool),
                    const Divider(),
                    Text(
                        tr(
                            context,
                            value.isCurrent
                                ? 'commerce.expectedRule'
                                : value.source == 'payouts' ||
                                        value.period?.status == 'settled'
                                    ? 'cabinet.payouts.settledNote'
                                    : 'cabinet.payouts.pendingNote'),
                        style: const TextStyle(color: C.muted, height: 1.5)),
                  ])),
                  const SizedBox(height: 12),
                  WhiteCard(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                        SectionTitle(tr(context, 'branchTurnover')),
                        const SizedBox(height: 12),
                        Row(children: [
                          Expanded(child: _volume('left', value.leftVolume)),
                          Container(height: 45, width: 1, color: C.border),
                          Expanded(child: _volume('right', value.rightVolume)),
                        ]),
                      ])),
                  const SizedBox(height: 12),
                  WhiteCard(
                      padding: EdgeInsets.zero,
                      child: Column(children: [
                        ListTile(
                          leading:
                              const Icon(Icons.person_outline, color: C.purple),
                          title:
                              Text(tr(context, 'cabinet.payouts.yourStatus')),
                          subtitle: Text(
                              '${tr(context, 'office.status.ranks.${value.rankCode}')}\nID ${value.publicId}'),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: widget.onStatus,
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: const Icon(
                              Icons.account_balance_wallet_outlined,
                              color: C.purple),
                          title: Text(
                              '${tr(context, 'balance')}: ${formatMoney(value.regularBalance)} ${tr(context, 'unit')}'),
                          subtitle: Text(
                              '${tr(context, 'gift')}: ${formatMoney(value.giftBalance)} ${tr(context, 'unit')}'),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: widget.onBalance,
                        ),
                      ])),
                  const SizedBox(height: 12),
                  _activityCard(value),
                ],
              ),
            );
          },
        )),
      ]);

  Widget _incomeCard(PayoutSummary value) => Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
              colors: [Color(0xFFF4E9FC), Color(0xFFEDE1F9)]),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(
              tr(
                  context,
                  value.source == 'payouts'
                      ? 'cabinet.payouts.accruedIncome'
                      : 'expectedIncome'),
              style: const TextStyle(
                  color: C.purpleDark,
                  fontSize: 20,
                  fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          Text(tr(context, 'allBonuses'),
              style: const TextStyle(color: C.muted)),
          Text('${formatMoney(value.expected)} ${tr(context, 'unit')}',
              style: const TextStyle(
                  fontSize: 43,
                  fontWeight: FontWeight.w800,
                  color: C.purpleDark)),
          Text(
              '≈ ${formatMoney(value.localTotal)} ${tr(context, 'shell.currencies.${value.currency}')}'),
          const Padding(
              padding: EdgeInsets.symmetric(vertical: 12), child: Divider()),
          Text(tr(context, 'giftBonuses'),
              style: const TextStyle(color: C.muted)),
          Text('${formatMoney(value.gift)} ${tr(context, 'unit')}',
              style: const TextStyle(
                  fontSize: 31,
                  color: C.purpleDark,
                  fontWeight: FontWeight.w800)),
        ]),
      );

  Widget _activityCard(PayoutSummary value) {
    final activity = value.activity;
    final volumes = value.rankVolumes;
    return WhiteCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SectionTitle(tr(context, 'cabinet.payouts.activity')),
      if (value.period case final period?) ...[
        const SizedBox(height: 12),
        Text(
            '${tr(context, value.isCurrent ? 'commerce.currentPeriod' : 'cabinet.payouts.period')}: '
            '${officeDate(period.startsAt)} — ${officeDate(period.endsAt.subtract(const Duration(seconds: 1)))}'),
      ],
      const SizedBox(height: 12),
      Wrap(spacing: 8, runSpacing: 8, children: [
        InfoBadge(tr(context,
            activity.active ? 'commerce.active' : 'commerce.inactive')),
        InfoBadge('${tr(context, 'commerce.program')} ${programName(activity.program)}'),
      ]),
      if (activity.expiresAt case final expiry?) ...[
        const SizedBox(height: 12),
        Text(
            '${tr(context, 'commerce.expiration')}: ${officeDate(expiry, withTime: true)}'),
      ],
      const SizedBox(height: 16),
      _row('commerce.personalPv', activity.personal,
          points: true, hint: 'commerce.withUpgrade'),
      _row('commerce.personalPv', activity.personalWithoutUpgrade,
          points: true, hint: 'commerce.withoutUpgrade'),
      const Divider(),
      SectionTitle(tr(context, 'cabinet.payouts.periodVolumes')),
      _row('left', activity.left, points: true),
      _row('commerce.withoutUpgrade', activity.leftWithoutUpgrade,
          points: true),
      _row('right', activity.right, points: true),
      _row('commerce.withoutUpgrade', activity.rightWithoutUpgrade,
          points: true),
      _row('commerce.matched', value.matchedPv, points: true),
      if (value.isCurrent && volumes != null) ...[
        const Divider(),
        SectionTitle(tr(context, 'commerce.rankVolumes')),
        _row('left', volumes.left, points: true),
        _row('commerce.withoutUpgrade', volumes.leftWithoutUpgrade,
            points: true),
        _row('right', volumes.right, points: true),
        _row('commerce.withoutUpgrade', volumes.rightWithoutUpgrade,
            points: true),
      ],
      if (value.isCurrent && activity.recalculatedAt == null)
        Text(tr(context, 'commerce.projectionPending'),
            style: const TextStyle(color: C.muted)),
      if (!activity.active) ...[
        const Divider(),
        _row('commerce.remainingPv', value.remainingPv, points: true),
      ],
    ]));
  }

  Widget _row(String key, String amount, {bool points = false, String? hint}) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(tr(context, key), style: const TextStyle(fontSize: 15)),
                if (hint != null)
                  Text(tr(context, hint),
                      style: const TextStyle(color: C.muted, fontSize: 12)),
              ])),
          const SizedBox(width: 10),
          Flexible(
              child: Text(
                  '${formatMoney(amount)} ${tr(context, points ? 'shell.units.points' : 'unit')}',
                  textAlign: TextAlign.end,
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 15))),
        ]),
      );

  Widget _volume(String key, String value) => Column(children: [
        Text(tr(context, key), style: const TextStyle(color: C.muted)),
        Text('${formatMoney(value)} ${tr(context, 'shell.units.points')}',
            style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800)),
      ]);
}
