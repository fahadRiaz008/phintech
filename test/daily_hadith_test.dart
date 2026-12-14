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
      expect(
        h.arabic.isNotEmpty && h.urdu.isNotEmpty && h.source.isNotEmpty,
        isTrue,
      );
    }
  });

  for (final size in [const Size(390, 300), const Size(1160, 232)]) {
    testWidgets('hadith banner card renders at $size', (tester) async {
      tester.view.physicalSize = Size(size.width + 32, size.height + 32);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: size.width,
                height: size.height,
                child: const HadithBannerCard(
                  stats: [
                    BannerStat(Icons.people_rounded, '12 Teachers'),
                    BannerStat(Icons.school_rounded, '340 Students'),
                    BannerStat(Icons.meeting_room_rounded, '12 Classes'),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 900));
      expect(tester.takeException(), isNull);
    });
  }

  for (final width in [320.0, 1200.0]) {
    testWidgets('hadith strip renders at width $width', (tester) async {
      tester.view.physicalSize = Size(width, 400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            backgroundColor: Color(0xFF0E7C86),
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

  for (final size in [const Size(358, 300), const Size(1160, 268)]) {
    testWidgets('all 30 ahadith fit in full at $size', (tester) async {
      tester.view.physicalSize = Size(size.width + 32, size.height + 32);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      for (final hadith in kDailyAhadith) {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Padding(
                padding: const EdgeInsets.all(16),
                child: SizedBox(
                  width: size.width,
                  height: size.height,
                  child: HadithBannerCard(
                    hadith: hadith,
                    stats: const [
                      BannerStat(Icons.people_rounded, '12 Teachers'),
                      BannerStat(Icons.school_rounded, '340 Students'),
                      BannerStat(Icons.meeting_room_rounded, '12 Classes'),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 900));
        expect(
          tester.takeException(),
          isNull,
          reason: 'overflow for: ${hadith.source}',
        );
        // Arabic and Urdu render in full (no ellipsis truncation).
        expect(find.text(hadith.arabic), findsOneWidget);
        expect(find.text(hadith.urdu), findsOneWidget);
      }
    });
  }

  // Mobile tightening: count/date pills are gone below 600px,
  // present (unchanged) at web widths.
  for (final width in [390.0, 1200.0]) {
    testWidgets('hadith stat pills visibility at width $width', (tester) async {
      tester.view.physicalSize = Size(width, 420);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Padding(
              padding: EdgeInsets.all(16),
              child: SizedBox(
                height: 300,
                child: HadithBannerCard(
                  stats: [
                    BannerStat(Icons.people_rounded, '12 Teachers'),
                    BannerStat(Icons.school_rounded, '340 Students'),
                    BannerStat(
                      Icons.calendar_month_rounded,
                      'Mon, 14 Dec 2026',
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 900));
      expect(tester.takeException(), isNull);
      expect(find.text('Lesson of the Day'), findsOneWidget);
      if (width < 600) {
        expect(find.text('12 Teachers'), findsNothing);
        expect(find.text('340 Students'), findsNothing);
        expect(find.text('Mon, 14 Dec 2026'), findsNothing);
      } else {
        expect(find.text('12 Teachers'), findsOneWidget);
        expect(find.text('340 Students'), findsOneWidget);
        expect(find.text('Mon, 14 Dec 2026'), findsOneWidget);
      }
    });
  }

  for (final width in [320.0, 390.0]) {
    testWidgets('longest hadith fits without overflow at width $width', (
      tester,
    ) async {
      final longest = kDailyAhadith.reduce(
        (a, b) =>
            (a.arabic.length + a.urdu.length) >=
                (b.arabic.length + b.urdu.length)
            ? a
            : b,
      );
      tester.view.physicalSize = Size(width, 420);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                height: 300,
                child: HadithBannerCard(
                  hadith: longest,
                  stats: const [
                    BannerStat(Icons.people_rounded, '12 Teachers'),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 900));
      expect(tester.takeException(), isNull);
      expect(find.text(longest.arabic), findsOneWidget);
      expect(find.text(longest.urdu), findsOneWidget);
      expect(find.text('12 Teachers'), findsNothing);
    });
  }
}
