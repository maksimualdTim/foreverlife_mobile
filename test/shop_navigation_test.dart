import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foreverlife_mobile/core/theme.dart';
import 'package:foreverlife_mobile/main.dart';
import 'package:foreverlife_mobile/screens/shop_screen.dart';
import 'mock_api_fixture.dart';

void main() {
  testWidgets(
      'shop pages remain opaque and preserve forward and iOS swipe-back transitions',
      (tester) async {
    await tester.pumpWidget(const ForeverLifeApp(repository: MockForeverApi()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Магазин').last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Парфюмерия').last);
    await tester.tap(find.text('Парфюмерия').last);
    await tester.pump(const Duration(milliseconds: 100));
    final surfaces =
        find.byKey(const ValueKey('shop-page-surface'), skipOffstage: false);
    expect(surfaces, findsNWidgets(2));
    for (final element in surfaces.evaluate()) {
      expect((element.widget as Material).color, C.bg);
      expect(
          (element.renderObject! as RenderBox).size.height, greaterThan(400));
    }
    await tester.pumpAndSettle();
    expect(find.text('Éclat'), findsOneWidget);
    await tester.dragFrom(const Offset(2, 300), const Offset(650, 0));
    await tester.pumpAndSettle();
    expect(find.byType(ShopLanding), findsOneWidget);
    expect(find.byType(CategoryScreen), findsNothing);
    expect(find.text('Éclat'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
