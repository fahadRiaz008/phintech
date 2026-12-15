import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:phintech/admin_app/views/attendance/admin_attendance_screen.dart';
import 'package:phintech/admin_app/views/attendance/class_attendance_report_screen.dart';
import 'package:phintech/students_app/views/std_attendance_screen.dart';
import 'package:phintech/students_app/views/std_results_screen.dart';
import 'package:phintech/teachers_app/views/Attendance/teacher_attendance_screen.dart';
import 'package:phintech/teachers_app/views/Results/teacher_results_screen.dart';
import 'package:phintech/widgets/attendance_data.dart';
import 'package:phintech/widgets/attendance_widgets.dart';
import 'package:phintech/widgets/student_performance_screen.dart';

const _class5 = ClassInfo(id: 'c5', name: 'Class 5');
const _class6 = ClassInfo(id: 'c6', name: 'Class 6');

const _students = [
  StudentInfo(
    id: 's1',
    name: 'Ali Ahmed',
    roll: '1',
    classId: 'c5',
    className: 'Class 5',
  ),
  StudentInfo(
    id: 's2',
    name: 'Fatima Noor',
    roll: '2',
    classId: 'c5',
    className: 'Class 5',
  ),
  StudentInfo(
    id: 's3',
    name: 'Usman Tariq',
    roll: '3',
    classId: 'c5',
    className: 'Class 5',
  ),
];

List<AttendanceDay> _history() => [
      AttendanceDay(date: DateTime(2026, 12, 12), status: 'Present'),
      AttendanceDay(date: DateTime(2026, 12, 11), status: 'Present'),
      AttendanceDay(date: DateTime(2026, 12, 10), status: 'Absent'),
      AttendanceDay(date: DateTime(2026, 12, 9), status: 'Leave'),
    ];

List<TestResult> _results() => [
      TestResult(
        studentId: 's1',
        subject: 'Mathematics',
        testName: 'Chapter 3 Test',
        totalMarks: 50,
        obtainedMarks: 42,
        testDate: DateTime(2026, 12, 10),
        published: true,
      ),
      TestResult(
        studentId: 's1',
        subject: 'English',
        testName: 'Quiz 1',
        totalMarks: 20,
        obtainedMarks: 15,
        testDate: DateTime(2026, 12, 8),
        published: true,
      ),
    ];

Future<void> _pumpAt(
  WidgetTester tester,
  Widget child, {
  required double width,
  double height = 900,
}) async {
  tester.view.physicalSize = Size(width, height);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(GetMaterialApp(home: child));
  // Let entrance animations and count-ups finish.
  await tester.pump(const Duration(milliseconds: 1200));
}

void main() {
  group('studentDisplayName fallback', () {
    test('real name wins, blank falls back to roll/admission/Student', () {
      expect(studentDisplayName(name: ' Ali Raza ', roll: '5'), 'Ali Raza');
      expect(studentDisplayName(name: '', roll: '5'), 'Roll 5');
      expect(studentDisplayName(name: null, admissionNo: 'A-9'), 'Student A-9');
      expect(studentDisplayName(name: '  '), 'Student');
    });
  });

  group('percentage calculations', () {
    test('attendancePercent counts Present over marked days', () {
      expect(
        attendancePercent(present: 18, absent: 1, leave: 1),
        90,
      );
      expect(attendancePercent(present: 0, absent: 0, leave: 0), 0);
      expect(attendancePercent(present: 5, absent: 5, leave: 0), 50);
    });

    test('resultsAveragePercent is marks-weighted', () {
      // (42 + 15) / (50 + 20) = 57/70
      expect(resultsAveragePercent(_results()), closeTo(81.43, 0.01));
      expect(resultsAveragePercent(const []), 0);
    });

    test('class order is Nursery, Prep, Class 1..10', () {
      final names = ['Class 10', 'Class 2', 'Nursery', 'Prep', 'Class 1']
        ..sort(compareClassNames);
      expect(names, ['Nursery', 'Prep', 'Class 1', 'Class 2', 'Class 10']);
    });

    test('ClassDaySummary present percent uses class strength', () {
      const summary = ClassDaySummary(
        classInfo: _class5,
        totalStudents: 40,
        present: 36,
        absent: 3,
        leave: 1,
      );
      expect(summary.presentPercent, 90);
      expect(summary.isMarked, isTrue);
      expect(summary.marked, 40);
    });
  });

  for (final width in [390.0, 1200.0]) {
    testWidgets('teacher attendance renders at $width', (tester) async {
      await _pumpAt(
        tester,
        const TeacherAttendanceScreen(
          initialClasses: [_class5, _class6],
          initialStudents: _students,
          initialMarks: {'s1': 'Present', 's2': 'Absent'},
        ),
        width: width,
      );
      expect(tester.takeException(), isNull);
      expect(find.text('Ali Ahmed'), findsOneWidget);
      expect(find.text('Mark All Present'), findsOneWidget);
      expect(find.text('Save Attendance'), findsOneWidget);
      // Segmented toggles exist for every student.
      expect(find.text('Present'), findsWidgets);
      expect(find.text('Leave'), findsWidgets);
    });

    testWidgets('admin attendance report renders at $width',
        (tester) async {
      await _pumpAt(
        tester,
        const AdminAttendanceScreen(
          initialSummary: [
            ClassDaySummary(
              classInfo: _class5,
              totalStudents: 3,
              present: 2,
              absent: 1,
            ),
            ClassDaySummary(
              classInfo: _class6,
              totalStudents: 30,
            ),
          ],
        ),
        width: width,
        height: 1800,
      );
      expect(tester.takeException(), isNull);
      expect(find.text('Class-wise Attendance'), findsOneWidget);
      // Class 5 appears in the Best Class insight + its class card.
      expect(find.text('Class 5'), findsWidgets);
      expect(find.textContaining('Not marked yet'), findsOneWidget);
    });

    testWidgets('class attendance report renders at $width',
        (tester) async {
      await _pumpAt(
        tester,
        ClassAttendanceReportScreen(
          classInfo: _class5,
          date: DateTime(2026, 12, 13),
          initialStudents: _students,
          initialMarks: const {'s1': 'Present', 's2': 'Leave'},
        ),
        width: width,
      );
      expect(tester.takeException(), isNull);
      expect(find.text('Fatima Noor'), findsOneWidget);
      expect(find.text('Not Marked'), findsOneWidget);
    });

    testWidgets('student performance renders at $width', (tester) async {
      await _pumpAt(
        tester,
        StudentPerformanceScreen(
          student: _students.first,
          initialHistory: _history(),
          initialResults: _results(),
        ),
        width: width,
        height: 1400,
      );
      expect(tester.takeException(), isNull);
      expect(find.text('Ali Ahmed'), findsOneWidget);
      expect(find.text('50%'), findsOneWidget); // 2 of 4 present
      expect(find.textContaining('Mathematics'), findsOneWidget);
      expect(find.text('Attendance History'), findsOneWidget);
    });

    testWidgets('teacher results renders at $width', (tester) async {
      await _pumpAt(
        tester,
        TeacherResultsScreen(
          initialClasses: const [_class5],
          initialStudents: _students,
          initialTests: [
            ClassTest(
              subject: 'Mathematics',
              testName: 'Chapter 3 Test',
              totalMarks: 50,
              testDate: DateTime(2026, 12, 10),
              published: true,
              entries: 3,
            ),
          ],
        ),
        width: width,
        height: 1400,
      );
      expect(tester.takeException(), isNull);
      expect(find.text('Existing Tests'), findsOneWidget);
      expect(find.text('Publish Result'), findsOneWidget);
      expect(find.text('Save Draft'), findsOneWidget);
    });

    testWidgets('teacher results missing-table state at $width',
        (tester) async {
      await _pumpAt(
        tester,
        const TeacherResultsScreen(
          initialClasses: [_class5],
          initialTableReady: false,
        ),
        width: width,
      );
      expect(tester.takeException(), isNull);
      expect(find.textContaining('phase4_results.sql'), findsOneWidget);
    });

    testWidgets('student attendance renders at $width', (tester) async {
      await _pumpAt(
        tester,
        StdAttendanceScreen(initialHistory: _history()),
        width: width,
      );
      expect(tester.takeException(), isNull);
      expect(find.text('My Attendance'), findsOneWidget);
      expect(find.text('50%'), findsOneWidget);
    });

    testWidgets('student results renders at $width', (tester) async {
      await _pumpAt(
        tester,
        StdResultsScreen(initialResults: _results()),
        width: width,
      );
      expect(tester.takeException(), isNull);
      expect(find.text('My Results'), findsOneWidget);
      expect(find.text('84%'), findsOneWidget); // 42/50
      expect(find.text('75%'), findsOneWidget); // 15/20
    });
  }

  testWidgets('percent ring and bars render without overflow',
      (tester) async {
    await _pumpAt(
      tester,
      const Scaffold(
        body: Column(
          children: [
            PercentRing(percent: 87, caption: 'Present'),
            AnimatedPercentBar(percent: 64),
            StatusPill(status: 'Leave'),
          ],
        ),
      ),
      width: 390,
    );
    expect(tester.takeException(), isNull);
    expect(find.text('87%'), findsOneWidget);
  });

  testWidgets('teacher can mark all present and save', (tester) async {
    await _pumpAt(
      tester,
      const TeacherAttendanceScreen(
        initialClasses: [_class5],
        initialStudents: _students,
      ),
      width: 390,
    );
    await tester.tap(find.text('Mark All Present'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.textContaining('3 of 3 marked'), findsOneWidget);
    await tester.tap(find.text('Save Attendance'));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('Attendance saved'), findsOneWidget);
    // Let the snackbar dismiss so no timers are left pending.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  });
}
