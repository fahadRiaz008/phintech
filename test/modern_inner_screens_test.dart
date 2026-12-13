import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:phintech/teachers_app/utils/AppColors/app_colors.dart';
import 'package:phintech/widgets/glass_polish.dart';

Widget _harness(double width, Widget child) {
  return MaterialApp(
    home: Scaffold(
      backgroundColor: AppColors.background,
      body: SizedBox(
        width: width,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: child,
        ),
      ),
    ),
  );
}

void main() {
  test('subject colours are consistent and distinct', () {
    expect(SubjectColors.of('Mathematics'),
        SubjectColors.of(' mathematics '));
    expect(SubjectColors.of('English'),
        isNot(SubjectColors.of('Science')));
    expect(SubjectColors.of(''), AppColors.primary);
    expect(SubjectColors.iconOf('Computer'), Icons.computer_rounded);
  });

  for (final width in [320.0, 390.0, 1200.0]) {
    testWidgets('modern inner pieces render at $width', (tester) async {
      tester.view.physicalSize = Size(width, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        _harness(
          width,
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const ModernInnerHeader(
                title: 'Homework & Tasks',
                subtitle: 'Your assigned homework for Class 5',
                icon: Icons.menu_book_rounded,
                gradientColors: [AppColors.homework, Color(0xFF00C2A8)],
              ),
              const SizedBox(height: 16),
              const GlassSummaryBand(
                title: 'Homework Overview',
                subtitle: 'Stay on top of every task',
                icon: Icons.assignment_turned_in_rounded,
                gradientColors: [AppColors.homework, Color(0xFF00C2A8)],
                stats: [
                  GlassStat(
                      icon: Icons.assignment_rounded,
                      label: 'Tasks',
                      value: 6),
                  GlassStat(
                      icon: Icons.book_rounded, label: 'Subjects', value: 4),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  for (final day in ['MON', 'TUE', 'WED', 'THU', 'FRI'])
                    Expanded(
                      child: DayChip(
                        label: day,
                        selected: day == 'WED',
                        isToday: day == 'WED',
                        color: AppColors.timetable,
                        onTap: () {},
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              const TimelineTile(
                time: '08:00 AM',
                periodLabel: 'P1',
                subject: 'Mathematics',
                meta: 'Class 5 • Room 12',
                highlighted: true,
              ),
              const TimelineTile(
                time: '09:00 AM',
                periodLabel: 'P2',
                subject: 'English',
                meta: 'Class 5 • Room 12',
                isLast: true,
              ),
              const SizedBox(height: 4),
              const Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  SubjectPill(subject: 'Science'),
                  SubjectPill(subject: 'Urdu'),
                  SubjectPill(subject: 'Computer'),
                  SubjectPill(subject: 'Islamiyat'),
                ],
              ),
              const SizedBox(height: 16),
              const SoftCard(
                tint: AppColors.datesheet,
                child: Text('Soft modern card'),
              ),
              const GlassEmptyState(
                icon: Icons.event_busy_rounded,
                title: 'No classes scheduled',
                subtitle: 'This day is free — enjoy!',
                color: AppColors.timetable,
              ),
            ],
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 1200));
      expect(tester.takeException(), isNull,
          reason: 'overflow at width $width');
      expect(find.text('Homework & Tasks'), findsOneWidget);
      expect(find.text('NEXT'), findsOneWidget);
    });
  }
}
