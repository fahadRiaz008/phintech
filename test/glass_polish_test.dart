import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:phintech/teachers_app/utils/AppColors/app_colors.dart';
import 'package:phintech/widgets/glass_polish.dart';

void main() {
  for (final width in [360.0, 1200.0]) {
    testWidgets('glass polish widgets render at width $width',
        (tester) async {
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
                    gradientColors: [AppColors.primary, Color(0xFF777AF5)],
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
                    child: PressScale(child: Card(child: ListTile(title: Text('Card')))),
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
}
