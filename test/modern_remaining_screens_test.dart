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
import 'package:phintech/widgets/student_performance_screen.dart';

const _class5 = ClassInfo(id: 'c5', name: 'Class 5');
const _class6 = ClassInfo(id: 'c6', name: 'Class 6');
const _students = [
  StudentInfo(id: 's1', name: 'Ali Ahmed', roll: '1', classId: 'c5', className: 'Class 5'),
  StudentInfo(id: 's2', name: 'Fatima Noor', roll: '2', classId: 'c5', className: 'Class 5'),
  StudentInfo(id: 's3', name: 'Usman Tariq Muhammad', roll: '3', classId: 'c5', className: 'Class 5'),
];

List<AttendanceDay> _history() => [
      AttendanceDay(date: DateTime(2026, 12, 12), status: 'Present'),
      AttendanceDay(date: DateTime(2026, 12, 11), status: 'Absent'),
      AttendanceDay(date: DateTime(2026, 12, 10), status: 'Leave'),
    ];

List<TestResult> _results() => [
      TestResult(studentId: 's1', subject: 'Mathematics', testName: 'Chapter 3 Test', totalMarks: 50, obtainedMarks: 42, testDate: DateTime(2026, 12, 10), published: true),
      TestResult(studentId: 's1', subject: 'English', testName: 'Quiz 1', totalMarks: 20, obtainedMarks: 15, testDate: DateTime(2026, 12, 8), published: true),
    ];

void main() {
  for (final width in [320.0, 390.0, 768.0, 1200.0, 1440.0]) {
    final screens = <String, Widget>{
      'admin attendance': const AdminAttendanceScreen(initialSummary: [
        ClassDaySummary(classInfo: _class5, totalStudents: 40, present: 36, absent: 3, leave: 1),
        ClassDaySummary(classInfo: _class6, totalStudents: 30),
      ]),
      'class report': ClassAttendanceReportScreen(
        classInfo: _class5,
        date: DateTime(2026, 12, 13),
        initialStudents: _students,
        initialMarks: const {'s1': 'Present', 's2': 'Leave'},
      ),
      'teacher attendance': const TeacherAttendanceScreen(
        initialClasses: [_class5, _class6],
        initialStudents: _students,
        initialMarks: {'s1': 'Present', 's2': 'Absent'},
      ),
      'teacher results': TeacherResultsScreen(
        initialClasses: const [_class5],
        initialStudents: _students,
        initialTests: [
          ClassTest(subject: 'Mathematics', testName: 'Chapter 3 Test', totalMarks: 50, testDate: DateTime(2026, 12, 10), published: true, entries: 3),
        ],
      ),
      'student attendance': StdAttendanceScreen(initialHistory: _history()),
      'student results': StdResultsScreen(initialResults: _results()),
      'performance': StudentPerformanceScreen(
        student: _students.first,
        initialHistory: _history(),
        initialResults: _results(),
      ),
    };
    screens.forEach((name, screen) {
      testWidgets('$name no overflow at $width', (tester) async {
        tester.view.physicalSize = Size(width, 1200);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(GetMaterialApp(home: screen));
        await tester.pump(const Duration(milliseconds: 1200));
        expect(tester.takeException(), isNull, reason: '$name overflow at $width');
      });
    });
  }
}
