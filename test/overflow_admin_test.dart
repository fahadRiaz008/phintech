// Overflow audit (AREA B): Admin inner screens rendered with
// realistic LONG data — long names/emails/subjects/class names,
// big fee amounts and many-digit counts — at 320/360/390/1200px in
// both themes. Any RenderFlex overflow surfaces as an exception.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:phintech/admin_app/controllers/admin_controller.dart';
import 'package:phintech/admin_app/views/assignments/assign_classes_screen.dart';
import 'package:phintech/admin_app/views/attendance/admin_attendance_screen.dart';
import 'package:phintech/admin_app/views/attendance/class_attendance_report_screen.dart';
import 'package:phintech/admin_app/views/classes/manage_classes_screen.dart';
import 'package:phintech/admin_app/views/fees/fee_analytics_card.dart';
import 'package:phintech/admin_app/views/fees/manage_fees_screen.dart';
import 'package:phintech/admin_app/views/overview/school_overview_screen.dart';
import 'package:phintech/admin_app/views/reports/report_screens.dart';
import 'package:phintech/admin_app/views/reports/reports_screen.dart';
import 'package:phintech/admin_app/views/students/class_students_screen.dart';
import 'package:phintech/admin_app/views/students/manage_students_screen.dart';
import 'package:phintech/admin_app/views/teachers/manage_teachers_screen.dart';
import 'package:phintech/admin_app/views/timetable/admin_timetable_screen.dart';
import 'package:phintech/teachers_app/utils/AppColors/app_colors.dart';
import 'package:phintech/widgets/attendance_data.dart';
import 'package:phintech/widgets/reports_data.dart';
import 'package:phintech/widgets/teaching_data.dart';

const _longName = 'Muhammad Abdul Rehman Siddiqui Alvi';
const _longName2 = 'Fatima Zahra Bibi Muhammad Hussain Qureshi';
const _longEmail = 'muhammad.abdul.rehman.siddiqui@phintech-school.edu.pk';
const _longClass = 'Pre-Engineering Class 12 Section A';
const _longClass2 = 'Class 10 Science Section B (Morning)';
const _longSubject = 'Computer Science & Information Technology';
const _longSubject2 = 'Advanced Mathematics and Statistics';
const _bigMoney = 1250000;

class _FakeAdminController extends AdminController {
  @override
  // ignore: must_call_super
  void onInit() {}

  @override
  Future<void> refreshLists() async {}

  @override
  Future<void> loadFeeVouchers() async {}

  @override
  Future<void> loadFeeStructures() async {}

  @override
  Future<void> loadEventsAndExams() async {}

  @override
  Future<void> assignClassToTeacher(
    Map<String, dynamic> teacher,
    String className,
  ) async {}

  @override
  Future<void> removeClassFromTeacher(
    Map<String, dynamic> teacher,
    String className,
  ) async {}

  @override
  Future<void> markVoucherPaid(Map<String, dynamic> voucher) async {}

  @override
  Future<void> deleteVoucher(Map<String, dynamic> voucher) async {}

  @override
  Future<void> deleteTeacher(Map<String, dynamic> teacher) async {}

  @override
  Future<void> deleteStudent(Map<String, String> student) async {}

  @override
  Future<void> deleteClass(String className) async {}

  @override
  Future<bool> deleteEvent(Map<String, String> event) async => true;

  @override
  Future<bool> deleteExam(Map<String, String> exam) async => true;
}

Map<String, dynamic> _teacher({
  String name = _longName,
  String subject = _longSubject,
  List<String> assigned = const [_longClass, _longClass2, 'Class 9'],
}) => {
  'id': 't-$name',
  'name': name,
  'email': _longEmail,
  'subject': subject,
  'phone': '+92 300 1234567',
  'qualification': 'M.Phil Computer Science, University of the Punjab',
  'experience': '12',
  'gender': 'Male',
  'joiningDate': '2020-08-17',
  'address': 'House 123, Street 45, Block C, Gulberg III, Lahore',
  'avatarUrl': '',
  'assignedClasses': assigned,
};

Map<String, String> _student({
  String name = _longName2,
  String className = _longClass,
  String roll = '1234',
}) => {
  'id': 's-$name-$roll',
  'name': name,
  'email': _longEmail,
  'roll': roll,
  'className': className,
  'admissionNo': 'ADM-2026-001234',
  'fatherName': 'Muhammad Hussain Qureshi Siddiqui',
  'guardianPhone': '+92 321 9876543',
  'phone': '+92 321 9876543',
  'gender': 'Female',
  'dob': '2012-03-14',
  'address': 'House 123, Street 45, Block C, Gulberg III, Lahore',
  'avatarUrl': '',
};

Map<String, dynamic> _voucher({
  String name = _longName2,
  String className = _longClass,
  String roll = '1234',
  String status = 'overdue',
  int total = _bigMoney,
}) => {
  'id': 'v-$name-$roll-$status',
  'studentName': name,
  'className': className,
  'roll': roll,
  'avatarUrl': '',
  'status': status,
  'total': total,
  'tuition': 1000000,
  'exam': 150000,
  'lab': 100000,
  'discount': 0,
  'month': 'December 2026',
  'voucherNo': 'VCH-2026-DECEMBER-CLASS12A-R1234',
  'dueDate': '2026-12-10',
};

_FakeAdminController _seededController() {
  final c = _FakeAdminController();
  c.classes.assignAll([_longClass, _longClass2, 'Class 9', 'Nursery']);
  c.teachers.assignAll([
    _teacher(),
    _teacher(name: _longName2, subject: _longSubject2, assigned: const []),
    _teacher(name: 'Ayesha Khan', subject: 'English'),
  ]);
  c.students.assignAll([
    _student(),
    _student(name: _longName, className: _longClass2, roll: '987'),
    _student(name: 'Ali Raza', className: 'Class 9', roll: '12'),
  ]);
  c.feesTableReady.value = true;
  c.feeStructuresReady.value = true;
  c.feeStructures.assignAll({
    _longClass: {'tuition': 1000000, 'exam': 150000, 'lab': 100000},
    _longClass2: {'tuition': 850000, 'exam': 125000, 'lab': 75000},
  });
  c.feeVouchers.assignAll([
    _voucher(),
    _voucher(name: _longName, status: 'unpaid', roll: '987'),
    _voucher(name: 'Ali Raza', className: 'Class 9', status: 'paid'),
    _voucher(
      name: 'Bilal Ahmed Muhammad',
      className: _longClass2,
      status: 'paid',
      roll: '555',
    ),
  ]);
  return c;
}

StudentInfo _studentInfo(String id, String name, {String roll = '1234'}) =>
    StudentInfo(
      id: id,
      name: name,
      roll: roll,
      classId: 'c-long',
      className: _longClass,
    );

FeeVoucherRow _voucherRow({
  required String name,
  String className = _longClass,
  String roll = '1234',
  int total = _bigMoney,
  String status = 'overdue',
}) => FeeVoucherRow(
  studentId: name,
  studentName: name,
  className: className,
  roll: roll,
  voucherNo: 'VCH-2026-DECEMBER-CLASS12A-R$roll',
  month: 'December 2026',
  dueDate: DateTime(2026, 12, 10),
  total: total,
  status: status,
);

/// Screens that read the AdminController from GetX.
Map<String, Widget Function()> _controllerScreens() => {
  'teachers': () => const ManageTeachersScreen(),
  'admissions': () => const ManageStudentsScreen(),
  'class students': () => const ClassStudentsScreen(),
  'assign classes': () => const AssignClassesScreen(),
  'manage classes': () => const ManageClassesScreen(),
  'fees': () => const ManageFeesScreen(),
};

Map<String, Widget Function()> _injectedScreens() {
  final today = DateTime.now().weekday.clamp(1, 5);
  return {
    'events & exams': () => SchoolOverviewScreen(
      initialEvents: [
        AdminController.eventDisplay({
          'id': 'e1',
          'title': 'Annual Sports Day & Prize Distribution Ceremony',
          'event_date': '2026-12-20',
          'start_time': '09:00:00',
          'end_time': '12:30:00',
          'location': 'Main School Ground, Block C Campus',
          'event_type': 'Annual Function',
          'classes': {'name': _longClass},
        }),
        AdminController.eventDisplay({
          'id': 'e2',
          'title': 'Parent Teacher Meeting for All Sections',
          'event_date': '2026-12-22',
          'start_time': '10:00:00',
          'end_time': '13:00:00',
          'location': 'Auditorium',
          'event_type': 'Meeting',
          'classes': null,
        }),
      ],
      initialExams: [
        AdminController.examDisplay({
          'id': 'x1',
          'subject': _longSubject,
          'exam_date': '2026-12-21',
          'start_time': '09:00:00',
          'end_time': '12:00:00',
          'room': 'Examination Hall Block C Room 123',
          'exam_type': 'Final Term Written Examination',
          'classes': {'name': _longClass},
        }),
        AdminController.examDisplay({
          'id': 'x2',
          'subject': _longSubject2,
          'exam_date': '2026-12-23',
          'start_time': '09:00:00',
          'end_time': '11:30:00',
          'room': 'Room 45',
          'exam_type': 'Mid Term',
          'classes': {'name': _longClass2},
        }),
      ],
    ),
    'fee analytics card': () => Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(14),
        child: FeeAnalyticsCard(
          vouchers: [
            for (var i = 0; i < 24; i++)
              {
                'className': i.isEven ? _longClass : _longClass2,
                'month': i % 3 == 0
                    ? 'December 2026'
                    : (i % 3 == 1 ? 'November 2026' : 'October 2026'),
                'total': _bigMoney,
                'status': i < 15 ? 'paid' : 'overdue',
              },
          ],
        ),
      ),
    ),
    'admin attendance': () => const AdminAttendanceScreen(
      initialSummary: [
        ClassDaySummary(
          classInfo: ClassInfo(id: 'c1', name: _longClass),
          totalStudents: 12345,
          present: 11987,
          absent: 234,
          leave: 124,
        ),
        ClassDaySummary(
          classInfo: ClassInfo(id: 'c2', name: _longClass2),
          totalStudents: 9876,
          present: 6543,
          absent: 2222,
          leave: 1111,
        ),
        ClassDaySummary(
          classInfo: ClassInfo(id: 'c3', name: 'Class 9'),
          totalStudents: 5432,
        ),
      ],
    ),
    'class attendance report': () => ClassAttendanceReportScreen(
      classInfo: const ClassInfo(id: 'c1', name: _longClass),
      date: DateTime(2026, 12, 14),
      initialStudents: [
        _studentInfo('s1', _longName2),
        _studentInfo('s2', _longName, roll: '987'),
        _studentInfo('s3', 'Ali Raza Muhammad', roll: '12'),
      ],
      initialMarks: const {'s1': 'Present', 's2': 'Leave'},
    ),
    'reports hub': () => const ReportsScreen(),
    'attendance report': () => AttendanceReportScreen(
      classesLoader: () async => const [
        ClassInfo(id: 'c1', name: _longClass),
        ClassInfo(id: 'c2', name: _longClass2),
      ],
      reportLoader: ({ClassInfo? cls, required DateTime month}) async =>
          buildAttendanceReport(
            scopeLabel: 'Whole School',
            monthLabel: monthLabel(month),
            students: [
              _studentInfo('s1', _longName2),
              _studentInfo('s2', _longName, roll: '987'),
              _studentInfo('s3', 'Ali Raza Muhammad', roll: '12'),
            ],
            marks: [
              for (var d = 1; d <= 20; d++) ...[
                AttendanceMark(
                  studentId: 's1',
                  status: 'Present',
                  date: DateTime(2026, 12, d),
                ),
                AttendanceMark(
                  studentId: 's2',
                  status: d.isEven ? 'Absent' : 'Leave',
                  date: DateTime(2026, 12, d),
                ),
              ],
            ],
          ),
    ),
    'fees report': () => FeesReportScreen(
      reportLoader: (month) async => buildFeesReport(
        monthLabel: month,
        vouchers: [
          _voucherRow(name: _longName2, status: 'paid'),
          _voucherRow(name: _longName, roll: '987'),
          _voucherRow(
            name: 'Ali Raza Muhammad',
            className: _longClass2,
            roll: '555',
            status: 'unpaid',
          ),
          _voucherRow(
            name: 'Bilal Ahmed Muhammad Hussain',
            className: _longClass2,
            roll: '556',
            status: 'paid',
          ),
        ],
      ),
    ),
    'defaulters report': () => DefaultersReportScreen(
      reportLoader: (month) async => DefaultersReportData(
        monthLabel: month,
        rows: defaultersFrom([
          _voucherRow(name: _longName2),
          _voucherRow(name: _longName, roll: '987', status: 'unpaid'),
          _voucherRow(
            name: 'Ali Raza Muhammad',
            className: _longClass2,
            roll: '555',
            status: 'unpaid',
          ),
        ]),
      ),
    ),
    'result sheet': () => ResultSheetScreen(
      classesLoader: () async => const [
        ClassInfo(id: 'c1', name: _longClass),
        ClassInfo(id: 'c2', name: _longClass2),
      ],
      testsLoader: (classId) async => [
        ClassTest(
          subject: _longSubject,
          testName: 'Final Term Comprehensive Examination Paper',
          totalMarks: 10000,
          testDate: DateTime(2026, 12, 12),
          published: true,
          entries: 1234,
        ),
      ],
      sheetLoader: ({required cls, required test}) async => buildResultSheet(
        className: _longClass,
        test: test,
        students: [
          _studentInfo('s1', _longName2),
          _studentInfo('s2', _longName, roll: '987'),
          _studentInfo('s3', 'Ali Raza Muhammad', roll: '12'),
        ],
        results: [
          for (final (id, marks) in [('s1', 9876), ('s2', 8765), ('s3', 5432)])
            TestResult(
              studentId: id,
              subject: _longSubject,
              testName: 'Final Term Comprehensive Examination Paper',
              totalMarks: 10000,
              obtainedMarks: marks,
              testDate: DateTime(2026, 12, 12),
              published: true,
            ),
        ],
      ),
    ),
    'admin timetable': () => AdminTimetableScreen(
      initialClasses: const [
        ClassInfo(id: 'c1', name: _longClass),
        ClassInfo(id: 'c2', name: _longClass2),
      ],
      initialTeachers: const [
        TeacherInfo(id: 'u1', name: _longName),
        TeacherInfo(id: 'u2', name: _longName2),
      ],
      initialEntries: [
        TimetableEntry(
          id: 't1',
          classId: 'c1',
          className: _longClass,
          dayOfWeek: today,
          periodNo: 1,
          startTime: '08:00',
          endTime: '08:45',
          subject: _longSubject,
          room: 'Computer Laboratory Block C Room 123',
          teacherId: 'u1',
          teacherName: _longName,
        ),
        TimetableEntry(
          id: 't2',
          classId: 'c1',
          className: _longClass,
          dayOfWeek: today,
          periodNo: 2,
          startTime: '08:45',
          endTime: '09:30',
          subject: _longSubject2,
          room: 'Room 45',
          teacherId: 'u2',
          teacherName: _longName2,
        ),
        TimetableEntry(
          id: 't3',
          classId: 'c1',
          className: _longClass,
          dayOfWeek: today,
          periodNo: 12,
          startTime: '14:00',
          endTime: '14:45',
          subject: 'English Literature & Composition',
          room: 'Room 46',
        ),
      ],
    ),
  };
}

Future<void> _pumpScreen(
  WidgetTester tester,
  Widget screen, {
  required double width,
  double height = 3000,
  double textScale = 1.0,
}) async {
  tester.view.physicalSize = Size(width, height);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    GetMaterialApp(
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: screen,
    ),
  );
  // Entrance animations, count-ups, async loaders.
  await tester.pump(const Duration(milliseconds: 1600));
  await tester.pump(const Duration(milliseconds: 1600));
}

void _expectNoOverflow(WidgetTester tester, String label) {
  final e = tester.takeException();
  if (e != null) fail('$label overflowed: $e');
}

Future<void> _tapCheck(WidgetTester tester, Finder finder, String label) async {
  // Lazy lists may not have built the target yet: scroll down
  // until it appears.
  for (var i = 0; i < 24 && finder.evaluate().isEmpty; i++) {
    final scrollables = find.byWidgetPredicate(
      (w) =>
          w is Scrollable &&
          w.axisDirection == AxisDirection.down &&
          w.physics is! NeverScrollableScrollPhysics,
    );
    if (scrollables.evaluate().isEmpty) break;
    // Search downwards first, then back up (target may be above
    // the current scroll position, e.g. Generate Fees).
    await tester.drag(
      scrollables.first,
      Offset(0, i < 12 ? -500 : 500),
    );
    await tester.pump(const Duration(milliseconds: 500));
  }
  await tester.ensureVisible(finder.first);
  await tester.pump(const Duration(milliseconds: 400));
  await tester.tap(finder.first, warnIfMissed: false);
  await tester.pump(const Duration(milliseconds: 700));
  await tester.pump(const Duration(milliseconds: 700));
  _expectNoOverflow(tester, label);
}

Future<void> _closeDialog(WidgetTester tester, String label) async {
  // Scroll any dialog content to the bottom first: overflow can
  // hide below the fold of a form.
  final scrollables = find.descendant(
    of: find.byType(Dialog),
    matching: find.byType(Scrollable),
  );
  if (scrollables.evaluate().isNotEmpty) {
    await tester.drag(scrollables.first, const Offset(0, -600));
    await tester.pump(const Duration(milliseconds: 600));
    _expectNoOverflow(tester, '$label (dialog scrolled)');
  }
  Get.back();
  await tester.pump(const Duration(milliseconds: 700));
  _expectNoOverflow(tester, '$label (closed)');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() async {
    AppColors.dark = false;
    await Get.deleteAll(force: true);
  });

  for (final dark in [false, true]) {
    final theme = dark ? 'dark' : 'light';
    for (final width in [320.0, 360.0, 390.0, 1200.0]) {
      for (final entry in _controllerScreens().entries) {
        testWidgets('${entry.key} long data no overflow $theme ${width}px', (
          tester,
        ) async {
          AppColors.dark = dark;
          Get.put<AdminController>(_seededController());
          await _pumpScreen(tester, entry.value(), width: width);
          _expectNoOverflow(tester, '${entry.key} at $width ($theme)');
        });
      }
      for (final entry in _injectedScreens().entries) {
        testWidgets('${entry.key} long data no overflow $theme ${width}px', (
          tester,
        ) async {
          AppColors.dark = dark;
          await _pumpScreen(tester, entry.value(), width: width);
          _expectNoOverflow(tester, '${entry.key} at $width ($theme)');
        });
      }
    }
  }

  // Dialogs & forms with long data, phone sizes, both themes.
  for (final dark in [false, true]) {
    final theme = dark ? 'dark' : 'light';
    for (final width in [320.0, 390.0]) {
      Future<void> pumpControllerScreen(
        WidgetTester tester,
        Widget screen,
      ) async {
        AppColors.dark = dark;
        Get.put<AdminController>(_seededController());
        await _pumpScreen(tester, screen, width: width, height: 900);
        _expectNoOverflow(tester, 'screen at $width ($theme)');
      }

      testWidgets('teacher dialogs long data $theme ${width}px', (
        tester,
      ) async {
        await pumpControllerScreen(tester, const ManageTeachersScreen());
        await _tapCheck(tester, find.text(_longName), 'teacher details');
        await _closeDialog(tester, 'teacher details');
        await _tapCheck(
          tester,
          find.byIcon(Icons.edit_rounded),
          'teacher edit form',
        );
        await _closeDialog(tester, 'teacher edit form');
        await _tapCheck(tester, find.text('Add Teacher'), 'teacher add form');
        await _closeDialog(tester, 'teacher add form');
        await _tapCheck(
          tester,
          find.byIcon(Icons.delete_rounded),
          'teacher delete confirm',
        );
        await _closeDialog(tester, 'teacher delete confirm');
      });

      testWidgets('admissions dialogs long data $theme ${width}px', (
        tester,
      ) async {
        await pumpControllerScreen(tester, const ManageStudentsScreen());
        await _tapCheck(tester, find.text(_longName2), 'student details');
        await _closeDialog(tester, 'student details');
        await _tapCheck(
          tester,
          find.byIcon(Icons.edit_rounded),
          'student edit form',
        );
        await _closeDialog(tester, 'student edit form');
        await _tapCheck(tester, find.text('Admit Student'), 'student add form');
        await _closeDialog(tester, 'student add form');
      });

      testWidgets('class students dialog long data $theme ${width}px', (
        tester,
      ) async {
        await pumpControllerScreen(tester, const ClassStudentsScreen());
        await _tapCheck(tester, find.text(_longName2), 'class student details');
        await _closeDialog(tester, 'class student details');
      });

      testWidgets('assign classes interactions $theme ${width}px', (
        tester,
      ) async {
        await pumpControllerScreen(tester, const AssignClassesScreen());
        // Tap a long unassigned class chip + a short one.
        await _tapCheck(tester, find.text(_longClass2), 'assign long chip');
        await _tapCheck(tester, find.text('Class 9'), 'assign chip');
      });

      testWidgets('manage classes dialogs $theme ${width}px', (tester) async {
        await pumpControllerScreen(tester, const ManageClassesScreen());
        await _tapCheck(tester, find.byIcon(Icons.add), 'add class dialog');
        await _closeDialog(tester, 'add class dialog');
        await _tapCheck(
          tester,
          find.byIcon(Icons.delete_rounded),
          'delete class confirm',
        );
        await _closeDialog(tester, 'delete class confirm');
      });

      testWidgets('fees dialogs long data $theme ${width}px', (tester) async {
        await pumpControllerScreen(tester, const ManageFeesScreen());
        await _tapCheck(tester, find.text(_longName2), 'voucher details');
        await _closeDialog(tester, 'voucher details');
        await _tapCheck(
          tester,
          find.text('Generate Fees'),
          'generate fees dialog',
        );
        await _closeDialog(tester, 'generate fees dialog');
        await _tapCheck(tester, find.text('Fee Structure'), 'fee structure');
        await _closeDialog(tester, 'fee structure');
        await _tapCheck(tester, find.text('Defaulters'), 'defaulters dialog');
        await _closeDialog(tester, 'defaulters dialog');
      });

      testWidgets('events & exams forms long data $theme ${width}px', (
        tester,
      ) async {
        AppColors.dark = dark;
        final screens = _injectedScreens();
        await _pumpScreen(
          tester,
          screens['events & exams']!(),
          width: width,
          height: 900,
        );
        _expectNoOverflow(tester, 'events screen');
        await _tapCheck(tester, find.text('Add Event'), 'add event form');
        await _closeDialog(tester, 'add event form');
        await _tapCheck(
          tester,
          find.byIcon(Icons.edit_rounded),
          'edit event form',
        );
        await _closeDialog(tester, 'edit event form');
        await _tapCheck(tester, find.text('Add Exam'), 'add exam form');
        await _closeDialog(tester, 'add exam form');
      });

      testWidgets('admin timetable form long data $theme ${width}px', (
        tester,
      ) async {
        AppColors.dark = dark;
        final screens = _injectedScreens();
        await _pumpScreen(
          tester,
          screens['admin timetable']!(),
          width: width,
          height: 900,
        );
        _expectNoOverflow(tester, 'timetable screen');
        await _tapCheck(tester, find.text('Add Period'), 'add period form');
        await _closeDialog(tester, 'add period form');
      });
    }
  }

  // Realistic phone height: scroll every screen to the bottom so
  // lazy items build and any vertical overflow surfaces.
  for (final dark in [false, true]) {
    final theme = dark ? 'dark' : 'light';
    final all = {..._controllerScreens(), ..._injectedScreens()};
    for (final entry in all.entries) {
      testWidgets('${entry.key} scrolls clean 320x640 $theme', (tester) async {
        AppColors.dark = dark;
        Get.put<AdminController>(_seededController());
        await _pumpScreen(tester, entry.value(), width: 320, height: 640);
        _expectNoOverflow(tester, '${entry.key} top');
        for (var i = 0; i < 4; i++) {
          final scrollables = find.byType(Scrollable);
          if (scrollables.evaluate().isEmpty) break;
          await tester.drag(scrollables.first, const Offset(0, -600));
          await tester.pump(const Duration(milliseconds: 700));
          _expectNoOverflow(tester, '${entry.key} scroll $i');
        }
      });
    }
  }

  // Larger system font (accessibility text size) at a common
  // phone width, both themes.
  for (final dark in [false, true]) {
    final theme = dark ? 'dark' : 'light';
    final all = {..._controllerScreens(), ..._injectedScreens()};
    for (final entry in all.entries) {
      testWidgets('${entry.key} textScale 1.3 360px $theme', (tester) async {
        AppColors.dark = dark;
        Get.put<AdminController>(_seededController());
        await _pumpScreen(tester, entry.value(), width: 360, textScale: 1.3);
        _expectNoOverflow(tester, '${entry.key} textScale 1.3');
      });
    }
  }
}
