import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foreverlife_mobile/core/app_state.dart';
import 'package:foreverlife_mobile/core/theme.dart';
import 'package:foreverlife_mobile/data/api_client.dart';
import 'package:foreverlife_mobile/screens/api_screens.dart';
import 'package:foreverlife_mobile/widgets/ui.dart';
import 'mock_api_fixture.dart';

class _NoTokens implements TokenStore {
  @override
  Future<String?> read() async => null;
  @override
  Future<void> write(String value) async {}
  @override
  Future<void> clear() async {}
}

class _QuoteClient extends ApiClient {
  _QuoteClient() : super(store: _NoTokens());
  int reads = 0, writes = 0;
  String? submittedAmount;
  @override
  Future<JsonMap> request(String method, String path,
      {JsonMap? data, bool refresh = true}) async {
    if (method == 'GET') {
      reads++;
      return {
        'payment_amount': '12345.67',
        'currency': 'UZS',
        'fee_percent': '1.5',
        'exchange_rate': '10000.0000'
      };
    }
    writes++;
    submittedAmount = data?['amount'];
    return {'checkout_url': 'https://checkout.paycom.uz/fixture'};
  }
}

void main() {
  testWidgets('top-up shows the server quote and fee before creating a payment',
      (tester) async {
    final client = _QuoteClient();
    final controller =
        AppController(repository: const MockForeverApi(), apiClient: client);
    addTearDown(controller.dispose);
    String? opened;
    const channel = MethodChannel('foreverlife/links');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      opened = call.arguments as String;
      return null;
    });
    addTearDown(() => TestDefaultBinaryMessengerBinding
        .instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null));
    await tester.pumpWidget(AppScope(
        notifier: controller,
        child: MaterialApp(
            theme: appTheme(),
            home: Scaffold(
                body: Builder(
                    builder: (context) => TextButton(
                        onPressed: () => openWalletAction(context, 'topup'),
                        child: const Text('Open')))))));
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '10');
    await tester.tap(find.text('Рассчитать'));
    await tester.pumpAndSettle();
    expect(find.text('К оплате: 12345.67 UZS'), findsOneWidget);
    expect(find.text('Комиссия: 1.5%'), findsOneWidget);
    expect(client.writes, 0);
    await tester.enterText(find.byType(TextField), '11');
    await tester.pump();
    expect(find.text('К оплате: 12345.67 UZS'), findsNothing);
    await tester.tap(find.text('Рассчитать'));
    await tester.pumpAndSettle();
    expect(client.reads, 2);
    expect(client.writes, 0);
    await tester.tap(find.widgetWithText(PrimaryButton, 'Пополнить'));
    await tester.pumpAndSettle();
    expect(client.writes, 1);
    expect(client.submittedAmount, '11');
    expect(opened, 'https://checkout.paycom.uz/fixture');
    expect(find.byType(WalletAction), findsNothing);
  });
}
