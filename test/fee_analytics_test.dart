import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:phintech/admin_app/views/fees/fee_analytics_card.dart';

void main() {
  final vouchers = <Map<String, dynamic>>[
    for (var i = 0; i < 12; i++)
      {
        'className': i < 6 ? 'Class 5' : 'Nursery',
        'month': i.isEven ? 'December 2026' : 'November 2026',
        'total': 5300,
        'status': i < 8 ? 'paid' : 'overdue',
      },
  ];

  for (final width in [390.0, 1200.0]) {
    testWidgets('analytics card renders at width $width', (tester) async {
      tester.view.physicalSize = Size(width, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: FeeAnalyticsCard(vouchers: vouchers),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 1600));
      expect(tester.takeException(), isNull);
      expect(find.text('Fees Analytics'), findsOneWidget);
      expect(find.text('67%'), findsOneWidget);
    });
  }
}
