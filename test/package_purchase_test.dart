import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foreverlife_mobile/core/app_state.dart';
import 'package:foreverlife_mobile/core/theme.dart';
import 'package:foreverlife_mobile/data/api_client.dart';
import 'package:foreverlife_mobile/data/models.dart';
import 'package:foreverlife_mobile/screens/api_screens.dart';
import 'mock_api_fixture.dart';

class _NoStore implements TokenStore {
  @override
  Future<String?> read() async => null;
  @override
  Future<void> write(String value) async {}
  @override
  Future<void> clear() async {}
}

/// Answers the set page with the given purchase terms.
class _FakeClient extends ApiClient {
  _FakeClient(this.terms) : super(store: _NoStore());
  final JsonMap terms;
  @override
  Future<JsonMap> get(String path) async => {
        'variant': {
          'image': null,
          'price': '5000000.00',
          'available': true,
          'contents': [
            {'name': 'Полный набор', 'quantity': 12, 'image': null}
          ],
        },
        'region': {'currency': 'UZS'},
        ...terms,
      };
}

Future<void> _open(WidgetTester tester, JsonMap terms) async {
  tester.view.physicalSize = const Size(375, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final controller = AppController(
      repository: const MockForeverApi(), apiClient: _FakeClient(terms));
  addTearDown(controller.dispose);
  await tester.pumpWidget(AppScope(
      notifier: controller,
      child: MaterialApp(
          theme: appTheme(),
          home: ServerProgramVariantScreen(
              onMenu: () {},
              program: const Program(
                  id: 'elite', pv: '500', months: 15, price: '5000000.00'),
              variant: const ProgramVariant(
                  id: '7', titleKey: 'Classic', image: '', contents: [])))));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('ELITE on a running PRO is shown as an upgrade', (tester) async {
    await _open(tester, {
      'upgradeOnly': true,
      'upgrade': {
        'source': 'PRO',
        'unitsTotal': '100.00',
        'localTotal': '1000000.00',
        'points': '100.00',
        'expiresAt': '2028-03-23T18:32:29.000000Z',
        'contents': [
          {'name': 'Доплатный товар', 'quantity': 1, 'image': null}
        ],
      },
      'notice': null,
    });
    expect(find.text('1000000.00 UZS'), findsOneWidget);
    expect(find.text('5000000.00 UZS'), findsNothing);
    expect(find.text('Доплатный товар'), findsOneWidget);
    expect(find.text('Полный набор'), findsNothing);
    expect(find.text('У вас действует PRO, поэтому вы платите только разницу.'),
        findsOneWidget);
    expect(find.text('Обновить пакет'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a package that lowers the running one comes with a warning',
      (tester) async {
    const message = 'После оплаты пакет понизится до PRO.';
    await _open(tester, {
      'upgradeOnly': false,
      'upgrade': null,
      'notice': {'type': 'downgrade', 'message': message},
    });
    expect(find.text(message), findsOneWidget);
    expect(find.text('Полный набор'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
