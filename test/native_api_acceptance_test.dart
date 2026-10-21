import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foreverlife_mobile/data/api_client.dart';
import 'package:foreverlife_mobile/data/platform_token_store.dart';
import 'package:foreverlife_mobile/core/theme.dart';
import 'package:foreverlife_mobile/main.dart';
import 'package:foreverlife_mobile/screens/shop_screen.dart';

class NativeAcceptanceBinding extends LiveTestWidgetsFlutterBinding {
  @override
  bool get overrideHttpClient => false;
}

/// Run on a simulator with ClientPreviewSeeder in the isolated test database.
/// The ordinary unit suite skips this test because it requires native Keychain/Keystore.
void main() {
  if (const bool.fromEnvironment('RUN_NATIVE_ACCEPTANCE')) {
    NativeAcceptanceBinding();
  }
  testWidgets('native secure storage, direct API and shop transitions',
      (tester) async {
    const storage = PlatformTokenStore();
    final initial = ApiClient(store: storage);
    await tester.runAsync(() => initial.login('+998909991111', 'password'));
    final saved = await tester.runAsync(storage.read);
    expect(saved, isNotNull);
    initial.close();
    final restored = ApiClient(store: storage);
    await tester.pumpWidget(ForeverLifeApp(apiClient: restored));
    await tester.pumpAndSettle(const Duration(milliseconds: 100),
        EnginePhase.sendSemanticsUpdate, const Duration(seconds: 40));
    expect(find.text('Ожидаемые выплаты'), findsOneWidget);
    expect(restored.user?['publicId'], '99911111');
    await tester.tap(find.text('Магазин').last);
    await tester.pumpAndSettle(const Duration(milliseconds: 100),
        EnginePhase.sendSemanticsUpdate, const Duration(seconds: 40));
    await tester.ensureVisible(find.text('Парфюмерия').last);
    await tester.tap(find.text('Парфюмерия').last);
    await tester.pump(const Duration(milliseconds: 100));
    final surfaces =
        find.byKey(const ValueKey('shop-page-surface'), skipOffstage: false);
    expect(surfaces, findsNWidgets(2));
    for (final surface in tester.widgetList<Material>(surfaces)) {
      expect(surface.color, C.bg);
    }
    await tester.pumpAndSettle(const Duration(milliseconds: 100),
        EnginePhase.sendSemanticsUpdate, const Duration(seconds: 40));
    expect(find.byType(CategoryScreen), findsOneWidget);
    expect(find.text('AIRIA'), findsOneWidget);
    await tester.dragFrom(const Offset(2, 300), const Offset(500, 0));
    await tester.pumpAndSettle();
    expect(find.byType(CategoryScreen), findsNothing);
    expect(find.byType(ShopLanding), findsOneWidget);
    await tester.runAsync(restored.logout);
    await tester.pumpAndSettle();
    final savedAfterLogout =
        await tester.runAsync<String?>(() async => storage.read());
    final afterLogout = jsonDecode(savedAfterLogout!);
    expect(afterLogout['access'], isNull);
    expect(afterLogout['refresh'], isNull);
    expect(find.text('Войти'), findsWidgets);
    expect(tester.takeException(), isNull);
  }, skip: !const bool.fromEnvironment('RUN_NATIVE_ACCEPTANCE'));
}
