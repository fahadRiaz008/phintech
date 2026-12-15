// Summary band labels must never truncate: long stat labels stay
// fully visible (strip scrolls sideways on phones), title and
// subtitle wrap instead of ellipsising.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:phintech/widgets/glass_polish.dart';

void main() {
  for (final width in [320.0, 360.0, 390.0, 1024.0]) {
    testWidgets('summary band full labels at ${width}px', (tester) async {
      tester.view.physicalSize = Size(width, 700);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(14),
              child: GlassSummaryBand(
                title: 'Students & Admissions Overview',
                subtitle: 'Every student record, all in one place',
                icon: Icons.school_rounded,
                gradientColors: const [Color(0xFF0E7C86), Color(0xFF155E75)],
                stats: const [
                  GlassStat(
                    icon: Icons.groups_rounded,
                    label: 'Total Students',
                    value: 120,
                  ),
                  GlassStat(
                    icon: Icons.meeting_room_rounded,
                    label: 'Class Assignments',
                    value: 48,
                  ),
                  GlassStat(
                    icon: Icons.person_add_rounded,
                    label: 'In Selected Class',
                    value: 10,
                  ),
                  GlassStat(
                    icon: Icons.check_circle_rounded,
                    label: 'Present Today',
                    value: 105,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 900));
      expect(tester.takeException(), isNull);
      // No ellipsis anywhere in the band.
      for (final text in tester.widgetList<Text>(find.byType(Text))) {
        expect(text.overflow, isNot(TextOverflow.ellipsis));
      }
      expect(find.text('Class Assignments'), findsOneWidget);
      expect(find.text('In Selected Class'), findsOneWidget);
      // Stats strip scrolls sideways only when pills cannot all
      // fit; when they fit there is no sideways scrollable, so a
      // wheel/drag over the card scrolls the page instead.
      expect(
        find.byType(SingleChildScrollView),
        width < 1024 ? findsOneWidget : findsNothing,
      );
    });
  }
}
