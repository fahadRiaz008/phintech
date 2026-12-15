import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:phintech/admin_app/views/reports/report_screens.dart';
import 'package:phintech/admin_app/views/reports/reports_screen.dart';
import 'package:phintech/widgets/attendance_data.dart';
import 'package:phintech/widgets/glass_polish.dart';
import 'package:phintech/widgets/report_pdf.dart';
import 'package:phintech/widgets/reports_data.dart';

StudentInfo _student(
  String id,
  String name, {
  String roll = '',
  String className = 'Class 5',
}) => StudentInfo(id: id, name: name, roll: roll, className: className);

FeeVoucherRow _voucher({
  required String name,
  String className = 'Class 5',
  String roll = '1',
  int total = 5300,
  String status = 'unpaid',
  DateTime? dueDate,
}) => FeeVoucherRow(
  studentId: name,
  studentName: name,
  className: className,
  roll: roll,
  voucherNo: 'VCH-2026-DEC-C5-R$roll',
  month: 'December 2026',
  dueDate: dueDate ?? DateTime(2026, 12, 10),
  total: total,
  status: status,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('months', () {
    test('recentMonths starts at current month, newest first', () {
      final months = recentMonths(now: DateTime(2026, 12, 14));
      expect(months.length, 12);
      expect(monthLabel(months.first), 'December 2026');
      expect(monthLabel(months[1]), 'November 2026');
      expect(monthLabel(months.last), 'January 2026');
    });

    test('month range helpers', () {
      expect(monthStart(DateTime(2026, 12, 14)), DateTime(2026, 12));
      expect(nextMonthStart(DateTime(2026, 12)), DateTime(2027, 1));
    });
  });

  group('attendance aggregation', () {
    final students = [
      _student('s2', 'Bilal Ahmed', roll: '2'),
      _student('s1', 'Ali Raza', roll: '1'),
      _student('s3', 'Fatima Noor', roll: '1', className: 'Class 6'),
    ];
    final marks = [
      AttendanceMark(
        studentId: 's1',
        status: 'Present',
        date: DateTime(2026, 12, 1),
      ),
      AttendanceMark(
        studentId: 's1',
        status: 'Present',
        date: DateTime(2026, 12, 2),
      ),
      AttendanceMark(
        studentId: 's1',
        status: 'Absent',
        date: DateTime(2026, 12, 3),
      ),
      AttendanceMark(
        studentId: 's1',
        status: 'Leave',
        date: DateTime(2026, 12, 4),
      ),
      AttendanceMark(
        studentId: 's2',
        status: 'Present',
        date: DateTime(2026, 12, 1),
      ),
      AttendanceMark(
        studentId: 's2',
        status: 'Present',
        date: DateTime(2026, 12, 2),
      ),
    ];

    test('per-student counts, percent, ordering and school days', () {
      final data = buildAttendanceReport(
        scopeLabel: 'Whole School',
        monthLabel: 'December 2026',
        students: students,
        marks: marks,
      );
      // Class order first (Class 5 before Class 6), then roll.
      expect(data.rows.map((r) => r.student.id), ['s1', 's2', 's3']);
      expect(data.schoolDays, 4);
      final ali = data.rows.first;
      expect(ali.present, 2);
      expect(ali.absent, 1);
      expect(ali.leave, 1);
      expect(ali.percent, 50); // 2 present of 4 marked
      // Student with no marks still appears with zeros.
      expect(data.rows.last.marked, 0);
      expect(data.rows.last.percent, 0);
    });

    test('overall totals and percent', () {
      final data = buildAttendanceReport(
        scopeLabel: 'Class 5',
        monthLabel: 'December 2026',
        students: students,
        marks: marks,
      );
      expect(data.totalPresent, 4);
      expect(data.totalAbsent, 1);
      expect(data.totalLeave, 1);
      expect(data.overallPercent, closeTo(66.67, 0.01));
      expect(data.isEmpty, isFalse);
    });

    test('empty month is flagged empty but keeps students', () {
      final data = buildAttendanceReport(
        scopeLabel: 'Class 5',
        monthLabel: 'December 2026',
        students: students,
        marks: const [],
      );
      expect(data.isEmpty, isTrue);
      expect(data.rows.length, 3);
      expect(data.overallPercent, 0);
    });
  });

  group('fees aggregation', () {
    final vouchers = [
      _voucher(name: 'Ali', roll: '1', total: 5300, status: 'paid'),
      _voucher(name: 'Bilal', roll: '2', total: 5300, status: 'unpaid'),
      _voucher(
        name: 'Fatima',
        className: 'Class 6',
        roll: '1',
        total: 6000,
        status: 'overdue',
      ),
      _voucher(
        name: 'Zainab',
        className: 'Class 6',
        roll: '2',
        total: 6000,
        status: 'paid',
      ),
    ];

    test('totals, counts and collection percent', () {
      final data = buildFeesReport(
        monthLabel: 'December 2026',
        vouchers: vouchers,
      );
      expect(data.billed, 22600);
      expect(data.collected, 11300);
      expect(data.outstanding, 11300);
      expect(data.paidCount, 2);
      expect(data.unpaidCount, 2);
      expect(data.overdueCount, 1);
      expect(data.collectionPercent, 50);
    });

    test('per-class breakdown in school order', () {
      final data = buildFeesReport(
        monthLabel: 'December 2026',
        vouchers: vouchers,
      );
      expect(data.byClass.map((c) => c.className), ['Class 5', 'Class 6']);
      expect(data.byClass.first.billed, 10600);
      expect(data.byClass.first.collected, 5300);
      expect(data.byClass.first.outstanding, 5300);
      expect(data.byClass.last.collectionPercent, 50);
    });

    test('empty month', () {
      final data = buildFeesReport(
        monthLabel: 'December 2026',
        vouchers: const [],
      );
      expect(data.isEmpty, isTrue);
      expect(data.collectionPercent, 0);
      expect(data.byClass, isEmpty);
    });

    test('effective status: unpaid past due becomes overdue', () {
      expect(
        effectiveVoucherStatus(
          status: 'unpaid',
          dueDate: DateTime(2026, 12, 10),
          now: DateTime(2026, 12, 14),
        ),
        'overdue',
      );
      expect(
        effectiveVoucherStatus(
          status: 'unpaid',
          dueDate: DateTime(2026, 12, 20),
          now: DateTime(2026, 12, 14),
        ),
        'unpaid',
      );
      expect(
        effectiveVoucherStatus(
          status: 'paid',
          dueDate: DateTime(2026, 12, 10),
          now: DateTime(2026, 12, 14),
        ),
        'paid',
      );
    });
  });

  group('defaulters', () {
    test('only unpaid/overdue, ordered by class then roll', () {
      final rows = defaultersFrom([
        _voucher(name: 'Paid Kid', roll: '1', status: 'paid'),
        _voucher(
          name: 'Class6 Kid',
          className: 'Class 6',
          roll: '1',
          status: 'overdue',
        ),
        _voucher(name: 'Roll9', roll: '9', status: 'unpaid'),
        _voucher(name: 'Roll3', roll: '3', status: 'overdue'),
      ]);
      expect(rows.map((r) => r.studentName), ['Roll3', 'Roll9', 'Class6 Kid']);
      final data = DefaultersReportData(
        monthLabel: 'December 2026',
        rows: rows,
      );
      expect(data.totalOutstanding, 5300 * 3);
      expect(data.overdueCount, 2);
    });
  });

  group('result sheet', () {
    final test_ = ClassTest(
      subject: 'Mathematics',
      testName: 'Chapter 4 Test',
      totalMarks: 50,
      testDate: DateTime(2026, 12, 12),
      published: true,
      entries: 4,
    );
    final students = [
      _student('s1', 'Ali Raza', roll: '1'),
      _student('s2', 'Bilal Ahmed', roll: '2'),
      _student('s3', 'Fatima Noor', roll: '3'),
      _student('s4', 'Zainab Tariq', roll: '4'),
    ];
    TestResult result(String id, int obtained) => TestResult(
      studentId: id,
      subject: 'Mathematics',
      testName: 'Chapter 4 Test',
      totalMarks: 50,
      obtainedMarks: obtained,
      testDate: DateTime(2026, 12, 12),
      published: true,
    );

    test('ranking with ties, average, topper and grades', () {
      final data = buildResultSheet(
        className: 'Class 5',
        test: test_,
        students: students,
        results: [
          result('s1', 40),
          result('s2', 48),
          result('s3', 48),
          result('s4', 25),
        ],
      );
      expect(data.rows.map((r) => r.student.id), ['s2', 's3', 's1', 's4']);
      expect(data.rows.map((r) => r.rank), [1, 1, 3, 4]);
      expect(data.topper!.student.name, 'Bilal Ahmed');
      // (40+48+48+25) / 200 = 80.5%
      expect(data.averagePercent, closeTo(80.5, 0.001));
      expect(data.rows.first.grade, 'A+'); // 96%
      expect(data.rows.last.grade, 'D'); // 50%
    });

    test('grade bands match the student results screen', () {
      expect(gradeForPercent(90), 'A+');
      expect(gradeForPercent(89.9), 'A');
      expect(gradeForPercent(80), 'A');
      expect(gradeForPercent(70), 'B');
      expect(gradeForPercent(60), 'C');
      expect(gradeForPercent(50), 'D');
      expect(gradeForPercent(49), 'E');
      expect(gradeForPercent(0), 'E');
    });

    test('results for unknown students are skipped', () {
      final data = buildResultSheet(
        className: 'Class 5',
        test: test_,
        students: students,
        results: [result('ghost', 50)],
      );
      expect(data.isEmpty, isTrue);
      expect(data.topper, isNull);
      expect(data.averagePercent, 0);
    });
  });

  group('report PDFs', () {
    void expectPdf(List<int> bytes) {
      expect(bytes.length, greaterThan(2000));
      expect(String.fromCharCodes(bytes.take(4)), '%PDF');
    }

    test('attendance report PDF (with rows and empty)', () async {
      final data = buildAttendanceReport(
        scopeLabel: 'Class 5',
        monthLabel: 'December 2026',
        students: [
          for (var i = 1; i <= 45; i++)
            _student('s$i', 'Student Number $i', roll: '$i'),
        ],
        marks: [
          for (var i = 1; i <= 45; i++)
            AttendanceMark(
              studentId: 's$i',
              status: i.isEven ? 'Absent' : 'Present',
              date: DateTime(2026, 12, 1),
            ),
        ],
      );
      expectPdf(await buildAttendanceReportPdf(data));

      final empty = buildAttendanceReport(
        scopeLabel: 'Whole School',
        monthLabel: 'December 2026',
        students: const [],
        marks: const [],
      );
      expectPdf(await buildAttendanceReportPdf(empty));
    });

    test('fees report PDF', () async {
      final data = buildFeesReport(
        monthLabel: 'December 2026',
        vouchers: [
          _voucher(name: 'Ali', status: 'paid'),
          _voucher(name: 'Bilal', roll: '2', status: 'overdue'),
        ],
      );
      expectPdf(await buildFeesReportPdf(data));
      expectPdf(
        await buildFeesReportPdf(
          buildFeesReport(monthLabel: 'December 2026', vouchers: const []),
        ),
      );
    });

    test('defaulters report PDF', () async {
      final data = DefaultersReportData(
        monthLabel: 'December 2026',
        rows: defaultersFrom([
          _voucher(name: 'Bilal', roll: '2', status: 'overdue'),
          _voucher(name: 'Ali', roll: '1', status: 'paid'),
        ]),
      );
      expectPdf(await buildDefaultersReportPdf(data));
      expectPdf(
        await buildDefaultersReportPdf(
          const DefaultersReportData(monthLabel: 'December 2026', rows: []),
        ),
      );
    });

    test('result sheet PDF', () async {
      final data = buildResultSheet(
        className: 'Class 5',
        test: ClassTest(
          subject: 'Mathematics',
          testName: 'Chapter 4 Test',
          totalMarks: 50,
          testDate: DateTime(2026, 12, 12),
          published: false,
          entries: 2,
        ),
        students: [
          _student('s1', 'Ali Raza', roll: '1'),
          _student('s2', 'Bilal Ahmed', roll: '2'),
        ],
        results: [
          TestResult(
            studentId: 's1',
            subject: 'Mathematics',
            testName: 'Chapter 4 Test',
            totalMarks: 50,
            obtainedMarks: 44,
            testDate: DateTime(2026, 12, 12),
          ),
          TestResult(
            studentId: 's2',
            subject: 'Mathematics',
            testName: 'Chapter 4 Test',
            totalMarks: 50,
            obtainedMarks: 31,
            testDate: DateTime(2026, 12, 12),
          ),
        ],
      );
      expectPdf(await buildResultSheetPdf(data));
    });

    test('filename is clean and descriptive', () {
      expect(
        reportPdfFilename('Attendance Report', ['Class 5', 'December 2026']),
        'Phintech-Attendance-Report-Class-5-December-2026.pdf',
      );
    });
  });

  group('report screens render without overflow', () {
    final classes = [
      const ClassInfo(id: 'c5', name: 'Class 5'),
      const ClassInfo(id: 'c6', name: 'Class 6'),
    ];

    AttendanceReportData sampleAttendance() => buildAttendanceReport(
      scopeLabel: 'Whole School',
      monthLabel: monthLabel(DateTime.now()),
      students: [
        _student('s1', 'Ali Raza', roll: '1'),
        _student('s2', 'Bilal Ahmed', roll: '2'),
        _student('s3', 'Fatima Noor', roll: '1', className: 'Class 6'),
      ],
      marks: [
        AttendanceMark(
          studentId: 's1',
          status: 'Present',
          date: DateTime(2026, 12, 1),
        ),
        AttendanceMark(
          studentId: 's2',
          status: 'Absent',
          date: DateTime(2026, 12, 1),
        ),
        AttendanceMark(
          studentId: 's3',
          status: 'Leave',
          date: DateTime(2026, 12, 1),
        ),
      ],
    );

    final screens = <String, Widget Function()>{
      'reports hub': () => const ReportsScreen(),
      'attendance report': () => AttendanceReportScreen(
        classesLoader: () async => classes,
        reportLoader: ({ClassInfo? cls, required DateTime month}) async =>
            sampleAttendance(),
      ),
      'fees report': () => FeesReportScreen(
        reportLoader: (month) async => buildFeesReport(
          monthLabel: month,
          vouchers: [
            _voucher(name: 'Ali', status: 'paid'),
            _voucher(name: 'Bilal', roll: '2', status: 'overdue'),
            _voucher(
              name: 'Fatima',
              className: 'Class 6',
              status: 'paid',
              total: 6000,
            ),
          ],
        ),
      ),
      'defaulters report': () => DefaultersReportScreen(
        reportLoader: (month) async => DefaultersReportData(
          monthLabel: month,
          rows: defaultersFrom([
            _voucher(name: 'Bilal Ahmed', roll: '2', status: 'overdue'),
            _voucher(name: 'Ali Raza', roll: '1', status: 'unpaid'),
          ]),
        ),
      ),
      'result sheet': () => ResultSheetScreen(
        classesLoader: () async => classes,
        testsLoader: (classId) async => [
          ClassTest(
            subject: 'Mathematics',
            testName: 'Chapter 4 Test',
            totalMarks: 50,
            testDate: DateTime(2026, 12, 12),
            published: true,
            entries: 3,
          ),
        ],
        sheetLoader: ({required cls, required test}) async => buildResultSheet(
          className: cls.name,
          test: test,
          students: [
            _student('s1', 'Ali Raza', roll: '1'),
            _student('s2', 'Bilal Ahmed', roll: '2'),
            _student('s3', 'Fatima Noor', roll: '3'),
          ],
          results: [
            TestResult(
              studentId: 's1',
              subject: 'Mathematics',
              testName: 'Chapter 4 Test',
              totalMarks: 50,
              obtainedMarks: 48,
              testDate: DateTime(2026, 12, 12),
              published: true,
            ),
            TestResult(
              studentId: 's2',
              subject: 'Mathematics',
              testName: 'Chapter 4 Test',
              totalMarks: 50,
              obtainedMarks: 35,
              testDate: DateTime(2026, 12, 12),
              published: true,
            ),
            TestResult(
              studentId: 's3',
              subject: 'Mathematics',
              testName: 'Chapter 4 Test',
              totalMarks: 50,
              obtainedMarks: 22,
              testDate: DateTime(2026, 12, 12),
              published: true,
            ),
          ],
        ),
      ),
    };

    tearDown(() async {
      await Get.deleteAll(force: true);
    });

    for (final width in [320.0, 390.0, 1200.0, 1440.0]) {
      for (final entry in screens.entries) {
        testWidgets('${entry.key} renders at $width', (tester) async {
          tester.view.physicalSize = Size(width, 1400);
          tester.view.devicePixelRatio = 1.0;
          addTearDown(tester.view.reset);
          await tester.pumpWidget(GetMaterialApp(home: entry.value()));
          await tester.pump(const Duration(seconds: 2));
          await tester.pump(const Duration(seconds: 2));
          expect(
            tester.takeException(),
            isNull,
            reason: '${entry.key} overflowed at $width',
          );
        });
      }
    }
  });

  // Summary-card rule on the report detail screens: on
  // mobile/tablet (<1024) the header + summary/KPI band stay
  // fixed and only the filters/preview/PDF below scroll; on
  // web (>=1024) only the header is fixed and the summary
  // scrolls up with the content.
  group('report detail summary-card scroll rule', () {
    tearDown(() async {
      await Get.deleteAll(force: true);
    });

    Widget feesScreen() => FeesReportScreen(
      reportLoader: (month) async => buildFeesReport(
        monthLabel: month,
        vouchers: [
          for (var i = 1; i <= 12; i++) ...[
            _voucher(
              name: 'Paid $i',
              className: 'Class $i',
              roll: '1',
              status: 'paid',
            ),
            _voucher(
              name: 'Unpaid $i',
              className: 'Class $i',
              roll: '2',
              status: 'overdue',
            ),
          ],
        ],
      ),
    );

    Widget attendanceScreen() => AttendanceReportScreen(
      classesLoader: () async => [const ClassInfo(id: 'c5', name: 'Class 5')],
      reportLoader: ({ClassInfo? cls, required DateTime month}) async =>
          buildAttendanceReport(
            scopeLabel: 'Whole School',
            monthLabel: monthLabel(month),
            students: [
              for (var i = 1; i <= 30; i++)
                _student('s$i', 'Student Number $i', roll: '$i'),
            ],
            marks: [
              for (var i = 1; i <= 30; i++)
                AttendanceMark(
                  studentId: 's$i',
                  status: 'Present',
                  date: DateTime(2026, 12, 1),
                ),
            ],
          ),
    );

    Widget defaultersScreen() => DefaultersReportScreen(
      reportLoader: (month) async => DefaultersReportData(
        monthLabel: month,
        rows: defaultersFrom([
          for (var i = 1; i <= 20; i++)
            _voucher(
              name: 'Defaulter Number $i',
              roll: '$i',
              status: i.isEven ? 'overdue' : 'unpaid',
            ),
        ]),
      ),
    );

    Widget resultSheetScreen() => ResultSheetScreen(
      classesLoader: () async => [const ClassInfo(id: 'c5', name: 'Class 5')],
      testsLoader: (classId) async => [
        ClassTest(
          subject: 'Mathematics',
          testName: 'Chapter 4 Test',
          totalMarks: 50,
          testDate: DateTime(2026, 12, 12),
          published: true,
          entries: 30,
        ),
      ],
      sheetLoader: ({required cls, required test}) async => buildResultSheet(
        className: cls.name,
        test: test,
        students: [
          for (var i = 1; i <= 30; i++)
            _student('s$i', 'Student Number $i', roll: '$i'),
        ],
        results: [
          for (var i = 1; i <= 30; i++)
            TestResult(
              studentId: 's$i',
              subject: 'Mathematics',
              testName: 'Chapter 4 Test',
              totalMarks: 50,
              obtainedMarks: 50 - i,
              testDate: DateTime(2026, 12, 12),
              published: true,
            ),
        ],
      ),
    );

    final screens = <String, (Widget Function(), String)>{
      'fees report': (feesScreen, 'fees-report-summary'),
      'attendance report': (attendanceScreen, 'attendance-report-summary'),
      'defaulters report': (defaultersScreen, 'defaulters-report-summary'),
      'result sheet': (resultSheetScreen, 'result-sheet-summary'),
    };

    for (final entry in screens.entries) {
      for (final web in [false, true]) {
        testWidgets(
          '${entry.key} summary ${web ? 'scrolls on web' : 'fixed on mobile'}, header fixed',
          (tester) async {
            final size = web ? const Size(1280, 800) : const Size(360, 640);
            tester.view.physicalSize = size;
            tester.view.devicePixelRatio = 1.0;
            addTearDown(tester.view.reset);
            await tester.pumpWidget(GetMaterialApp(home: entry.value.$1()));
            await tester.pump(const Duration(seconds: 2));
            await tester.pump(const Duration(seconds: 2));

            final summary = find.byKey(ValueKey(entry.value.$2));
            final header = find.byType(ModernInnerHeader);
            expect(summary, findsOneWidget);
            expect(header, findsOneWidget);
            // Filters and the PDF button survive the move.
            expect(
              find.text('Download PDF', skipOffstage: false),
              findsOneWidget,
            );
            final summaryTop = tester.getTopLeft(summary).dy;
            final headerTop = tester.getTopLeft(header).dy;

            await tester.dragFrom(
              Offset(size.width / 2, size.height - 60),
              const Offset(0, -420),
            );
            await tester.pump(const Duration(milliseconds: 700));

            if (web) {
              expect(
                tester.getTopLeft(summary).dy,
                lessThan(summaryTop - 40),
                reason: 'web summary must scroll up with the content',
              );
            } else {
              expect(
                tester.getTopLeft(summary).dy,
                summaryTop,
                reason: 'mobile summary must stay fixed',
              );
            }
            expect(
              tester.getTopLeft(header).dy,
              headerTop,
              reason: 'header stays fixed at every width',
            );
            expect(tester.takeException(), isNull);
          },
        );
      }
    }
  });
}
