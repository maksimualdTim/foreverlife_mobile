import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:foreverlife_mobile/core/app_state.dart';
import 'package:foreverlife_mobile/core/l10n.dart';
import 'package:foreverlife_mobile/core/theme.dart';
import 'package:foreverlife_mobile/data/models.dart';
import 'package:foreverlife_mobile/screens/payouts_screen.dart';
import 'mock_api_fixture.dart';

class PeriodRepository extends MockForeverApi {
  int requests = 0;
  int? selected;

  @override
  Future<PayoutSummary> getPayouts({int? periodId}) async {
    requests++;
    selected = periodId;
    return PayoutSummary.fromJson({
      'payouts': {
        'period': {
          'id': periodId ?? 2,
          'year': 2026,
          'month': periodId == 1 ? 9 : 10,
          'starts_at': '2026-10-07T19:00:00Z',
          'ends_at': '2026-11-07T19:00:00Z',
          'status': 'open'
        },
        'periods': [
          for (var id = 2; id > 0; id--)
            {
              'id': id,
              'year': 2026,
              'month': id + 8,
              'starts_at': '2026-10-07T19:00:00Z',
              'ends_at': '2026-11-07T19:00:00Z',
              'status': 'open'
            }
        ],
        'isCurrent': periodId != 1,
        'total': '90071992547409.99',
        'localTotal': '100000000000001',
        'bonuses': {
          'cashback': '0.10',
          'invite': '0.20',
          'binary': '0.30',
          'pool': '215.41',
          'source': 'projection'
        },
        'remainingPv': '12.66',
        'matchedPv': '15.50',
        'wallets': {'regular_balance': '123.45', 'gift_balance': '18.90'},
        'activity': {
          'personal_pv': '12.34',
          'personal_pv_without_upgrade': '10.00',
          'left_pv': '15.50',
          'right_pv': '20.10',
          'is_active': false,
          'program': 'B'
        },
        'rankCode': 'leader',
      },
      'user': {'publicId': '12345678'},
      'region': {'currency': 'UZS'},
    });
  }
}

void main() {
  test(
      'server totals retain exact decimals and are not reconstructed from components',
      () async {
    final summary = await PeriodRepository().getPayouts();
    expect(summary.expected, '90071992547409.99');
    expect(summary.gift, '0.10');
    expect(summary.pool, '215.41');
    expect(summary.giftBalance, '18.90');
    expect(summary.remainingPv, '12.66');
    expect(formatMoney(summary.expected), '90 071 992 547 409,99');
    expect(sumMoney(['0.10', '0.20']), '0.30');
  });

  testWidgets(
      'payouts always load the current period without a filter or duplicate requests',
      (tester) async {
    final repository = PeriodRepository();
    final controller = AppController(repository: repository);
    addTearDown(controller.dispose);
    await tester.pumpWidget(AppScope(
        notifier: controller,
        child: MaterialApp(
            theme: appTheme(),
            home:
                Scaffold(body: PayoutsScreen(onMenu: () {}, active: false)))));
    await tester.pumpAndSettle();
    expect(find.text('90 071 992 547 409,99 у.е.'), findsOneWidget);
    expect(find.text('Pool Bonus'), findsOneWidget);
    expect(find.text('215,41 у.е.'), findsOneWidget);
    expect(repository.requests, 1);
    controller.notifyListeners();
    await tester.pumpAndSettle();
    expect(repository.requests, 1);
    expect(find.byType(DropdownButtonFormField<int>), findsNothing);
    expect(repository.selected, isNull);
    controller.setLanguage(AppLanguage.uz);
    await tester.pumpAndSettle();
    expect(repository.selected, isNull);
    expect(repository.requests, 2);
    expect(tester.takeException(), isNull);
  });
}
