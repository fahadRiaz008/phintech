import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:phintech/widgets/daily_hadith.dart';

void main() {
  test('hadith rotates daily and stays in range', () {
    final a = hadithOfTheDay(DateTime(2026, 12, 13));
    final b = hadithOfTheDay(DateTime(2026, 12, 14));
    expect(a.arabic, isNot(b.arabic));
    expect(kDailyAhadith.length, 30);
    for (final h in kDailyAhadith) {
      expect(h.arabic.isNotEmpty && h.urdu.isNotEmpty && h.source.isNotEmpty,
          isTrue);
    }
  });

  for (final width in [320.0, 1200.0]) {
    testWidgets('hadith strip renders at width $width', (tester) async {
      tester.view.physicalSize = Size(width, 400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            backgroundColor: Color(0xFF5B5FEF),
            body: Padding(
              padding: EdgeInsets.all(16),
              child: DailyHadithStrip(),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 900));
      expect(tester.takeException(), isNull);
    });
  }
}
