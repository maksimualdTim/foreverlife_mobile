import 'package:flutter/material.dart';
import '../core/l10n.dart';
import '../core/theme.dart';
import '../data/api_client.dart';

// Tokens from the web cabinet (lavender-soft, line-strong, emerald badge).
const _lavenderSoft = Color(0xFFF6EEFD);
const _lineStrong = Color(0xFFE4D3F1);
const _success = Color(0xFF059669);
const _successSoft = Color(0xFFECFDF5);
const _successInk = Color(0xFF065F46);

enum _StatusState { achieved, current, locked }

String statusIcon(String code) => 'assets/images/statuses/$code.png';

// The source PNGs are 1024px; decode them at the size they are shown.
Widget _statusImage(BuildContext context, String code) =>
    Image.asset(statusIcon(code),
        width: 48,
        height: 48,
        cacheWidth: (48 * MediaQuery.devicePixelRatioOf(context)).round());

// Volumes arrive as decimal strings, counts as ints.
num _number(Object? value) =>
    value is num ? value : num.tryParse(value?.toString() ?? '') ?? 0;

/// Mirrors `StatusDashboard` from the Next.js cabinet.
List<Widget> statusView(BuildContext context, JsonMap status) {
  final statuses = (status['statuses'] as List? ?? []).cast<Map>();
  final firstUnachieved = statuses.indexWhere((row) => row['achieved'] != true);
  _StatusState stateAt(int index) =>
      firstUnachieved == -1 || index < firstUnachieved
          ? _StatusState.achieved
          : index == firstUnachieved
              ? _StatusState.current
              : _StatusState.locked;
  return [
    Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Text(tr(context, 'office.status.description'),
            style: const TextStyle(fontSize: 15, height: 1.4, color: C.muted))),
    _CurrentRank(code: status['currentStatus']?['code']?.toString() ?? 'none'),
    const SizedBox(height: 16),
    _BranchVolumes(
        left: status['leftVolume']?.toString() ?? '0',
        right: status['rightVolume']?.toString() ?? '0'),
    const SizedBox(height: 16),
    _Panel(
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Container(
          padding: const EdgeInsets.all(20),
          decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: C.border))),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(tr(context, 'office.status.progressTitle'),
                style: const TextStyle(
                    fontSize: 20, fontWeight: FontWeight.w700, color: C.ink)),
            const SizedBox(height: 4),
            Text(tr(context, 'office.status.progressDescription'),
                style: const TextStyle(fontSize: 15, color: C.muted)),
          ])),
      Padding(
          padding: const EdgeInsets.all(12),
          child: Column(children: [
            for (final (index, row) in statuses.indexed)
              Padding(
                  padding: EdgeInsets.only(top: index == 0 ? 0 : 12),
                  child: _StatusCard(
                      key: ValueKey(row['code']),
                      row: row,
                      state: stateAt(index))),
          ])),
    ])),
  ];
}

class _Panel extends StatelessWidget {
  const _Panel({required this.child, this.padding = EdgeInsets.zero});
  final Widget child;
  final EdgeInsetsGeometry padding;
  @override
  Widget build(BuildContext context) => Container(
      padding: padding,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
          color: C.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: C.border)),
      child: child);
}

class _CurrentRank extends StatelessWidget {
  const _CurrentRank({required this.code});
  final String code;
  @override
  Widget build(BuildContext context) => Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
          color: C.lavender,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: _lineStrong.withValues(alpha: .6))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(tr(context, 'office.status.currentRank'),
            style: TextStyle(fontSize: 15, color: C.ink.withValues(alpha: .7))),
        const SizedBox(height: 8),
        Row(children: [
          if (code != 'none') ...[
            _statusImage(context, code),
            const SizedBox(width: 12),
          ],
          Expanded(
              child: Text(tr(context, 'office.status.ranks.$code'),
                  style: const TextStyle(
                      fontSize: 30,
                      height: 1.2,
                      letterSpacing: -.5,
                      fontWeight: FontWeight.w800,
                      color: C.purpleDark))),
        ]),
        if (code == 'none') ...[
          const SizedBox(height: 12),
          Text(tr(context, 'office.status.purchaseHint'),
              style: TextStyle(
                  fontSize: 15,
                  height: 1.6,
                  color: C.ink.withValues(alpha: .75))),
        ],
      ]));
}

class _BranchVolumes extends StatelessWidget {
  const _BranchVolumes({required this.left, required this.right});
  final String left, right;
  @override
  Widget build(BuildContext context) {
    Widget column(String labelKey, String value, {bool mirror = false}) =>
        Expanded(
            child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Column(children: [
                  Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                          color: C.lavender,
                          borderRadius: BorderRadius.circular(14)),
                      child: Transform.flip(
                          flipX: mirror,
                          child: const Icon(Icons.call_split,
                              color: C.purple, size: 24))),
                  const SizedBox(height: 10),
                  Text(tr(context, labelKey),
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 15, color: C.muted)),
                  const SizedBox(height: 6),
                  FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text.rich(
                          TextSpan(children: [
                            TextSpan(text: '${formatMoney(value)} '),
                            TextSpan(
                                text: tr(context, 'office.status.pointsShort'),
                                style: const TextStyle(
                                    fontSize: 18, fontWeight: FontWeight.w700)),
                          ]),
                          style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                              color: C.ink,
                              fontFeatures: [FontFeature.tabularFigures()]))),
                ])));
    return _Panel(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(tr(context, 'commerce.rankVolumes'),
              style: const TextStyle(
                  fontSize: 18, fontWeight: FontWeight.w700, color: C.ink)),
          const SizedBox(height: 16),
          IntrinsicHeight(
              child: Row(children: [
            column('office.status.leftBranch', left),
            const VerticalDivider(width: 1, thickness: 1, color: C.border),
            column('office.status.rightBranch', right, mirror: true),
          ])),
        ]));
  }
}

class _StatusCard extends StatefulWidget {
  const _StatusCard({super.key, required this.row, required this.state});
  final Map row;
  final _StatusState state;
  @override
  State<_StatusCard> createState() => _StatusCardState();
}

class _StatusCardState extends State<_StatusCard> {
  bool open = false;

  @override
  Widget build(BuildContext context) {
    final row = widget.row;
    final state = widget.state;
    final code = row['code'].toString();
    final partners = row['partners'] as Map? ?? const {};
    final items = (partners['items'] as List? ?? []).cast<Map>();
    final locked = state == _StatusState.locked;
    final canExpand = !locked && items.isNotEmpty;
    final expanded = canExpand && open;
    Widget icon = _statusImage(context, code);
    if (locked) {
      icon = Opacity(
          opacity: .5,
          child: ColorFiltered(
              colorFilter: const ColorFilter.matrix([
                .2126, .7152, .0722, 0, 0, //
                .2126, .7152, .0722, 0, 0, //
                .2126, .7152, .0722, 0, 0, //
                0, 0, 0, 1, 0,
              ]),
              child: icon));
    }
    return AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
            color: switch (state) {
              _StatusState.current => _lavenderSoft,
              _StatusState.locked => C.bg,
              _StatusState.achieved => C.surface,
            },
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
                color: state == _StatusState.current ? _lineStrong : C.border)),
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(children: [
                      icon,
                      const SizedBox(width: 12),
                      Expanded(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                            Text(tr(context, 'office.status.ranks.$code'),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                    color: C.ink)),
                            const SizedBox(height: 4),
                            _StateBadge(state),
                          ])),
                      _StateMark(state),
                      const SizedBox(width: 8),
                      SizedBox(
                          width: 44,
                          height: 44,
                          child: canExpand
                              ? IconButton(
                                  tooltip: tr(
                                      context,
                                      expanded
                                          ? 'office.status.collapsePartners'
                                          : 'office.status.expandPartners'),
                                  onPressed: () => setState(() => open = !open),
                                  icon: AnimatedRotation(
                                      turns: expanded ? .5 : 0,
                                      duration:
                                          const Duration(milliseconds: 200),
                                      child: const Icon(
                                          Icons.keyboard_arrow_down,
                                          color: C.muted)))
                              : null),
                    ]),
                    const SizedBox(height: 16),
                    if (row['purchase'] case final Map purchase)
                      _Progress(
                          label:
                              tr(context, 'office.status.purchaseRequirement'),
                          progress: purchase)
                    else ...[
                      _Progress(
                          label: tr(context, 'office.status.volumeRequirement'),
                          progress: row['volume'] as Map? ?? const {},
                          suffix: tr(context, 'office.status.pointsShort')),
                      const SizedBox(height: 16),
                      _Progress(
                          label:
                              tr(context, 'office.status.partnersRequirement'),
                          progress: partners),
                    ],
                  ])),
          AnimatedSize(
              duration: const Duration(milliseconds: 200),
              alignment: Alignment.topCenter,
              child: expanded
                  ? _PartnerList(partners: partners, items: items)
                  : const SizedBox(width: double.infinity)),
        ]));
  }
}

class _PartnerList extends StatelessWidget {
  const _PartnerList({required this.partners, required this.items});
  final Map partners;
  final List<Map> items;
  @override
  Widget build(BuildContext context) => Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
          color: C.bg, border: Border(top: BorderSide(color: C.border))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 4,
            children: [
              Text(tr(context, 'office.status.countedPartners'),
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w700, color: C.ink)),
              Text(
                  tr(context, 'office.status.haveRequired')
                      .replaceAll('{{current}}', '${partners['current'] ?? 0}')
                      .replaceAll(
                          '{{required}}', '${partners['required'] ?? 0}'),
                  style: const TextStyle(fontSize: 14, color: C.muted)),
            ]),
        const SizedBox(height: 12),
        Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
                color: C.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: C.border)),
            child: Column(children: [
              for (final (index, partner) in items.indexed)
                Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    decoration: index == 0
                        ? null
                        : const BoxDecoration(
                            border: Border(top: BorderSide(color: C.border))),
                    child: Row(children: [
                      Expanded(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                            Text(
                                '${partner['firstName']} ${partner['lastName']}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: C.ink)),
                            const SizedBox(height: 2),
                            Text('ID: ${partner['publicId']}',
                                style: const TextStyle(
                                    fontSize: 14, color: C.muted)),
                          ])),
                      const SizedBox(width: 16),
                      _Badge(
                          tr(context,
                              'office.status.ranks.${partner['statusCode']}'),
                          background: C.lavender,
                          foreground: C.purpleDark),
                    ])),
            ])),
      ]));
}

class _Progress extends StatelessWidget {
  const _Progress({required this.label, required this.progress, this.suffix});
  final String label;
  final Map progress;
  final String? suffix;
  @override
  Widget build(BuildContext context) {
    final current = _number(progress['current']);
    final required = _number(progress['required']);
    final percent =
        required <= 0 ? 100 : (current / required * 100).round().clamp(0, 100);
    const tabular = [FontFeature.tabularFigures()];
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
        Expanded(
            child: Text(label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 14, color: C.muted))),
        const SizedBox(width: 12),
        Text(
            '${formatMoney(current)}/${formatMoney(required)}${suffix == null ? '' : ' $suffix'}',
            style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: C.ink,
                fontFeatures: tabular)),
      ]),
      const SizedBox(height: 8),
      ClipRRect(
          borderRadius: BorderRadius.circular(99),
          child: TweenAnimationBuilder<double>(
              tween: Tween(end: percent / 100),
              duration: const Duration(milliseconds: 500),
              builder: (context, value, _) => LinearProgressIndicator(
                  value: value,
                  minHeight: 10,
                  backgroundColor: C.lavender,
                  color: C.purple,
                  borderRadius: BorderRadius.circular(99)))),
      const SizedBox(height: 6),
      Text('$percent%',
          textAlign: TextAlign.end,
          style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: C.muted,
              fontFeatures: tabular)),
    ]);
  }
}

class _StateMark extends StatelessWidget {
  const _StateMark(this.state);
  final _StatusState state;
  @override
  Widget build(BuildContext context) => switch (state) {
        _StatusState.achieved => Container(
            width: 32,
            height: 32,
            decoration:
                const BoxDecoration(color: _success, shape: BoxShape.circle),
            child: const Icon(Icons.check, size: 17, color: Colors.white)),
        _StatusState.current => Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(
                    color: C.purple.withValues(alpha: .4), width: 2))),
        _StatusState.locked => Container(
            width: 32,
            height: 32,
            decoration:
                const BoxDecoration(color: C.border, shape: BoxShape.circle),
            child: const Icon(Icons.lock_outline, size: 16, color: C.muted)),
      };
}

class _StateBadge extends StatelessWidget {
  const _StateBadge(this.state);
  final _StatusState state;
  @override
  Widget build(BuildContext context) => switch (state) {
        _StatusState.achieved => _Badge(tr(context, 'office.status.achieved'),
            icon: Icons.check_circle_outline,
            background: _successSoft,
            foreground: _successInk),
        _StatusState.current => _Badge(tr(context, 'office.status.currentGoal'),
            background: C.lavender, foreground: C.purpleDark),
        _StatusState.locked => _Badge(tr(context, 'office.status.locked'),
            icon: Icons.lock_outline,
            background: _lavenderSoft,
            foreground: C.muted),
      };
}

class _Badge extends StatelessWidget {
  const _Badge(this.text,
      {this.icon, required this.background, required this.foreground});
  final String text;
  final IconData? icon;
  final Color background, foreground;
  @override
  Widget build(BuildContext context) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
          color: background, borderRadius: BorderRadius.circular(99)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (icon != null) ...[
          Icon(icon, size: 13, color: foreground),
          const SizedBox(width: 4),
        ],
        Flexible(
            child: Text(text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: foreground))),
      ]));
}
