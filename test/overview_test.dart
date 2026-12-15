import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:phintech/admin_app/views/overview/admin_overview_screen.dart';
import 'package:phintech/teachers_app/utils/AppColors/app_colors.dart';
import 'package:phintech/widgets/attendance_data.dart';
import 'package:phintech/widgets/overview_data.dart';

ClassDaySummary _summary(
  String name, {
  int total = 30,
  int present = 0,
  int absent = 0,
  int leave = 0,
}) => ClassDaySummary(
  classInfo: ClassInfo(id: name, name: name),
  totalStudents: total,
  present: present,
  absent: absent,
  leave: leave,
);

OverviewData _sample({bool longNames = false}) {
  final summary = [
    _summary('Nursery', total: 18, present: 16, absent: 1, leave: 1),
    _summary('Class 5', total: 42, present: 38, absent: 3, leave: 1),
    _summary('Class 10', total: 35, present: 20, absent: 12, leave: 3),
    _summary('Class 3', total: 28),
    _summary('Class 7', total: 0),
  ];
  final today = buildTodayAttendance(summary);
  return OverviewData(
    totalStudents: today.totalStudents,
    totalTeachers: 14,
    totalClasses: summary.length,
    today: today,
    attendanceWeek: [
      for (var i = 0; i < 7; i++)
        DayAttendance(
          date: DateTime(2026, 12, 7 + i),
          present: 90 + i * 3,
          absent: 12 - i,
          leave: 3,
        ),
    ],
    feesThisMonth: const MonthFees(
      month: 'December 2026',
      shortLabel: 'Dec',
      billed: 650000,
      collected: 455000,
      paidCount: 86,
      unpaidCount: 37,
      overdueCount: 12,
    ),
    feesMonths: [
      for (var i = 0; i < 6; i++)
        MonthFees(
          month: 'Month $i',
          shortLabel: ['Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'][i],
          billed: 400000 + i * 50000,
          collected: 320000 + i * 30000,
          paidCount: 70 + i,
          unpaidCount: 20,
          overdueCount: 5,
        ),
    ],
    upcoming: [
      UpcomingItem(
        title: longNames
            ? 'Annual Sports Day and Prize Distribution Ceremony'
            : 'Sports Day',
        subtitle: 'Whole School • Event',
        date: DateTime.now().add(const Duration(days: 2)),
        timeLabel: '09:00 AM - 01:00 PM',
        isExam: false,
      ),
      UpcomingItem(
        title: 'Mathematics Exam',
        subtitle: 'Class 10 • Monthly Test',
        date: DateTime.now().add(const Duration(days: 5)),
        timeLabel: '10:00 AM - 12:00 PM',
        isExam: true,
      ),
    ],
    classStrength: buildClassStrength(summary),
    recentAdmissions: [
      RecentAdmission(
        name: longNames
            ? 'Muhammad Abdullah Bin Abdul Rehman Siddiqui'
            : 'Ali Raza',
        className: 'Class 5',
        roll: '12',
        avatarUrl: '',
        admissionDate: DateTime(2026, 12, 12),
      ),
      RecentAdmission(
        name: 'Fatima Noor',
        className: 'Nursery',
        roll: '4',
        avatarUrl: '',
        admissionDate: DateTime(2026, 12, 10),
      ),
    ],
  );
}

OverviewData _empty() {
  final today = buildTodayAttendance(const []);
  return OverviewData(
    totalStudents: 0,
    totalTeachers: 0,
    totalClasses: 0,
    today: today,
    attendanceWeek: const [],
    feesThisMonth: const MonthFees(
      month: 'December 2026',
      shortLabel: 'Dec',
      billed: 0,
      collected: 0,
      paidCount: 0,
      unpaidCount: 0,
      overdueCount: 0,
    ),
    feesMonths: buildFeesMonths(const [], now: DateTime(2026, 12, 14)),
    upcoming: const [],
    classStrength: const [],
    recentAdmissions: const [],
  );
}

Future<void> _pumpOverview(
  WidgetTester tester,
  OverviewData data, {
  required Size size,
  bool dark = false,
}) async {
  AppColors.dark = dark;
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    GetMaterialApp(
      theme: ThemeData(brightness: dark ? Brightness.dark : Brightness.light),
      home: AdminOverviewScreen(initialData: data, loader: () async => data),
    ),
  );
  // Let entrance/count-up/chart animations finish.
  await tester.pump(const Duration(milliseconds: 1200));
  await tester.pump(const Duration(milliseconds: 600));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() {
    AppColors.dark = false;
    Get.reset();
  });

  group('buildTodayAttendance', () {
    test('totals, percent, marked progress, best and attention', () {
      final today = buildTodayAttendance([
        _summary('Nursery', total: 18, present: 16, absent: 1, leave: 1),
        _summary('Class 5', total: 42, present: 38, absent: 3, leave: 1),
        _summary('Class 10', total: 35, present: 20, absent: 12, leave: 3),
        _summary('Class 3', total: 28),
        _summary('Class 7', total: 0),
      ]);
      expect(today.present, 74);
      expect(today.absent, 16);
      expect(today.leave, 5);
      expect(today.totalStudents, 123);
      expect(today.percent, closeTo(74 / 95 * 100, 0.01));
      // Empty Class 7 does not count against marked progress.
      expect(today.activeClasses, 4);
      expect(today.markedClasses, 3);
      expect(today.markedProgress, 0.75);
      expect(today.bestClass?.classInfo.name, 'Class 5');
      // Class 10 is under 85%, so it wins attention over the
      // unmarked Class 3 (same rule as the Attendance tab).
      expect(today.attentionClass?.classInfo.name, 'Class 10');
    });

    test('unmarked class needs attention when marked are healthy', () {
      final today = buildTodayAttendance([
        _summary('Class 5', total: 40, present: 39, absent: 1),
        _summary('Class 3', total: 28),
      ]);
      expect(today.attentionClass?.classInfo.name, 'Class 3');
      expect(today.bestClass?.classInfo.name, 'Class 5');
    });

    test('empty school is safe', () {
      final today = buildTodayAttendance(const []);
      expect(today.percent, 0);
      expect(today.markedProgress, 0);
      expect(today.bestClass, isNull);
      expect(today.attentionClass, isNull);
    });
  });

  group('buildAttendanceWeek', () {
    test('last 7 marked school days, oldest first, future dropped', () {
      final rows = <Map<String, dynamic>>[
        for (var d = 1; d <= 10; d++) ...[
          {
            'date': '2026-12-${d.toString().padLeft(2, '0')}',
            'status': 'Present',
          },
          {
            'date': '2026-12-${d.toString().padLeft(2, '0')}',
            'status': 'Present',
          },
          {
            'date': '2026-12-${d.toString().padLeft(2, '0')}',
            'status': 'Absent',
          },
        ],
        {'date': '2026-12-20', 'status': 'Present'}, // future
        {'date': '', 'status': 'Present'},
      ];
      final week = buildAttendanceWeek(rows, now: DateTime(2026, 12, 14));
      expect(week.length, 7);
      expect(week.first.date, DateTime(2026, 12, 4));
      expect(week.last.date, DateTime(2026, 12, 10));
      expect(week.first.present, 2);
      expect(week.first.percent, closeTo(66.67, 0.01));
    });
  });

  group('buildFeesMonths', () {
    test('six months oldest first with paid/unpaid/overdue split', () {
      Map<String, dynamic> voucher(
        String month,
        String status, {
        String due = '2026-12-10',
      }) => {
        'month': month,
        'status': status,
        'due_date': due,
        'tuition_fee': 4500,
        'exam_fee': 500,
        'lab_charges': 300,
        'discount': 0,
      };
      final months = buildFeesMonths([
        voucher('December 2026', 'paid'),
        voucher('December 2026', 'unpaid'), // past due -> overdue
        voucher('December 2026', 'unpaid', due: '2026-12-28'),
        voucher('November 2026', 'paid'),
      ], now: DateTime(2026, 12, 14));
      expect(months.length, 6);
      expect(months.first.month, 'July 2026');
      expect(months.first.isEmpty, isTrue);
      final december = months.last;
      expect(december.month, 'December 2026');
      expect(december.billed, 5300 * 3);
      expect(december.collected, 5300);
      expect(december.outstanding, 5300 * 2);
      expect(december.paidCount, 1);
      expect(december.defaulters, 2);
      expect(december.overdueCount, 1);
      expect(december.collectionPercent, closeTo(33.33, 0.01));
      expect(months[4].collected, 5300);
    });
  });

  group('buildUpcoming', () {
    test('merges events and exams, soonest first, past dropped, capped', () {
      final items = buildUpcoming(
        eventRows: [
          {
            'title': 'Sports Day',
            'event_date': '2026-12-18',
            'start_time': '09:00:00',
            'end_time': '13:00:00',
            'event_type': 'Event',
            'classes': null,
          },
          {
            'title': 'Old Fair',
            'event_date': '2026-12-01',
            'event_type': 'Event',
          },
        ],
        examRows: [
          {
            'subject': 'Mathematics',
            'exam_date': '2026-12-16',
            'start_time': '10:00:00',
            'end_time': '12:00:00',
            'exam_type': 'Monthly Test',
            'classes': {'name': 'Class 10'},
          },
          {
            'subject': 'English',
            'exam_date': '2026-12-16',
            'exam_type': 'Quiz',
            'classes': {'name': 'Class 5'},
          },
        ],
        now: DateTime(2026, 12, 14),
      );
      expect(items.length, 3);
      expect(items.first.title, 'English Exam');
      expect(items[1].title, 'Mathematics Exam');
      expect(items[1].subtitle, 'Class 10 • Monthly Test');
      expect(items.last.title, 'Sports Day');
      expect(items.last.subtitle, 'Whole School • Event');
      expect(items.last.countdownLabel(DateTime(2026, 12, 14)), 'In 4 days');
      expect(items.first.countdownLabel(DateTime(2026, 12, 15)), 'Tomorrow');
      expect(items.first.countdownLabel(DateTime(2026, 12, 16)), 'Today');
    });
  });

  group('recent admissions + class strength', () {
    test('maps rows with initials fallback data', () {
      final rows = buildRecentAdmissions([
        {
          'roll_number': '12',
          'admission_date': '2026-12-12',
          'classes': {'name': 'Class 5'},
          'profiles': {'full_name': 'Ali Raza', 'avatar_url': ''},
        },
        {'roll_number': '', 'profiles': null, 'classes': null},
      ]);
      expect(rows.first.name, 'Ali Raza');
      expect(rows.first.initials, 'AR');
      expect(rows.first.admissionDate, DateTime(2026, 12, 12));
      expect(rows.last.name, 'Student');
      expect(rows.last.initials, 'S');
    });
  });

  group('AdminOverviewScreen renders', () {
    for (final size in [
      const Size(320, 640),
      const Size(390, 780),
      const Size(1200, 900),
      const Size(1440, 900),
    ]) {
      testWidgets('no overflow at ${size.width.toInt()}px light', (
        tester,
      ) async {
        await _pumpOverview(tester, _sample(longNames: true), size: size);
        expect(find.text('Overview'), findsOneWidget);
        expect(find.text('Students'), findsWidgets);
        expect(find.text("Today's Attendance"), findsOneWidget);
        // Scroll the whole screen to build every card.
        await tester.drag(
          find.byType(SingleChildScrollView),
          const Offset(0, -2400),
        );
        await tester.pump(const Duration(milliseconds: 1200));
        expect(find.text('Recent Admissions'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      testWidgets('no overflow at ${size.width.toInt()}px dark', (
        tester,
      ) async {
        await _pumpOverview(
          tester,
          _sample(longNames: true),
          size: size,
          dark: true,
        );
        await tester.drag(
          find.byType(SingleChildScrollView),
          const Offset(0, -2400),
        );
        await tester.pump(const Duration(milliseconds: 1200));
        expect(find.text('Recent Admissions'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('empty school shows friendly empty states', (tester) async {
      await _pumpOverview(tester, _empty(), size: const Size(390, 780));
      expect(find.text('No students admitted yet'), findsWidgets);
      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, -2400),
      );
      await tester.pump(const Duration(milliseconds: 1200));
      expect(find.text('Nothing scheduled'), findsOneWidget);
      expect(find.text('No admissions yet'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('load failure shows retry, retry recovers', (tester) async {
      tester.view.physicalSize = const Size(390, 780);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      var attempts = 0;
      await tester.pumpWidget(
        GetMaterialApp(
          home: AdminOverviewScreen(
            loader: () async {
              attempts++;
              if (attempts == 1) throw Exception('offline');
              return _sample();
            },
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Overview could not be loaded'), findsOneWidget);
      await tester.tap(find.text('Retry'));
      await tester.pump(const Duration(milliseconds: 1400));
      expect(find.text("Today's Attendance"), findsOneWidget);
      await tester.pump(const Duration(seconds: 3));
      expect(tester.takeException(), isNull);
    });
  });
}
