import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:phintech/widgets/daily_hadith.dart';
import 'package:phintech/widgets/glass_polish.dart';

void main() {
  for (final width in [320.0, 360.0, 390.0, 768.0, 1024.0, 1440.0]) {
    testWidgets('header + hadith banner responsive at $width',
        (tester) async {
      tester.view.physicalSize = Size(width, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  ModernDashboardHeader(
                    greeting: 'Good Morning 👋',
                    name: const Text(
                      'Muhammad Fahad Riaz',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          fontSize: 20, fontWeight: FontWeight.w800),
                    ),
                    roleLabel: 'STUDENT',
                    roleIcon: Icons.backpack_rounded,
                    showMenu: true,
                    onChangePassword: () {},
                    onNotifications: () {},
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    height: width >= 1024 ? 268 : 300,
                    child: const HadithBannerCard(
                      stats: [
                        BannerStat(Icons.people_rounded, '12 Teachers'),
                        BannerStat(Icons.school_rounded, '340 Students'),
                        BannerStat(Icons.calendar_month_rounded,
                            'Sun, 13 Dec 2026'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 900));
      expect(tester.takeException(), isNull,
          reason: 'overflow at width $width');
      expect(find.text('Lesson of the Day'), findsOneWidget);
    });
  }
}
