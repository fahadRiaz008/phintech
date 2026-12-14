import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:phintech/teachers_app/utils/AppColors/app_colors.dart';
import 'package:phintech/widgets/glass_polish.dart';

void main() {
  for (final width in [360.0, 1200.0]) {
    testWidgets('glass polish widgets render at width $width', (tester) async {
      tester.view.physicalSize = Size(width, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              padding: EdgeInsets.all(16),
              child: Column(
                children: [
                  GlassSummaryBand(
                    title: 'Teaching Staff',
                    subtitle: 'Our teachers — the pride of our school',
                    icon: Icons.person_rounded,
                    gradientColors: [AppColors.primary, Color(0xFF12808C)],
                    stats: [
                      GlassStat(
                        icon: Icons.people_rounded,
                        label: 'Teachers',
                        value: 12,
                      ),
                      GlassStat(
                        icon: Icons.meeting_room_rounded,
                        label: 'Class Assignments',
                        value: 34,
                      ),
                      GlassStat(
                        icon: Icons.school_rounded,
                        label: 'Classes',
                        value: 12,
                      ),
                    ],
                  ),
                  SizedBox(height: 16),
                  StaggeredItem(
                    index: 3,
                    child: PressScale(
                      child: Card(child: ListTile(title: Text('Card'))),
                    ),
                  ),
                  GlassEmptyState(
                    icon: Icons.school_rounded,
                    title: 'No students found',
                    subtitle: 'Admit a student to get started.',
                    color: AppColors.homework,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 1500));
      expect(tester.takeException(), isNull);
      expect(find.text('Teaching Staff'), findsOneWidget);
      expect(find.text('34'), findsOneWidget);
      expect(find.text('No students found'), findsOneWidget);
    });
  }

  // Mobile tightening (<600 compact, >=600 unchanged).
  for (final width in [320.0, 390.0, 1200.0]) {
    testWidgets('compact shared widgets render at width $width', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const GlassSummaryBand(
                    title: 'Teaching Staff',
                    subtitle: 'Our teachers — the pride of our school',
                    icon: Icons.person_rounded,
                    gradientColors: [AppColors.primary, Color(0xFF12808C)],
                    stats: [
                      GlassStat(
                        icon: Icons.people_rounded,
                        label: 'Teachers',
                        value: 12,
                      ),
                      GlassStat(
                        icon: Icons.meeting_room_rounded,
                        label: 'Class Assignments',
                        value: 34,
                      ),
                      GlassStat(
                        icon: Icons.school_rounded,
                        label: 'Classes',
                        value: 12,
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  ModernInnerHeader(
                    title: 'Class Timetable',
                    subtitle: 'Weekly periods for Grade 10-A',
                    icon: Icons.schedule_rounded,
                    onBack: () {},
                  ),
                  const SizedBox(height: 14),
                  const TimelineTile(
                    time: '08:00 AM',
                    periodLabel: 'P1',
                    subject: 'Mathematics',
                    meta: 'Grade 10-A • Room 204 • Sir Ahmed',
                    highlighted: true,
                  ),
                  const TimelineTile(
                    time: '09:00 AM',
                    periodLabel: 'P2',
                    subject: 'English',
                    meta: 'Grade 10-A • Room 204',
                    isLast: true,
                  ),
                  const Row(
                    children: [
                      SubjectPill(subject: 'Mathematics'),
                      SizedBox(width: 8),
                      Expanded(
                        child: DayChip(
                          label: 'MON',
                          selected: true,
                          isToday: true,
                          color: AppColors.primary,
                          onTap: _noop,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  const SoftCard(
                    key: Key('soft-default'),
                    child: SizedBox(height: 20),
                  ),
                  const SizedBox(height: 10),
                  const SoftCard(
                    key: Key('soft-explicit'),
                    padding: EdgeInsets.all(20),
                    child: SizedBox(height: 20),
                  ),
                  const GlassEmptyState(
                    icon: Icons.school_rounded,
                    title: 'No students found',
                    subtitle: 'Admit a student to get started.',
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 1500));
      expect(tester.takeException(), isNull);
      final compact = width < 600;
      // DayChip: 46 mobile / 54 web.
      expect(tester.getSize(find.byType(DayChip)).height, compact ? 46 : 54);
      // SoftCard default padding: 12 mobile / 16 web (20 child + 2 border).
      expect(
        tester.getSize(find.byKey(const Key('soft-default'))).height,
        compact ? 46 : 54,
      );
      // Explicit padding is never overridden.
      expect(tester.getSize(find.byKey(const Key('soft-explicit'))).height, 62);
    });
  }
}

void _noop() {}
