import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foreverlife_mobile/core/app_state.dart';
import 'package:foreverlife_mobile/core/l10n.dart';
import 'package:foreverlife_mobile/core/theme.dart';
import 'package:foreverlife_mobile/data/api_client.dart';
import 'package:foreverlife_mobile/data/models.dart';
import 'package:foreverlife_mobile/main.dart';
import 'package:foreverlife_mobile/screens/auth_screen.dart';
import 'package:foreverlife_mobile/screens/api_screens.dart';
import 'package:foreverlife_mobile/screens/balance_screen.dart';
import 'package:foreverlife_mobile/widgets/partner_suggest.dart';
import 'package:foreverlife_mobile/widgets/partner_tree.dart';
import 'package:foreverlife_mobile/widgets/tree_toolbar.dart';
import 'package:foreverlife_mobile/widgets/ui.dart';
import 'mock_api_fixture.dart';

class _Store implements TokenStore {
  @override
  Future<String?> read() async => null;
  @override
  Future<void> write(String value) async {}
  @override
  Future<void> clear() async {}
}

const _partner = <String, dynamic>{
  'id': 42,
  'publicId': '12345678',
  'firstName': 'Ali',
  'lastName': 'Karimov',
};

class _Client extends ApiClient {
  _Client() : super(store: _Store());
  final List<String> paths = [];
  JsonMap? transfer;
  bool read = false, loggedOut = false;
  bool rejectRegistration = true;
  @override
  Future<JsonMap> request(String method, String path,
      {JsonMap? data, bool refresh = true}) async {
    paths.add('$method $path');
    if (path == '/register' && method == 'POST') {
      if (rejectRegistration) {
        throw const ApiException(422, 'Invalid fields', {
          'phone': ['Invalid phone'],
          'first_name': ['First name required'],
          'last_name': ['Last name required'],
          'password': ['Password too short'],
          'password_confirmation': ['Passwords differ'],
          'sponsor_id': ['Invalid sponsor'],
          'agreement_accepted': ['Accept the agreement'],
        });
      }
      return {};
    }
    if (path == '/register') return {};
    if (path.startsWith('/register/sponsors?') ||
        path.startsWith('/balance/recipients?')) {
      return {
        'data': [_partner]
      };
    }
    if (path == '/balance/transfers') {
      transfer = data;
      return {};
    }
    if (path == '/notifications/unread-count') return {'count': read ? 0 : 2};
    if (path == '/notifications/read-all') {
      read = true;
      return {};
    }
    if (path == '/notifications') return {'data': [], 'meta': {}};
    if (path == '/status') {
      return {
        'status': {
          'currentStatus': {'code': 'leader'},
          'leftVolume': '5',
          'rightVolume': '8',
          'statuses': []
        }
      };
    }
    throw StateError('Unexpected request: $method $path');
  }

  @override
  Future<void> logout() async {
    loggedOut = true;
  }
}

Future<AppController> _pump(WidgetTester tester, Widget child,
    {_Client? client, MockForeverApi? repository}) async {
  final controller = AppController(
      repository: repository ?? const MockForeverApi(), apiClient: client)
    ..authenticated = true;
  addTearDown(controller.dispose);
  await tester.pumpWidget(MaterialApp(
      theme: appTheme(),
      builder: (context, child) =>
          AppScope(notifier: controller, child: child!),
      home: Scaffold(body: child)));
  await tester.pumpAndSettle();
  return controller;
}

class _Ledger extends MockForeverApi {
  final List<String?> cursors = [];
  @override
  Future<BalanceSummary> getBalance() async => const BalanceSummary(
      current: '0',
      gift: '0',
      sent: '81.20',
      received: '108.45',
      from: '2026-10-01',
      to: '2026-10-31');
  @override
  Future<TransactionPage> getTransactions(
      {String? cursor, int limit = 10}) async {
    cursors.add(cursor);
    MoneyTransaction transaction(String id, String date, String amount) =>
        MoneyTransaction(
            id: id,
            timestamp: DateTime.parse(date),
            nameKey: 'system',
            type: TransactionType.system,
            amount: amount);
    return switch (cursor) {
      null => TransactionPage(items: [
          transaction('a', '2026-10-20T19:10:00Z', '100.20'),
          transaction('b', '2026-10-20T19:05:00Z', '-80.65'),
        ], nextCursor: 'second'),
      'second' => TransactionPage(items: [
          transaction('c', '2026-10-20T19:00:00Z', '-0.55'),
          transaction('d', '2026-10-20T18:59:00Z', '8.25'),
        ], nextCursor: 'third'),
      _ => const TransactionPage(items: [], nextCursor: null),
    };
  }
}

void main() {
  test('daily net amounts retain signs, cents and large values', () {
    expect(sumMoney(['100.20', '-80.65', '-0.55']), '19.00');
    expect(sumMoney(['0.10', '-0.20']), '-0.10');
    expect(sumMoney(['-1.25', '-2.90']), '-4.15');
    expect(sumMoney(['90071992547409.99', '-0.01']), '90071992547409.98');
    expect(sumMoney(['-0.10', '0.10']), '0.00');
  });

  testWidgets(
      'daily totals include the next page and use Tashkent day boundaries',
      (tester) async {
    final ledger = _Ledger();
    await _pump(tester, BalanceScreen(onMenu: () {}), repository: ledger);
    expect(find.text('Октябрь 2026'), findsOneWidget);
    expect(find.text('2026-10-01 — 2026-10-31'), findsNothing);
    await tester.drag(find.byType(ListView).first, const Offset(0, -450));
    await tester.pumpAndSettle();
    expect(find.text('+19 у.е.'), findsOneWidget);
    expect(find.text('21 октября 2026'), findsOneWidget);
    expect(ledger.cursors.take(2), [null, 'second']);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'suggestions debounce input, ignore stale responses and clear old selection',
      (tester) async {
    final pending = <String, Completer<List<JsonMap>>>{};
    final selections = <JsonMap?>[];
    await _pump(
        tester,
        ListView(children: [
          PartnerSuggest(
              label: 'Partner',
              search: (query) =>
                  (pending[query] = Completer<List<JsonMap>>()).future,
              onSelected: selections.add)
        ]));
    await tester.enterText(find.byType(TextField), 'A');
    await tester.pump(const Duration(milliseconds: 350));
    expect(pending, isEmpty);
    await tester.enterText(find.byType(TextField), 'Al');
    await tester.pump(const Duration(milliseconds: 350));
    await tester.enterText(find.byType(TextField), 'Ali');
    await tester.pump(const Duration(milliseconds: 350));
    pending['Ali']!.complete([_partner]);
    await tester.pumpAndSettle();
    pending['Al']!.complete([
      {'id': 8, 'publicId': 'old', 'firstName': 'Old', 'lastName': 'Result'}
    ]);
    await tester.pumpAndSettle();
    expect(find.text('Old Result'), findsNothing);
    await tester.tap(find.text('Ali Karimov'));
    await tester.pumpAndSettle();
    expect(selections.last?['id'], 42);
    await tester.enterText(find.byType(TextField), 'New');
    expect(selections.last, isNull);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 350));
    expect(pending.containsKey('New'), isFalse);
  });

  testWidgets('suggestion failures can be retried and an empty result is shown',
      (tester) async {
    var attempts = 0;
    await _pump(
        tester,
        ListView(children: [
          PartnerSuggest(
              label: 'Partner',
              search: (_) async {
                if (++attempts == 1) throw StateError('Offline');
                return [];
              },
              onSelected: (_) {})
        ]));
    await tester.enterText(find.byType(TextField), 'Ali');
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Не удалось выполнить поиск. Повторить'));
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();
    expect(attempts, 2);
    expect(find.text('Нет данных'), findsOneWidget);
  });

  testWidgets(
      'transfer submits a selected recipient and rejects edited unselected input',
      (tester) async {
    final client = _Client();
    await _pump(tester, WalletAction(action: 'send', client: client),
        client: client);
    final inputs = find.byType(TextField);
    await tester.enterText(inputs.first, 'Ali');
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ali Karimov'));
    await tester.enterText(inputs.last, '12.50');
    await tester.enterText(inputs.first, 'X');
    await tester.tap(find.widgetWithText(PrimaryButton, 'Отправить'));
    await tester.pumpAndSettle();
    expect(client.transfer, isNull);
    expect(find.text('Выберите партнёра из подсказок'), findsOneWidget);
    await tester.enterText(inputs.first, 'Ali');
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ali Karimov'));
    await tester.tap(find.widgetWithText(PrimaryButton, 'Отправить'));
    await tester.pumpAndSettle();
    expect(client.transfer?['recipient_id'], 42);
    expect(client.transfer?['amount'], '12.50');
  });

  testWidgets('registration errors are attached to their corresponding fields',
      (tester) async {
    final client = _Client();
    await _pump(
        tester, AuthScreen(client: client, onAuthenticated: () async {}),
        client: client);
    await tester.tap(find.text('Регистрация').last);
    await tester.pumpAndSettle();
    final suggestion = find.byType(PartnerSuggest);
    await tester.ensureVisible(suggestion);
    await tester.enterText(
        find.descendant(of: suggestion, matching: find.byType(TextField)),
        'Ali');
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Ali Karimov'));
    await tester.tap(find.text('Ali Karimov'));
    await tester
        .ensureVisible(find.widgetWithText(PrimaryButton, 'Продолжить'));
    await tester.tap(find.widgetWithText(PrimaryButton, 'Продолжить'));
    await tester.pumpAndSettle();
    for (final pair in <(String, String)>[
      ('Телефон', 'Invalid phone'),
      ('Имя', 'First name required'),
      ('Фамилия', 'Last name required'),
      ('Пароль', 'Password too short'),
      ('Подтвердите пароль', 'Passwords differ'),
      ('Спонсор', 'Invalid sponsor'),
    ]) {
      final text = tester.widget<TextField>(find.byWidgetPredicate((widget) =>
          widget is TextField && widget.decoration?.labelText == pair.$1));
      expect(text.decoration?.errorText, pair.$2);
    }
    expect(find.text('Invalid fields'), findsNothing);
    await tester.ensureVisible(find.text('Accept the agreement'));
    expect(find.text('Accept the agreement'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'payout links keep the safe top bar and the burger opens the menu',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    tester.view.padding = const FakeViewPadding(top: 44);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPadding);
    final client = _Client();
    await _pump(tester, const HomeShell(), client: client);
    final status = find.text('Ваш статус');
    await tester.scrollUntilVisible(status, 300,
        scrollable: find.byType(Scrollable).first);
    await tester.tap(status);
    await tester.pumpAndSettle();
    expect(
        tester.getTopLeft(find.byType(AppTopBar)).dy, greaterThanOrEqualTo(44));
    await tester.tap(find.byTooltip('Меню'));
    await tester.pumpAndSettle();
    expect(find.text('Выйти').hitTestable(), findsOneWidget);
    expect(find.text('Избранное'), findsNothing);
    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Выплаты').last);
    await tester.pumpAndSettle();
    final balance = find.textContaining('Баланс:');
    await tester.scrollUntilVisible(balance, 300,
        scrollable: find.byType(Scrollable).first);
    await tester.ensureVisible(balance);
    await tester.pumpAndSettle();
    await tester.tap(balance);
    await tester.pumpAndSettle();
    expect(find.byType(BalanceScreen), findsOneWidget);
    await tester.tap(find.byTooltip('Меню'));
    await tester.pumpAndSettle();
    expect(find.text('Выйти').hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'bell badge updates after reading notifications and menu provides logout',
      (tester) async {
    final client = _Client();
    final controller = await _pump(tester, const HomeShell(), client: client);
    final badge = find.byKey(const ValueKey('notification-badge'));
    expect(tester.widget<Badge>(badge).isLabelVisible, isTrue);
    expect(controller.unreadNotifications, 2);
    await tester.tap(find.byTooltip('Уведомления'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Прочитать все'));
    await tester.pumpAndSettle();
    expect(controller.unreadNotifications, 0);
    expect(tester.widget<Badge>(badge).isLabelVisible, isFalse);
    await tester.tap(find.byTooltip('Меню'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Выйти').hitTestable());
    await tester.pumpAndSettle();
    expect(client.loggedOut, isTrue);
    expect(controller.authenticated, isFalse);
  });

  testWidgets(
      'PartnerTree preserves left and right slots and loads unknown children on expand',
      (tester) async {
    final loaded = <String>[];
    (String, String)? placement;
    final root = <String, dynamic>{
      ..._partner,
      'isExpanded': false,
      'leftBranchPublicId': '87654321',
      'status': {'code': 'none'}
    };
    await _pump(
        tester,
        ListView(children: [
          PartnerTree(
              root: root,
              loadChildren: (id) async {
                loaded.add(id);
                return {...root, 'isExpanded': true, 'children': []};
              },
              onDetails: (_) {},
              onPlace: (parentId, side) => placement = (parentId, side))
        ]));
    final expand = find.bySemanticsLabel('Развернуть ветку');
    final collapse = find.bySemanticsLabel('Свернуть ветку');
    expect(find.text('Добавить слева'), findsNothing);
    await tester.tap(expand);
    await tester.pumpAndSettle();
    expect(loaded, ['12345678']);
    expect(find.text('Добавить слева'), findsOneWidget);
    expect(find.text('Добавить справа'), findsOneWidget);
    await tester.tap(find.byTooltip('Центрировать дерево'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Добавить слева'));
    await tester.pumpAndSettle();
    expect(placement, ('12345678', 'left'));
    await tester.tap(collapse);
    await tester.pumpAndSettle();
    expect(find.text('Добавить слева'), findsNothing);
    await tester.tap(expand);
    await tester.pumpAndSettle();
    expect(find.text('Ветка не занята'), findsNWidgets(2));
    expect(loaded, ['12345678']);
    expect(tester.takeException(), isNull);
  });

  testWidgets('tree toolbar switches to the list view like the web',
      (tester) async {
    (String, String)? placement;
    final root = <String, dynamic>{
      ..._partner,
      'isExpanded': true,
      'children': [],
      'status': {'code': 'none'}
    };
    var mode = TreeViewMode.tree;
    var reset = false;
    await _pump(
        tester,
        StatefulBuilder(
            builder: (context, setState) => ListView(children: [
                  PartnerTree(
                      root: root,
                      viewMode: mode,
                      toolbar: TreeToolbar(
                        search: (_) async => [],
                        onSelectPartner: (_) {},
                        onReset: () => reset = true,
                        isViewingOwnTree: true,
                        viewMode: mode,
                        onViewModeChange: (value) =>
                            setState(() => mode = value),
                      ),
                      loadChildren: (_) async => root,
                      onDetails: (_) {},
                      onPlace: (parentId, side) =>
                          placement = (parentId, side))
                ])));
    expect(find.text('Ветка не занята'), findsNWidgets(2));
    await tester.tap(find.text('Список'));
    await tester.pumpAndSettle();
    expect(find.text('левая ветка'), findsOneWidget);
    expect(find.text('ID 12345678'), findsOneWidget);
    await tester.tap(find.text('Добавить справа'));
    expect(placement, ('12345678', 'right'));
    await tester.tap(find.byTooltip('Моё дерево'));
    expect(reset, isFalse);
    await tester.tap(find.text('Дерево'));
    await tester.pumpAndSettle();
    expect(find.text('Ветка не занята'), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });
}
