import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foreverlife_mobile/core/app_state.dart';
import 'package:foreverlife_mobile/core/theme.dart';
import 'package:foreverlife_mobile/widgets/status_view.dart';
import 'mock_api_fixture.dart';

Map<String, dynamic> _row(String code, bool achieved,
        {Map<String, dynamic>? purchase, List<Map>? partners}) =>
    {
      'code': code,
      'achieved': achieved,
      'purchase': purchase,
      'volume': {'current': '1200.50', 'required': 3000},
      'partners': {
        'current': partners?.length ?? 0,
        'required': 2,
        'items': partners ?? [],
      },
    };

void main() {
  testWidgets('status view fits a phone and expands counted partners',
      (tester) async {
    tester.view.physicalSize = const Size(375, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final controller = AppController(repository: const MockForeverApi());
    addTearDown(controller.dispose);
    final status = {
      'currentStatus': {'code': 'partner'},
      'leftVolume': '125400.50',
      'rightVolume': '98000.00',
      'statuses': [
        _row('partner', true, purchase: {'current': 1, 'required': 1}),
        _row('leader', false, partners: [
          {
            'publicId': '12345678',
            'firstName': 'Aigerim',
            'lastName': 'Nurlanovna',
            'statusCode': 'partner',
          }
        ]),
        _row('bronze', false),
      ],
    };
    await tester.pumpWidget(MaterialApp(
        theme: appTheme(),
        home: AppScope(
            notifier: controller,
            child: Scaffold(
                body: Builder(
                    builder: (context) => ListView(
                        padding: const EdgeInsets.all(16),
                        children: statusView(context, status)))))));
    await tester.pumpAndSettle();

    expect(find.text('Партнер'), findsWidgets);
    expect(find.text('Aigerim Nurlanovna'), findsNothing);
    await tester.tap(find.byIcon(Icons.keyboard_arrow_down));
    await tester.pumpAndSettle();
    expect(find.text('Aigerim Nurlanovna'), findsOneWidget);
    expect(find.text('ID: 12345678'), findsOneWidget);
    // Locked statuses never expose the toggle.
    expect(find.byIcon(Icons.keyboard_arrow_down), findsOneWidget);
  });
}
