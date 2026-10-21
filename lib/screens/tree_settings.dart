import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../core/app_state.dart';
import '../core/l10n.dart';
import '../core/theme.dart';
import '../data/api_client.dart';
import '../data/models.dart';
import '../widgets/ui.dart';
import '../widgets/partner_tree.dart';
import '../widgets/partner_suggest.dart';
import 'api_screens.dart';
import 'balance_screen.dart';

class TreeScreen extends StatefulWidget {
  const TreeScreen({super.key, required this.onMenu});
  final VoidCallback onMenu;
  @override
  State<TreeScreen> createState() => _TreeScreenState();
}

class _TreeScreenState extends State<TreeScreen> {
  String? root;
  int revision = 0;

  @override
  Widget build(BuildContext context) {
    final user = clientOf(context).user;
    return ApiPage(
        key: ValueKey('$root:$revision'),
        path: '/tree/subtree?public_id=${root ?? user?['publicId']}&depth=3',
        loader: (client) async {
          final state = await client.get('/tree');
          if (state['placed'] != true) return {'tree': null};
          return client.get(
              '/tree/subtree?public_id=${root ?? user?['publicId']}&depth=3');
        },
        title: tr(context, 'tree'),
        onMenu: widget.onMenu,
        builder: (context, data, reload) => [
              PartnerSuggest(
                key: ValueKey('tree-search-$root'),
                label: tr(context, 'search'),
                search: (query) async {
                  final result = await clientOf(context)
                      .get('/tree/search?q=${Uri.encodeQueryComponent(query)}');
                  return (result['items'] as List).cast<JsonMap>();
                },
                onSelected: (partner) {
                  if (partner != null) {
                    setState(() => root = partner['publicId'] as String);
                  }
                },
              ),
              if (root != null)
                TextButton(
                    onPressed: () => setState(() => root = null),
                    child: Text(tr(context, 'myTree'))),
              if (data['tree'] == null)
                WhiteCard(child: Text(tr(context, 'treeNotPlaced')))
              else
                PartnerTree(
                  key: ValueKey(
                      'graph-$root:$revision:${identityHashCode(data)}'),
                  root: data['tree'] as JsonMap,
                  loadChildren: (id) async {
                    final result = await clientOf(context).get(
                        '/tree/subtree?public_id=${Uri.encodeQueryComponent(id)}&depth=1');
                    return result['tree'] as JsonMap;
                  },
                  onDetails: (partner) async {
                    try {
                      final result = await clientOf(context).get(
                          '/tree/subtree?public_id=${Uri.encodeQueryComponent(partner['publicId'] as String)}&depth=0');
                      if (context.mounted) {
                        await showPartnerDetails(
                            context, result['tree'] as JsonMap);
                      }
                    } catch (error) {
                      if (context.mounted) notice(context, error);
                    }
                  },
                  onPlace: (parentId, side) => Navigator.of(context)
                      .push(CupertinoPageRoute<void>(
                          builder: (_) => PlacementScreen(
                              parentId: parentId,
                              side: side,
                              onMenu: widget.onMenu)))
                      .then((_) {
                    if (mounted) setState(() => revision++);
                  }),
                ),
            ]);
  }
}

class PlacementScreen extends StatefulWidget {
  const PlacementScreen(
      {super.key,
      required this.parentId,
      required this.side,
      required this.onMenu});
  final String parentId, side;
  final VoidCallback onMenu;
  @override
  State<PlacementScreen> createState() => _PlacementScreenState();
}

class _PlacementScreenState extends State<PlacementScreen> {
  final search = TextEditingController();
  String query = '';
  int page = 1;
  bool busy = false;
  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  Future<void> _place(JsonMap user) async {
    if (busy) return;
    final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
              title: Text(tr(context, 'select')),
              content: Text(
                  '${user['firstName']} ${user['lastName']} · ID ${user['publicId']}\n'
                  '${tr(context, widget.side == 'left' ? 'leftBranch' : 'rightBranch')} · ${widget.parentId}'),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: Text(tr(context, 'cancel'))),
                TextButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: Text(tr(context, 'select')))
              ],
            ));
    if (confirmed != true || !mounted) return;
    setState(() {
      busy = true;
    });
    try {
      await clientOf(context).request('POST', '/tree/placements', data: {
        'parent_public_id': widget.parentId,
        'partner_public_id': user['publicId'],
        'side': widget.side,
      });
      if (mounted) Navigator.pop(context);
    } catch (error) {
      if (mounted) notice(context, error);
    } finally {
      if (mounted) {
        setState(() {
          busy = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => ApiPage(
        path: '/tree/available?page=$page&q=${Uri.encodeQueryComponent(query)}',
        title: tr(context, 'partners'),
        onMenu: widget.onMenu,
        builder: (context, data, reload) => [
          TextField(
              controller: search,
              decoration: InputDecoration(labelText: tr(context, 'search')),
              onSubmitted: (value) => setState(() {
                    query = value;
                    page = 1;
                  })),
          if ((data['items'] as List? ?? []).isEmpty)
            WhiteCard(child: Text(tr(context, 'noData'))),
          for (final user in data['items'] as List? ?? [])
            WhiteCard(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  title: Text('${user['firstName']} ${user['lastName']}'),
                  subtitle: Text('ID ${user['publicId']}'),
                  trailing: const Icon(Icons.add_circle_outline),
                  onTap: busy ? null : () => _place(user),
                )),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            IconButton(
                onPressed: page > 1 && !busy
                    ? () => setState(() {
                          page--;
                        })
                    : null,
                icon: const Icon(Icons.chevron_left)),
            Text('$page / ${data['meta']['last_page']}'),
            IconButton(
                onPressed: page < (data['meta']['last_page'] as int) && !busy
                    ? () => setState(() {
                          page++;
                        })
                    : null,
                icon: const Icon(Icons.chevron_right)),
          ]),
        ],
      );
}

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.onMenu});
  final VoidCallback onMenu;
  @override
  Widget build(BuildContext context) => ApiPage(
      path: '/profile',
      title: tr(context, 'settings'),
      onMenu: onMenu,
      builder: (context, data, reload) {
        final user = data['user'];
        return [
          WhiteCard(
              child: ListTile(
                  leading: const CircleAvatar(
                      backgroundColor: C.lavender,
                      child: Icon(Icons.person_outline, color: C.purple)),
                  title: Text('${user['firstName']} ${user['lastName']}'),
                  subtitle: Text('ID ${user['publicId']}\n${user['phone']}'))),
          const SizedBox(height: 12),
          WhiteCard(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(tr(context, 'language')),
                const SizedBox(height: 12),
                const LanguagePicker()
              ])),
          const SizedBox(height: 12),
          const ChangePasswordForm(),
          const SizedBox(height: 20),
          PrimaryButton(
              label: tr(context, 'logout'),
              onTap: () async {
                try {
                  await AppScope.watch(context).logout();
                } catch (error) {
                  if (context.mounted) notice(context, error);
                }
              }),
        ];
      });
}

class ChangePasswordForm extends StatefulWidget {
  const ChangePasswordForm({super.key});
  @override
  State<ChangePasswordForm> createState() => _ChangePasswordFormState();
}

class _ChangePasswordFormState extends State<ChangePasswordForm> {
  final current = TextEditingController(),
      password = TextEditingController(),
      confirm = TextEditingController();
  bool busy = false;
  @override
  void dispose() {
    current.dispose();
    password.dispose();
    confirm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => WhiteCard(
          child: Column(children: [
        Text(tr(context, 'changePassword'),
            style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        field(context, tr(context, 'currentPassword'), current, secret: true),
        field(context, tr(context, 'newPassword'), password, secret: true),
        field(context, tr(context, 'confirmPassword'), confirm, secret: true),
        PrimaryButton(
            label: tr(context, 'save'),
            onTap: busy
                ? null
                : () async {
                    setState(() => busy = true);
                    try {
                      await clientOf(context)
                          .request('PATCH', '/profile/password', data: {
                        'current_password': current.text,
                        'new_password': password.text,
                        'password_confirmation': confirm.text
                      });
                      current.clear();
                      password.clear();
                      confirm.clear();
                      if (context.mounted) {
                        notice(context, tr(context, 'saved'));
                      }
                    } catch (error) {
                      if (context.mounted) notice(context, error);
                    } finally {
                      if (mounted) setState(() => busy = false);
                    }
                  }),
      ]));
}

class DashboardSection extends StatefulWidget {
  const DashboardSection(
      {super.key, required this.titleKey, required this.onMenu});
  final String titleKey;
  final VoidCallback onMenu;
  @override
  State<DashboardSection> createState() => _DashboardSectionState();
}

class _DashboardSectionState extends State<DashboardSection> {
  int page = 1;
  int? notificationCursor;
  final List<int?> notificationHistory = [];
  final search = TextEditingController();
  String query = '';
  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final path = switch (widget.titleKey) {
      'status' => '/status',
      'personalPartners' =>
        '/partners?page=$page&q=${Uri.encodeQueryComponent(query)}',
      'orderHistory' => '/orders?page=$page',
      'notifications' =>
        '/notifications${notificationCursor == null ? '' : '?cursor=$notificationCursor'}',
      _ => '/profile',
    };
    return ApiPage(
        path: path,
        title: tr(context, widget.titleKey),
        onMenu: widget.onMenu,
        builder: (context, data, reload) {
          if (widget.titleKey == 'status') {
            final status = data['status'];
            return [
              WhiteCard(
                  child: Text(
                      tr(context,
                          'office.status.ranks.${status['currentStatus']['code']}'),
                      style: Theme.of(context).textTheme.titleLarge)),
              const SizedBox(height: 12),
              WhiteCard(
                  child: Text(
                      '${tr(context, 'left')}: ${status['leftVolume']} Б\n${tr(context, 'right')}: ${status['rightVolume']} Б')),
              for (final row in status['statuses'] as List)
                WhiteCard(
                    margin: const EdgeInsets.only(top: 12),
                    child: ListTile(
                        leading: Icon(
                            row['achieved'] == true
                                ? Icons.check_circle
                                : Icons.lock_outline,
                            color: C.purple),
                        title: Text(
                            tr(context, 'office.status.ranks.${row['code']}')),
                        subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (row['purchase'] != null)
                                Text(
                                    '${tr(context, 'office.status.purchaseRequirement')}: ${row['purchase']['current']} / ${row['purchase']['required']}'),
                              Text(
                                  '${row['volume']['current']} / ${row['volume']['required']} ${tr(context, 'shell.units.points')}'),
                              if ((row['partners']['required'] as num) > 0) ...[
                                Text(
                                    '${row['partners']['current']} / ${row['partners']['required']} ${tr(context, 'partners')}'),
                                for (final partner
                                    in row['partners']['items'] as List? ?? [])
                                  Text(
                                      '${partner['firstName']} ${partner['lastName']} · ID ${partner['publicId']} · ${tr(context, 'office.status.ranks.${partner['statusCode']}')}'),
                              ],
                            ]))),
            ];
          }
          if (widget.titleKey == 'personalPartners') {
            return [
              TextField(
                  controller: search,
                  decoration: InputDecoration(labelText: tr(context, 'search')),
                  onSubmitted: (value) => setState(() {
                        query = value;
                        page = 1;
                      })),
              if ((data['items'] as List).isEmpty)
                WhiteCard(child: Text(tr(context, 'noData'))),
              for (final user in data['items'] as List)
                WhiteCard(
                    margin: const EdgeInsets.only(top: 12),
                    child: ListTile(
                        title: Text('${user['firstName']} ${user['lastName']}'),
                        subtitle: Text(
                            'ID ${user['publicId']}\n${officeDate(DateTime.parse(user['registeredAt']), withTime: true)}'))),
              _pagination(context, data['totalPages'] as int? ?? 1),
            ];
          }
          if (widget.titleKey == 'orderHistory') {
            final orders = data;
            return [
              if ((orders['data'] as List).isEmpty)
                WhiteCard(child: Text(tr(context, 'noData'))),
              for (final order in orders['data'] as List)
                WhiteCard(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                        title: Text(order['public_id']),
                        subtitle: Text(
                            '${tr(context, 'commerce.${order['status']}')} · ${formatMoney(order['total'])} ${tr(context, 'unit')}\n${officeDate(DateTime.parse(order['created_at']), withTime: true)}'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => Navigator.of(context).push(
                            CupertinoPageRoute<void>(
                                builder: (_) => OrderConfirmation(
                                    path: '/orders/${order['public_id']}',
                                    onMenu: widget.onMenu))))),
              _pagination(context, orders['meta']['last_page'] as int? ?? 1)
            ];
          }
          return [
            if ((data['data'] as List? ?? []).isEmpty)
              WhiteCard(child: Text(tr(context, 'noData'))),
            TextButton(
                onPressed: () async {
                  try {
                    await clientOf(context)
                        .request('POST', '/notifications/read-all');
                    if (!context.mounted) return;
                    await AppScope.watch(context).refreshNotificationCount();
                    reload();
                  } catch (error) {
                    if (context.mounted) notice(context, error);
                  }
                },
                child: Text(tr(context, 'markAllRead'))),
            for (final row in data['data'] as List? ?? [])
              WhiteCard(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                      title: Text(row['title']),
                      subtitle: Text(
                          '${row['message']}\n${officeDate(DateTime.parse(row['createdAt']), withTime: true)}'),
                      trailing: Icon(
                          row['isRead'] == true ? Icons.done_all : Icons.circle,
                          color: C.purple,
                          size: 18),
                      onTap: () async {
                        try {
                          await clientOf(context).request(
                              'PATCH', '/notifications/${row['id']}/read');
                          if (!context.mounted) return;
                          await AppScope.watch(context)
                              .refreshNotificationCount();
                          reload();
                          if (context.mounted &&
                              row['data']?['url'] is String) {
                            await openNotificationTarget(
                                context, row['data']['url'], widget.onMenu);
                          }
                        } catch (error) {
                          if (context.mounted) notice(context, error);
                        }
                      })),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              TextButton(
                  onPressed: notificationHistory.isEmpty
                      ? null
                      : () => setState(() => notificationCursor =
                          notificationHistory.removeLast()),
                  child: const Icon(Icons.chevron_left)),
              TextButton(
                  onPressed: data['meta']?['nextCursor'] == null
                      ? null
                      : () => setState(() {
                            notificationHistory.add(notificationCursor);
                            notificationCursor =
                                data['meta']['nextCursor'] as int;
                          }),
                  child: Text(tr(context, 'loadMore'))),
            ])
          ];
        });
  }

  Widget _pagination(BuildContext context, int total) =>
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        TextButton(
            onPressed: page > 1 ? () => setState(() => page--) : null,
            child: const Icon(Icons.chevron_left)),
        Text('$page / $total'),
        TextButton(
            onPressed: page < total ? () => setState(() => page++) : null,
            child: const Icon(Icons.chevron_right)),
      ]);
}

Future<void> showPartnerDetails(BuildContext context, JsonMap node) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) {
        final activity =
            PayoutActivity.fromJson(node['activity'] as JsonMap? ?? {});
        final volumes =
            RankVolumes.fromJson(node['rankVolumes'] as JsonMap? ?? {});
        Widget row(String key, Object? value) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 7),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(
                  child: Text(tr(context, key),
                      style: const TextStyle(color: C.muted))),
              const SizedBox(width: 12),
              Flexible(
                  child:
                      Text(value?.toString() ?? '—', textAlign: TextAlign.end)),
            ]));
        return DraggableScrollableSheet(
            expand: false,
            initialChildSize: .85,
            builder: (context, scroll) => ListView(
                  controller: scroll,
                  padding: const EdgeInsets.all(20),
                  children: [
                    ScreenTitle('${node['firstName']} ${node['lastName']}'),
                    row('ID', node['publicId']),
                    row(
                        'status',
                        tr(context,
                            'office.status.ranks.${node['status']?['code'] ?? 'none'}')),
                    row('sponsor', node['sponsorPublicId']),
                    row('leftBranch', node['leftBranchPublicId']),
                    row('rightBranch', node['rightBranchPublicId']),
                    row('office.partners.columns.registeredAt',
                        officeDate(DateTime.parse(node['registeredAt']))),
                    const Divider(),
                    row(
                        'cabinet.payouts.activity',
                        tr(
                            context,
                            activity.active
                                ? 'commerce.active'
                                : 'commerce.inactive')),
                    row('commerce.program', activity.program),
                    if (activity.expiresAt case final expiry?)
                      row('commerce.expiration',
                          officeDate(expiry, withTime: true)),
                    row('commerce.personalPv', formatMoney(activity.personal)),
                    row('commerce.withoutUpgrade',
                        formatMoney(activity.personalWithoutUpgrade)),
                    const Divider(),
                    SectionTitle(tr(context, 'cabinet.payouts.periodVolumes')),
                    row('left', formatMoney(activity.left)),
                    row('commerce.withoutUpgrade',
                        formatMoney(activity.leftWithoutUpgrade)),
                    row('right', formatMoney(activity.right)),
                    row('commerce.withoutUpgrade',
                        formatMoney(activity.rightWithoutUpgrade)),
                    row('commerce.matched',
                        formatMoney(node['activity']?['matched_pv'] ?? '0.00')),
                    const Divider(),
                    SectionTitle(tr(context, 'commerce.rankVolumes')),
                    row('left', formatMoney(volumes.left)),
                    row('commerce.withoutUpgrade',
                        formatMoney(volumes.leftWithoutUpgrade)),
                    row('right', formatMoney(volumes.right)),
                    row('commerce.withoutUpgrade',
                        formatMoney(volumes.rightWithoutUpgrade)),
                    if (activity.recalculatedAt == null)
                      Text(tr(context, 'commerce.projectionPending')),
                  ],
                ));
      },
    );

Future<void> openNotificationTarget(
    BuildContext context, String value, VoidCallback onMenu) async {
  final uri = Uri.tryParse(value);
  if (uri == null ||
      (uri.hasAuthority && uri.origin != clientOf(context).baseUri.origin)) {
    return;
  }
  final path = uri.path;
  final order = RegExp(r'^/office/orders/([^/]+)$').firstMatch(path);
  final Widget? screen = order != null
      ? OrderConfirmation(path: '/orders/${order.group(1)}', onMenu: onMenu)
      : switch (path) {
          '/office/balance' => BalanceScreen(onMenu: onMenu),
          '/office/tree' => TreeScreen(onMenu: onMenu),
          '/office/partners' =>
            DashboardSection(titleKey: 'personalPartners', onMenu: onMenu),
          '/office/orders' =>
            DashboardSection(titleKey: 'orderHistory', onMenu: onMenu),
          '/office/status' =>
            DashboardSection(titleKey: 'status', onMenu: onMenu),
          '/office/settings' => SettingsScreen(onMenu: onMenu),
          _ => null,
        };
  if (screen != null && context.mounted) {
    await Navigator.of(context).push(CupertinoPageRoute<void>(
        builder: (_) => Scaffold(body: SafeArea(child: screen))));
  }
}
