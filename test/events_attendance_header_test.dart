import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:phintech/admin_app/controllers/admin_controller.dart';
import 'package:phintech/admin_app/views/attendance/admin_attendance_screen.dart';
import 'package:phintech/admin_app/views/overview/school_overview_screen.dart';
import 'package:phintech/widgets/attendance_data.dart';
import 'package:phintech/widgets/glass_polish.dart';

const _class5 = ClassInfo(id: 'c5', name: 'Class 5');
const _class6 = ClassInfo(id: 'c6', name: 'Class 6');
const _class7 = ClassInfo(id: 'c7', name: 'Class 7');

Future<void> _pumpAt(
  WidgetTester tester,
  Widget screen, {
  required double width,
  double height = 1400,
}) async {
  tester.view.physicalSize = Size(width, height);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(GetMaterialApp(home: screen));
  await tester.pump(const Duration(milliseconds: 1200));
}

void main() {
  group('dashboard header (mobile compression fix)', () {
    for (final width in [320.0, 390.0]) {
      testWidgets('no lock, greeting + role pill readable at $width',
          (tester) async {
        await _pumpAt(
          tester,
          Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(16),
              child: ModernDashboardHeader(
                greeting: 'Good Evening 🌙',
                name: const Text(
                  'Admin',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                roleLabel: 'ADMIN',
                roleIcon: Icons.admin_panel_settings_rounded,
                showMenu: true,
                onNotifications: () {},
              ),
            ),
          ),
          width: width,
          height: 400,
        );
        expect(tester.takeException(), isNull);
        // Lock (change password) is drawer/sidebar-only now.
        expect(find.byIcon(Icons.lock_rounded), findsNothing);
        // Greeting, name, role pill, avatar cap and bell all show.
        expect(find.textContaining('GOOD EVENING'), findsOneWidget);
        expect(find.text('Admin'), findsOneWidget);
        expect(find.text('ADMIN'), findsOneWidget);
        expect(find.byIcon(Icons.school_rounded), findsWidgets);
        expect(find.byIcon(Icons.notifications_rounded), findsOneWidget);
        expect(find.byIcon(Icons.menu_rounded), findsOneWidget);
      });
    }
  });

  group('events & exams data mapping', () {
    test('event row maps with class embed', () {
      final display = AdminController.eventDisplay({
        'id': 'e1',
        'title': 'Sports Day',
        'event_date': '2026-12-20',
        'start_time': '09:00:00',
        'end_time': '12:00:00',
        'location': 'Ground',
        'event_type': 'Other',
        'classes': {'name': 'Class 5'},
      });
      expect(display['title'], 'Sports Day');
      expect(display['className'], 'Class 5');
      expect(display['dateRaw'], '2026-12-20');
      expect(display['time'], contains('09:00'));
    });

    test('null / non-string values do not crash the mapping', () {
      final event = AdminController.eventDisplay({
        'id': 42,
        'title': null,
        'event_date': null,
        'location': null,
        'event_type': null,
        'classes': null,
      });
      expect(event['id'], '42');
      expect(event['title'], '');
      expect(event['className'], '');

      final exam = AdminController.examDisplay({
        'id': 'x1',
        'subject': null,
        'exam_date': '2026-12-21',
        'start_time': null,
        'end_time': null,
        'room': null,
        'exam_type': null,
        'classes': {'name': 'Class 6'},
      });
      expect(exam['subject'], '');
      expect(exam['className'], 'Class 6');
      expect(exam['day'], isNotEmpty);
    });
  });

  group('events & exams screen', () {
    final events = [
      AdminController.eventDisplay({
        'id': 'e1',
        'title': 'Sports Day',
        'event_date': '2026-12-20',
        'start_time': '09:00:00',
        'end_time': '12:00:00',
        'location': 'Ground',
        'event_type': 'Other',
        'classes': null,
      }),
    ];
    final exams = [
      AdminController.examDisplay({
        'id': 'x1',
        'subject': 'Mathematics',
        'exam_date': '2026-12-21',
        'start_time': '09:00:00',
        'end_time': '11:00:00',
        'room': 'Room 4',
        'exam_type': 'Written',
        'classes': {'name': 'Class 5'},
      }),
    ];

    for (final width in [390.0, 1200.0]) {
      testWidgets('renders events + exams at $width', (tester) async {
        await _pumpAt(
          tester,
          SchoolOverviewScreen(initialEvents: events, initialExams: exams),
          width: width,
        );
        expect(tester.takeException(), isNull);
        expect(find.text('Events & Exams'), findsOneWidget);
        expect(find.text('Sports Day'), findsOneWidget);
        expect(find.text('Mathematics'), findsWidgets);
        expect(find.text('Add Event'), findsOneWidget);
        expect(find.text('Add Exam'), findsOneWidget);
      });
    }

    testWidgets('empty state renders', (tester) async {
      await _pumpAt(
        tester,
        const SchoolOverviewScreen(initialEvents: [], initialExams: []),
        width: 390,
      );
      expect(tester.takeException(), isNull);
      expect(find.text('No events scheduled'), findsOneWidget);
      expect(find.text('No exams scheduled'), findsOneWidget);
    });
  });

  group('admin attendance refresh', () {
    const summary = [
      ClassDaySummary(
        classInfo: _class5,
        totalStudents: 40,
        present: 38,
        absent: 1,
        leave: 1,
      ),
      ClassDaySummary(
        classInfo: _class6,
        totalStudents: 30,
        present: 15,
        absent: 15,
      ),
      ClassDaySummary(classInfo: _class7, totalStudents: 25),
    ];

    for (final width in [320.0, 390.0, 1200.0]) {
      testWidgets('renders insights + legend at $width', (tester) async {
        await _pumpAt(
          tester,
          const AdminAttendanceScreen(initialSummary: summary),
          width: width,
          height: 1800,
        );
        expect(tester.takeException(), isNull, reason: 'overflow $width');
        expect(find.text('BEST CLASS'), findsOneWidget);
        expect(find.text('NEEDS ATTENTION'), findsOneWidget);
        expect(find.text('Class-wise Attendance'), findsOneWidget);
        expect(find.text('Search classes...'), findsOneWidget);
        // Legend / KPI labels.
        expect(find.text('Present'), findsWidgets);
        expect(find.text('Absent'), findsWidgets);
        expect(find.text('Leave'), findsWidgets);
      });
    }

    testWidgets('search filters classes, filter chips work',
        (tester) async {
      await _pumpAt(
        tester,
        const AdminAttendanceScreen(initialSummary: summary),
        width: 390,
        height: 1800,
      );
      await tester.enterText(
        find.byType(TextField),
        'Class 6',
      );
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('Class 6'), findsWidgets);
      expect(find.text('1 of 3 classes'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'zzz');
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('No classes match'), findsOneWidget);
      // Let staggered entrance timers finish.
      await tester.pump(const Duration(seconds: 3));
    });

    testWidgets('previous day shows Today button', (tester) async {
      await _pumpAt(
        tester,
        const AdminAttendanceScreen(initialSummary: summary),
        width: 390,
        height: 1800,
      );
      expect(find.text('Today'), findsNothing);
      await tester.tap(find.byIcon(Icons.chevron_left_rounded));
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('Today'), findsOneWidget);
      await tester.tap(find.text('Today'));
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('Today'), findsNothing);
    });
  });
}
