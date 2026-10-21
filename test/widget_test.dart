import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foreverlife_mobile/main.dart';
import 'mock_api_fixture.dart';
import 'package:foreverlife_mobile/core/l10n.dart';

void main() {
  testWidgets('payouts to balance tab and RU UZ KZ language switch',
      (tester) async {
    await tester.pumpWidget(const ForeverLifeApp(repository: MockForeverApi()));
    await tester.pumpAndSettle();
    expect(find.text('Ожидаемые выплаты'), findsOneWidget);
    await tester.tap(find.text('Баланс').last);
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).first, const Offset(0, -350));
    await tester.pumpAndSettle();
    expect(find.text('Транзакции'), findsOneWidget);
    await tester.tap(find.text('RU').first);
    await tester.pumpAndSettle();
    await tester.tap(find.byWidgetPredicate((widget) =>
        widget is CheckedPopupMenuItem<AppLanguage> &&
        widget.value == AppLanguage.uz));
    await tester.pumpAndSettle();
    expect(find.text('Tranzaksiyalar'), findsOneWidget);
    await tester.tap(find.text('UZ').first);
    await tester.pumpAndSettle();
    await tester.tap(find.byWidgetPredicate((widget) =>
        widget is CheckedPopupMenuItem<AppLanguage> &&
        widget.value == AppLanguage.kz));
    await tester.pumpAndSettle();
    expect(find.text('Транзакциялар'), findsOneWidget);
  });
}
