import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:phintech/students_app/Controllers/std_datesheet_controller.dart';
import 'package:phintech/students_app/Controllers/std_fee_controller.dart';
import 'package:phintech/students_app/Controllers/std_homework_controller.dart';
import 'package:phintech/students_app/Controllers/std_timetable_controller.dart';
import 'package:phintech/students_app/views/std_attendance_screen.dart';
import 'package:phintech/students_app/views/std_datesheet_screen.dart';
import 'package:phintech/students_app/views/std_fee_screen.dart';
import 'package:phintech/students_app/views/std_homework_screen.dart';
import 'package:phintech/students_app/views/std_results_screen.dart';
import 'package:phintech/students_app/views/std_timetable_screen.dart';
import 'package:phintech/teachers_app/controllers/callender_controller/calendar_controller.dart';
import 'package:phintech/teachers_app/controllers/class_students_controller/class_students_controller.dart';
import 'package:phintech/teachers_app/controllers/classes_controller/classes_controller.dart';
import 'package:phintech/teachers_app/controllers/datesheet_controller/datesheet_controller.dart';
import 'package:phintech/teachers_app/controllers/homework_controller/homework_controller.dart';
import 'package:phintech/teachers_app/controllers/timetable_controller/timetable_controller.dart';
import 'package:phintech/teachers_app/utils/AppColors/app_colors.dart';
import 'package:phintech/teachers_app/views/Calender/calendar_screen.dart';
import 'package:phintech/teachers_app/views/Classes/classes_screen.dart';
import 'package:phintech/teachers_app/views/Datesheet/datesheet_screen.dart';
import 'package:phintech/teachers_app/views/Homework/add_homework.dart';
import 'package:phintech/teachers_app/views/Homework/homework_classes.dart';
import 'package:phintech/teachers_app/views/Homework/homework_list.dart';
import 'package:phintech/teachers_app/views/Results/teacher_results_screen.dart';
import 'package:phintech/teachers_app/views/Timetable/timetable_screen.dart';
import 'package:phintech/teachers_app/views/students_screen/class_students_screen.dart';
import 'package:phintech/widgets/attendance_data.dart';
import 'package:phintech/widgets/notifications_data.dart';
import 'package:phintech/widgets/notifications_screen.dart';
import 'package:phintech/widgets/student_performance_screen.dart';
import 'package:phintech/widgets/teaching_data.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Overflow audit (Area C): Teacher + Student inner screens with
/// realistic LONG data — long names, homework titles/descriptions,
/// subject names, event titles/locations, big marks and amounts —
/// at 320 / 360 / 390 (phones) and 1200 (web), in BOTH themes.
///
/// Controller-backed screens are pumped first (no signed-in user,
/// so their loads settle empty), then their controllers are seeded
/// with the long data and the screen is pumped again.

const _longClass = 'Class 10 Science Morning Section B';
const _longClass2 = 'Class 9 Computer Science Evening Section A';
const _longName = 'Muhammad Abdullah Bin Khalid Al-Rashid Junior';
const _longName2 = 'Fatima Zahra Bibi Muhammad Siddique Ahmed';
const _longSubject = 'Physical Education & Health Sciences';
const _longSubject2 = 'Social Studies (Pakistan Studies & Geography)';
const _longTitle =
    'Complete the comprehensive chapter review worksheet including '
    'all long questions and diagram labelling exercises';
const _longDesc =
    'Read pages 120 to 145 carefully, solve every exercise question '
    'in your notebook with complete working, draw and label all the '
    'diagrams neatly, and revise the definitions for tomorrow\'s '
    'class test. Bring your completed work for checking.';
const _longEvent =
    'Annual Science Exhibition & Inter-House Project Competition '
    'Prize Distribution Ceremony';
const _longLocation =
    'Main Auditorium, Ground Floor, Block C Building, Senior Wing';
const _longRoom = 'Examination Hall 4, Second Floor, Block B';
const _longEmail = 'muhammad.abdullah.binkhalid@students.phintech.edu.pk';

const _classInfo = ClassInfo(id: 'c10', name: _longClass);
const _classInfo2 = ClassInfo(id: 'c9', name: _longClass2);

const _students = [
  StudentInfo(
    id: 's1',
    name: _longName,
    roll: 'ADM-2026-001234',
    classId: 'c10',
    className: _longClass,
  ),
  StudentInfo(
    id: 's2',
    name: _longName2,
    roll: 'ADM-2026-001235',
    classId: 'c10',
    className: _longClass,
  ),
  StudentInfo(
    id: 's3',
    name: 'Syed Muhammad Hassan Ali Shah Bukhari',
    roll: 'ADM-2026-001236',
    classId: 'c10',
    className: _longClass,
  ),
];

List<AttendanceDay> _history() => [
  for (var i = 0; i < 12; i++)
    AttendanceDay(
      date: DateTime(2026, 12, 14 - i),
      status: i % 4 == 3 ? 'Leave' : (i % 4 == 2 ? 'Absent' : 'Present'),
      className: _longClass,
    ),
];

List<TestResult> _results() => [
  TestResult(
    studentId: 's1',
    subject: _longSubject,
    testName: 'Comprehensive Mid-Term Assessment Paper One',
    totalMarks: 10000,
    obtainedMarks: 9876,
    testDate: DateTime(2026, 12, 10),
    published: true,
  ),
  TestResult(
    studentId: 's1',
    subject: _longSubject2,
    testName: 'Chapter 12 Grand Revision Test & Quiz',
    totalMarks: 1250,
    obtainedMarks: 1105,
    testDate: DateTime(2026, 12, 8),
    published: true,
  ),
];

Map<String, dynamic> _homeworkMap(String id) => {
  'id': id,
  'classId': 'c10',
  'className': _longClass,
  'subject': _longSubject,
  'title': _longTitle,
  'description': _longDesc,
  'dueDate': '20 Dec 2026',
  'dueRaw': '2026-12-20',
};

/// Student homework map given TODAY, in the current display-map
/// shape: the student screen opens on today only and matches
/// rows on `givenRaw`, showing `givenDate` as a pill (due pills
/// and the Days stat were removed). Dates are computed at run
/// time so this case keeps rendering the long cards every day.
Map<String, dynamic> _studentHomeworkMap(String id) {
  final now = DateTime.now();
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  String two(int v) => v.toString().padLeft(2, '0');
  return {
    ..._homeworkMap(id),
    'givenRaw': '${now.year}-${two(now.month)}-${two(now.day)}',
    'givenDate': '${now.day} ${months[now.month - 1]} ${now.year}',
  };
}

List<Map<String, String>> _timetableDay() => [
  TimetableEntry(
    id: 't1',
    classId: 'c10',
    className: _longClass,
    dayOfWeek: 1,
    periodNo: 1,
    startTime: '08:00',
    endTime: '08:45',
    subject: _longSubject,
    room: _longRoom,
    teacherName: _longName,
  ).toDisplayMap(),
  TimetableEntry(
    id: 't2',
    classId: 'c9',
    className: _longClass2,
    dayOfWeek: 1,
    periodNo: 2,
    startTime: '08:50',
    endTime: '09:35',
    subject: _longSubject2,
    room: _longRoom,
    teacherName: _longName2,
  ).toDisplayMap(),
];

List<Map<String, String>> _examMaps() => [
  ExamItem(
    id: 'e1',
    classId: 'c10',
    className: _longClass,
    subject: _longSubject,
    examDate: DateTime(2026, 12, 21),
    startTime: '09:00',
    endTime: '12:00',
    room: _longRoom,
    examType: 'Practical Examination (Oral + Written)',
  ).toDisplayMap(),
  ExamItem(
    id: 'e2',
    classId: 'c9',
    className: _longClass2,
    subject: _longSubject2,
    examDate: DateTime(2026, 12, 22),
    startTime: '09:00',
    endTime: '11:30',
    room: _longRoom,
    examType: 'Written Examination',
  ).toDisplayMap(),
];

class _FakeNotificationsService extends NotificationsService {
  _FakeNotificationsService(List<AppNotification> seed) {
    replaceItems(seed);
    tableReady.value = true;
  }

  @override
  Future<void> refresh() async {}
}

class _Case {
  final String name;
  final Widget Function() build;
  final void Function()? seed;

  /// Optional interaction after seeding (e.g. typing long text).
  final Future<void> Function(WidgetTester tester)? interact;
  const _Case(this.name, this.build, [this.seed, this.interact]);
}

/// Long seeded text that must actually be on screen per case, so
/// a silently-unseeded screen cannot pass vacuously.
const _expectText = <String, String>{
  'teacher classes': _longClass,
  'teacher homework classes': _longClass,
  'teacher homework list': 'Complete the comprehensive',
  'teacher add homework': 'Edit Homework',
  'teacher timetable': _longSubject,
  'teacher datesheet': 'Practical Examination',
  'teacher calendar': 'Annual Science Exhibition',
  'teacher class students': _longName,
  'teacher results': _longSubject,
  'student homework': 'Complete the comprehensive',
  'student timetable': _longSubject,
  'student datesheet': _longSubject,
  'student fees': 'VCH-2026-DEC-100456789',
  'student attendance': 'My Attendance',
  'student results': _longSubject,
  'student performance': _longName,
  'notifications': 'New homework: Complete',
};

List<_Case> _cases() {
  final today = DateTime.now();
  return [
    _Case('teacher classes', () => ClassesScreen(), () {
      final c = Get.find<ClassesController>();
      c.classInfos.assignAll(const [_classInfo, _classInfo2]);
      c.classes.assignAll(const [_longClass, _longClass2]);
      c.isLoading.value = false;
      c.loadError.value = '';
    }),
    _Case('teacher homework classes', () => HomeworkClasses(), () {
      final c = Get.find<HomeworkController>();
      c.classInfos.assignAll(const [_classInfo, _classInfo2]);
      c.homeworkClasses.assignAll(const [_longClass, _longClass2]);
      c.homeworkList.assignAll([
        for (var i = 0; i < 24; i++) _homeworkMap('h$i'),
      ]);
      c.isLoading.value = false;
      c.loadError.value = '';
    }),
    _Case(
      'teacher homework list',
      () {
        Get.put(HomeworkController());
        return HomeworkList(className: _longClass);
      },
      () {
        final c = Get.find<HomeworkController>();
        c.classInfos.assignAll(const [_classInfo]);
        c.homeworkClasses.assignAll(const [_longClass]);
        c.homeworkList.assignAll([_homeworkMap('h1'), _homeworkMap('h2')]);
        c.isLoading.value = false;
        c.loadError.value = '';
      },
    ),
    _Case(
      'teacher add homework',
      () {
        Get.put(HomeworkController());
        return const AddHomework(
          className: _longClass,
          homework: {
            'subject': 'Physical Education',
            'title': _longTitle,
            'description': _longDesc,
            'dueRaw': '2026-12-20',
          },
        );
      },
      () {
        final c = Get.find<HomeworkController>();
        c.isLoading.value = false;
      },
    ),
    _Case('teacher timetable', () => TimetableScreen(), () {
      final c = Get.find<TimetableController>();
      c.assignedClasses.assignAll(const [_classInfo, _classInfo2]);
      c.timetable.assignAll({for (var d = 1; d <= 5; d++) d: _timetableDay()});
      c.isLoading.value = false;
    }),
    _Case('teacher datesheet', () => DateSheetScreen(), () {
      final c = Get.find<DateSheetController>();
      c.assignedClasses.assignAll(const [_classInfo, _classInfo2]);
      c.classes.assignAll(const ['All Classes', _longClass, _longClass2]);
      c.dateSheet.assignAll(_examMaps());
      c.isLoading.value = false;
    }),
    _Case('teacher calendar', () => CalendarScreen(), () {
      final c = Get.find<CalendarController>();
      c.assignedClasses.assignAll(const [_classInfo, _classInfo2]);
      final events = [
        SchoolEvent(
          id: 'ev1',
          title: _longEvent,
          date: today,
          startTime: '09:00',
          endTime: '13:00',
          location: _longLocation,
          type: 'Meeting',
          classId: 'c10',
          className: _longClass,
        ),
        SchoolEvent(
          id: 'ev2',
          title: '$_longSubject Examination — $_longClass',
          date: today,
          startTime: '14:00',
          endTime: '17:00',
          location: _longRoom,
          type: 'Exam',
          classId: 'c10',
          className: _longClass,
          isExam: true,
        ),
      ];
      c.items.assignAll(events);
      c.events.assignAll({
        dateKey(today): [for (final e in events) e.toDisplayMap()],
      });
      c.selectedDate.value = today;
      c.displayedMonth.value = DateTime(today.year, today.month);
      c.isLoading.value = false;
    }),
    _Case(
      'teacher class students',
      () {
        return ClassStudentsScreen(className: _longClass);
      },
      () {
        final c = Get.find<ClassStudentsController>();
        c.students.assignAll([
          for (final s in _students)
            {
              'id': s.id,
              'name': s.name,
              'roll': s.roll,
              'email': _longEmail,
              'admissionNo': 'ADM-2026-001234-PHINTECH',
              'avatarUrl': '',
              'classId': 'c10',
              'className': _longClass,
            },
        ]);
        c.attendance.assignAll(const {
          's1': 'Present',
          's2': 'Absent',
          's3': 'Leave',
        });
        c.isLoading.value = false;
        c.loadError.value = '';
      },
    ),
    _Case(
      'teacher results',
      () => TeacherResultsScreen(
        initialClasses: const [_classInfo, _classInfo2],
        initialStudents: _students,
        initialTests: [
          ClassTest(
            subject: _longSubject,
            testName: 'Comprehensive Mid-Term Assessment Paper One',
            totalMarks: 10000,
            testDate: DateTime(2026, 12, 10),
            published: true,
            entries: 128,
          ),
          ClassTest(
            subject: _longSubject2,
            testName: 'Chapter 12 Grand Revision Test & Quiz',
            totalMarks: 1250,
            testDate: DateTime(2026, 12, 8),
            published: false,
            entries: 96,
          ),
        ],
      ),
      null,
      (tester) async {
        // Type a long subject so the live SubjectPill preview in
        // the form header renders at full length.
        await tester.enterText(find.byType(TextField).first, _longSubject2);
        await tester.pump(const Duration(milliseconds: 400));
      },
    ),
    _Case('student homework', () => const StdHomeworkScreen(), () {
      final c = Get.find<StdHomeworkController>();
      c.homeworkList.assignAll([
        _studentHomeworkMap('h1'),
        _studentHomeworkMap('h2'),
      ]);
      c.className.value = _longClass;
      c.hasClass.value = true;
      c.isLoading.value = false;
      c.errorMessage.value = '';
    }),
    _Case('student timetable', () => const StdTimetableScreen(), () {
      final c = Get.find<StdTimetableController>();
      c.timetable.assignAll({for (var d = 1; d <= 5; d++) d: _timetableDay()});
      c.className.value = _longClass;
      c.hasClass.value = true;
      c.isLoading.value = false;
      c.errorMessage.value = '';
    }),
    _Case('student datesheet', () => const StdDateSheetScreen(), () {
      final c = Get.find<StdDateSheetController>();
      c.dateSheet.assignAll(_examMaps());
      c.classes.assignAll(const [_longClass, _longClass2]);
      c.selectedClass.value = _longClass;
      c.hasClass.value = true;
      c.isLoading.value = false;
      c.errorMessage.value = '';
    }),
    _Case('student fees', () => const StdFeeScreen(), () {
      final c = Get.find<StdFeeController>();
      c.currentVoucher.assignAll({
        'voucherId': 'VCH-2026-DEC-100456789',
        'month': 'December 2026 (Full Academic Term)',
        'issueDate': '01 December 2026',
        'dueDate': '10 December 2026',
        'tuitionFee': 125000,
        'examFee': 18500,
        'labCharges': 12750,
        'discount': 5250,
        'status': StdFeeStatus.overdue,
      });
      c.paymentHistory.assignAll([
        {
          'voucherId': 'VCH-2026-NOV-100456788',
          'month': 'November 2026 (Full Academic Term)',
          'paidDate': '07 November 2026',
          'amount': 151000,
          'paymentMethod': 'JazzCash Mobile Account / 1Link Bill Payment',
          'status': StdFeeStatus.paid,
        },
        {
          'voucherId': 'VCH-2026-OCT-100456787',
          'month': 'October 2026 (Full Academic Term)',
          'paidDate': '05 October 2026',
          'amount': 151000,
          'paymentMethod': 'EasyPaisa Mobile Account Transfer',
          'status': StdFeeStatus.paid,
        },
      ]);
    }),
    _Case(
      'student attendance',
      () => StdAttendanceScreen(initialHistory: _history()),
    ),
    _Case(
      'student results',
      () => StdResultsScreen(initialResults: _results()),
    ),
    _Case(
      'student performance',
      () => StudentPerformanceScreen(
        student: _students.first,
        initialHistory: _history(),
        initialResults: _results(),
      ),
    ),
    _Case(
      'notifications',
      () => NotificationsScreen(
        service: _FakeNotificationsService([
          AppNotification(
            id: '1',
            title: 'New homework: $_longTitle',
            body: _longDesc,
            type: 'homework',
            isRead: false,
            createdAt: DateTime.now().subtract(const Duration(minutes: 5)),
          ),
          AppNotification(
            id: '2',
            title:
                'Result published: $_longSubject '
                'Comprehensive Mid-Term Assessment Paper One',
            body:
                'Your result for $_longSubject2 is now available. '
                'You obtained 9,876 out of 10,000 marks.',
            type: 'result',
            isRead: false,
            createdAt: DateTime.now().subtract(const Duration(hours: 3)),
          ),
          AppNotification(
            id: '3',
            title:
                'Fee bill generated for December 2026 '
                '(Full Academic Term) — Rs. 151,000',
            body:
                'Your December fee bill of Rs. 151,000 is ready. '
                'Please pay before 10 December 2026 to avoid a late fee.',
            type: 'fees',
            isRead: true,
            createdAt: DateTime.now().subtract(const Duration(days: 2)),
          ),
        ]),
      ),
    ),
  ];
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/shared_preferences'),
          (call) async => <String, dynamic>{},
        );
    await Supabase.initialize(
      url: 'https://example.supabase.co',
      publishableKey: 'test-anon-key',
    );
  });

  tearDown(() async {
    AppColors.dark = false;
    await Get.deleteAll(force: true);
  });

  for (final dark in [false, true]) {
    for (final width in [320.0, 360.0, 390.0, 1200.0]) {
      for (final entry in _cases()) {
        testWidgets(
          '${entry.name} long data at $width ${dark ? 'dark' : 'light'}',
          (tester) async {
            AppColors.dark = dark;
            tester.view.physicalSize = Size(width, 1000);
            tester.view.devicePixelRatio = 1.0;
            addTearDown(tester.view.reset);
            await tester.pumpWidget(GetMaterialApp(home: entry.build()));
            // Let controller loads settle (no signed-in user), then
            // seed the long data so it cannot be overwritten.
            await tester.pump(const Duration(seconds: 2));
            await tester.pump(const Duration(seconds: 2));
            entry.seed?.call();
            await tester.pump();
            await tester.pump(const Duration(milliseconds: 1400));
            await entry.interact?.call(tester);
            expect(
              find.textContaining(_expectText[entry.name]!),
              findsWidgets,
              reason: '${entry.name} long data not on screen',
            );
            expect(
              tester.takeException(),
              isNull,
              reason:
                  '${entry.name} overflowed at $width '
                  '(${dark ? 'dark' : 'light'})',
            );
          },
        );
      }
    }
  }

  // Empty / error / no-data states (no seeding): the same screens
  // before any rows load, at the narrowest phone and on web.
  final emptyScreens = <String, Widget Function()>{
    'teacher classes empty': () => ClassesScreen(),
    'teacher homework classes empty': () => HomeworkClasses(),
    'teacher timetable empty': () => TimetableScreen(),
    'teacher datesheet empty': () => DateSheetScreen(),
    'teacher calendar empty': () => CalendarScreen(),
    'teacher class students empty': () =>
        ClassStudentsScreen(className: _longClass),
    'teacher results empty': () =>
        const TeacherResultsScreen(initialClasses: []),
    'student homework empty': () => const StdHomeworkScreen(),
    'student timetable empty': () => const StdTimetableScreen(),
    'student datesheet empty': () => const StdDateSheetScreen(),
    'student fees empty': () => const StdFeeScreen(),
    'student attendance empty': () =>
        const StdAttendanceScreen(initialHistory: []),
    'student results empty': () => const StdResultsScreen(initialResults: []),
    'student performance empty': () => StudentPerformanceScreen(
      student: _students.first,
      initialHistory: const [],
      initialResults: const [],
    ),
    'notifications empty': () =>
        NotificationsScreen(service: _FakeNotificationsService(const [])),
  };

  for (final dark in [false, true]) {
    for (final width in [320.0, 1200.0]) {
      for (final entry in emptyScreens.entries) {
        testWidgets('${entry.key} at $width ${dark ? 'dark' : 'light'}', (
          tester,
        ) async {
          AppColors.dark = dark;
          tester.view.physicalSize = Size(width, 1000);
          tester.view.devicePixelRatio = 1.0;
          addTearDown(tester.view.reset);
          // Student fees starts on demo data; clear it after the
          // first frames to reach the true empty-voucher state.
          await tester.pumpWidget(GetMaterialApp(home: entry.value()));
          await tester.pump(const Duration(seconds: 2));
          await tester.pump(const Duration(seconds: 2));
          if (entry.key == 'student fees empty') {
            final c = Get.find<StdFeeController>();
            c.currentVoucher.assignAll({'voucherId': null});
            c.paymentHistory.clear();
            await tester.pump();
          }
          await tester.pump(const Duration(milliseconds: 1400));
          expect(
            tester.takeException(),
            isNull,
            reason:
                '${entry.key} overflowed at $width '
                '(${dark ? 'dark' : 'light'})',
          );
        });
      }
    }
  }

  // Larger system font (accessibility text scale) with the same
  // long data on a typical phone width.
  for (final entry in _cases()) {
    testWidgets('${entry.name} long data textScale 1.3 at 390', (tester) async {
      AppColors.dark = false;
      tester.view.physicalSize = const Size(390, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        GetMaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: const TextScaler.linear(1.3)),
            child: child!,
          ),
          home: entry.build(),
        ),
      );
      await tester.pump(const Duration(seconds: 2));
      await tester.pump(const Duration(seconds: 2));
      entry.seed?.call();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 1400));
      await entry.interact?.call(tester);
      expect(
        tester.takeException(),
        isNull,
        reason: '${entry.name} overflowed at textScale 1.3',
      );
    });
  }
}
