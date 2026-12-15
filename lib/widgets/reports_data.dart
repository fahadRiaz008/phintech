import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:phintech/widgets/attendance_data.dart';

/// Data layer for the Admin Reports centre: monthly attendance,
/// fees collection, defaulters and result sheets, all read live
/// from Supabase (attendance / fee_vouchers / test_results /
/// students / classes / profiles). Aggregation is kept in pure
/// top-level builders so it can be unit-tested without a database;
/// [ReportsData] only fetches rows and hands them to the builders.

// ------------------------------------------------------------------
// Months
// ------------------------------------------------------------------

/// 'December 2026' — the same label fee vouchers store in `month`.
String monthLabel(DateTime month) => DateFormat('MMMM yyyy').format(month);

/// First day of the month containing [date].
DateTime monthStart(DateTime date) => DateTime(date.year, date.month);

/// First day of the next month (exclusive range end).
DateTime nextMonthStart(DateTime month) =>
    DateTime(month.year, month.month + 1);

/// Current month first, then the previous [count] - 1 months.
List<DateTime> recentMonths({int count = 12, DateTime? now}) {
  final base = monthStart(now ?? DateTime.now());
  return [
    for (var i = 0; i < count; i++) DateTime(base.year, base.month - i),
  ];
}

String moneyRs(int amount) => 'Rs. ${NumberFormat('#,##0').format(amount)}';

// ------------------------------------------------------------------
// Attendance report
// ------------------------------------------------------------------

class AttendanceMark {
  final String studentId;
  final String status; // Present / Absent / Leave
  final DateTime date;

  const AttendanceMark({
    required this.studentId,
    required this.status,
    required this.date,
  });
}

class StudentAttendanceRow {
  final StudentInfo student;
  final int present;
  final int absent;
  final int leave;

  const StudentAttendanceRow({
    required this.student,
    this.present = 0,
    this.absent = 0,
    this.leave = 0,
  });

  int get marked => present + absent + leave;

  double get percent =>
      attendancePercent(present: present, absent: absent, leave: leave);
}

class AttendanceReportData {
  final String scopeLabel; // class name or 'Whole School'
  final String monthLabel;
  final List<StudentAttendanceRow> rows;

  /// Distinct dates on which attendance was marked in the month.
  final int schoolDays;

  const AttendanceReportData({
    required this.scopeLabel,
    required this.monthLabel,
    required this.rows,
    required this.schoolDays,
  });

  int get totalPresent => rows.fold(0, (sum, r) => sum + r.present);
  int get totalAbsent => rows.fold(0, (sum, r) => sum + r.absent);
  int get totalLeave => rows.fold(0, (sum, r) => sum + r.leave);
  int get totalMarked => totalPresent + totalAbsent + totalLeave;

  double get overallPercent => attendancePercent(
        present: totalPresent,
        absent: totalAbsent,
        leave: totalLeave,
      );

  bool get isEmpty => rows.isEmpty || totalMarked == 0;
}

/// Aggregates raw marks into one row per student. Students with no
/// marks in the month still appear (all zeros) so the report shows
/// the full class strength. Rows are ordered by class, then roll.
AttendanceReportData buildAttendanceReport({
  required String scopeLabel,
  required String monthLabel,
  required List<StudentInfo> students,
  required List<AttendanceMark> marks,
}) {
  final counts = <String, Map<String, int>>{};
  final days = <String>{};
  for (final mark in marks) {
    final bucket = counts.putIfAbsent(mark.studentId, () => {});
    bucket[mark.status] = (bucket[mark.status] ?? 0) + 1;
    days.add(dateKey(mark.date));
  }
  final sorted = [...students]..sort((a, b) {
      final byClass = compareClassNames(a.className, b.className);
      if (byClass != 0) return byClass;
      final byRoll = a.rollNum.compareTo(b.rollNum);
      return byRoll != 0 ? byRoll : a.name.compareTo(b.name);
    });
  return AttendanceReportData(
    scopeLabel: scopeLabel,
    monthLabel: monthLabel,
    schoolDays: days.length,
    rows: [
      for (final student in sorted)
        StudentAttendanceRow(
          student: student,
          present: counts[student.id]?[kStatusPresent] ?? 0,
          absent: counts[student.id]?[kStatusAbsent] ?? 0,
          leave: counts[student.id]?[kStatusLeave] ?? 0,
        ),
    ],
  );
}

// ------------------------------------------------------------------
// Fees collection + defaulters
// ------------------------------------------------------------------

/// 'paid' stays paid; an unpaid voucher past its due date reads as
/// 'overdue' (same rule AdminController applies to its list).
String effectiveVoucherStatus({
  required String status,
  required DateTime? dueDate,
  DateTime? now,
}) {
  if (status == 'unpaid' &&
      dueDate != null &&
      dueDate.isBefore((now ?? DateTime.now())
          .subtract(const Duration(days: 1)))) {
    return 'overdue';
  }
  return status;
}

class FeeVoucherRow {
  final String studentId;
  final String studentName;
  final String className;
  final String roll;
  final String voucherNo;
  final String month;
  final DateTime? dueDate;
  final int total;

  /// Effective status: paid / unpaid / overdue.
  final String status;

  const FeeVoucherRow({
    required this.studentId,
    required this.studentName,
    required this.className,
    this.roll = '',
    this.voucherNo = '',
    required this.month,
    this.dueDate,
    required this.total,
    required this.status,
  });

  bool get isPaid => status == 'paid';
  bool get isOverdue => status == 'overdue';

  int get rollNum =>
      int.tryParse(roll.replaceAll(RegExp(r'[^0-9]'), '')) ?? 999999;

  String get statusLabel => status.toUpperCase();
}

class ClassFeeBreakdown {
  final String className;
  final int billed;
  final int collected;
  final int paidCount;
  final int unpaidCount;

  const ClassFeeBreakdown({
    required this.className,
    required this.billed,
    required this.collected,
    required this.paidCount,
    required this.unpaidCount,
  });

  int get outstanding => billed - collected;
  int get voucherCount => paidCount + unpaidCount;

  double get collectionPercent =>
      billed == 0 ? 0 : collected / billed * 100;
}

class FeesReportData {
  final String monthLabel;
  final List<FeeVoucherRow> vouchers;
  final List<ClassFeeBreakdown> byClass;

  const FeesReportData({
    required this.monthLabel,
    required this.vouchers,
    required this.byClass,
  });

  int get billed => vouchers.fold(0, (sum, v) => sum + v.total);
  int get collected =>
      vouchers.where((v) => v.isPaid).fold(0, (sum, v) => sum + v.total);
  int get outstanding => billed - collected;
  int get paidCount => vouchers.where((v) => v.isPaid).length;
  int get unpaidCount => vouchers.where((v) => !v.isPaid).length;
  int get overdueCount => vouchers.where((v) => v.isOverdue).length;

  double get collectionPercent =>
      billed == 0 ? 0 : collected / billed * 100;

  bool get isEmpty => vouchers.isEmpty;
}

FeesReportData buildFeesReport({
  required String monthLabel,
  required List<FeeVoucherRow> vouchers,
}) {
  final grouped = <String, List<FeeVoucherRow>>{};
  for (final voucher in vouchers) {
    grouped.putIfAbsent(voucher.className, () => []).add(voucher);
  }
  final classNames = grouped.keys.toList()..sort(compareClassNames);
  return FeesReportData(
    monthLabel: monthLabel,
    vouchers: vouchers,
    byClass: [
      for (final name in classNames)
        ClassFeeBreakdown(
          className: name,
          billed: grouped[name]!.fold(0, (sum, v) => sum + v.total),
          collected: grouped[name]!
              .where((v) => v.isPaid)
              .fold(0, (sum, v) => sum + v.total),
          paidCount: grouped[name]!.where((v) => v.isPaid).length,
          unpaidCount: grouped[name]!.where((v) => !v.isPaid).length,
        ),
    ],
  );
}

/// Unpaid + overdue vouchers, ordered by class then roll number —
/// the list the office chases for payment.
List<FeeVoucherRow> defaultersFrom(List<FeeVoucherRow> vouchers) {
  final rows = vouchers.where((v) => !v.isPaid).toList()
    ..sort((a, b) {
      final byClass = compareClassNames(a.className, b.className);
      if (byClass != 0) return byClass;
      final byRoll = a.rollNum.compareTo(b.rollNum);
      return byRoll != 0 ? byRoll : a.studentName.compareTo(b.studentName);
    });
  return rows;
}

class DefaultersReportData {
  final String monthLabel;
  final List<FeeVoucherRow> rows;

  const DefaultersReportData({required this.monthLabel, required this.rows});

  int get totalOutstanding => rows.fold(0, (sum, v) => sum + v.total);
  int get overdueCount => rows.where((v) => v.isOverdue).length;
  bool get isEmpty => rows.isEmpty;
}

// ------------------------------------------------------------------
// Result sheet
// ------------------------------------------------------------------

/// Same grade bands the student Results screen uses.
String gradeForPercent(double percent) {
  if (percent >= 90) return 'A+';
  if (percent >= 80) return 'A';
  if (percent >= 70) return 'B';
  if (percent >= 60) return 'C';
  if (percent >= 50) return 'D';
  return 'E';
}

class ResultSheetRow {
  final StudentInfo student;
  final int obtainedMarks;
  final int totalMarks;

  /// 1-based position by obtained marks (ties share a rank).
  final int rank;

  const ResultSheetRow({
    required this.student,
    required this.obtainedMarks,
    required this.totalMarks,
    required this.rank,
  });

  double get percent =>
      totalMarks == 0 ? 0 : obtainedMarks / totalMarks * 100;

  String get grade => gradeForPercent(percent);
}

class ResultSheetData {
  final String className;
  final String subject;
  final String testName;
  final DateTime testDate;
  final int totalMarks;
  final bool published;

  /// Rows in rank order (highest marks first).
  final List<ResultSheetRow> rows;

  const ResultSheetData({
    required this.className,
    required this.subject,
    required this.testName,
    required this.testDate,
    required this.totalMarks,
    required this.published,
    required this.rows,
  });

  /// Marks-weighted class average %.
  double get averagePercent {
    var obtained = 0;
    var total = 0;
    for (final row in rows) {
      obtained += row.obtainedMarks;
      total += row.totalMarks;
    }
    return total == 0 ? 0 : obtained / total * 100;
  }

  ResultSheetRow? get topper => rows.isEmpty ? null : rows.first;
  bool get isEmpty => rows.isEmpty;
}

/// Builds a ranked result sheet from raw results + the class list.
/// Only students with a recorded result appear.
ResultSheetData buildResultSheet({
  required String className,
  required ClassTest test,
  required List<StudentInfo> students,
  required List<TestResult> results,
}) {
  final byId = {for (final s in students) s.id: s};
  final entries = [
    for (final result in results)
      if (byId.containsKey(result.studentId))
        (student: byId[result.studentId]!, result: result),
  ]..sort((a, b) {
      final byMarks =
          b.result.obtainedMarks.compareTo(a.result.obtainedMarks);
      if (byMarks != 0) return byMarks;
      final byRoll = a.student.rollNum.compareTo(b.student.rollNum);
      return byRoll != 0
          ? byRoll
          : a.student.name.compareTo(b.student.name);
    });

  final rows = <ResultSheetRow>[];
  var rank = 0;
  int? lastMarks;
  for (var i = 0; i < entries.length; i++) {
    final marks = entries[i].result.obtainedMarks;
    if (marks != lastMarks) {
      rank = i + 1;
      lastMarks = marks;
    }
    rows.add(ResultSheetRow(
      student: entries[i].student,
      obtainedMarks: marks,
      totalMarks: entries[i].result.totalMarks,
      rank: rank,
    ));
  }

  return ResultSheetData(
    className: className,
    subject: test.subject,
    testName: test.testName,
    testDate: test.testDate,
    totalMarks: test.totalMarks,
    published: test.published,
    rows: rows,
  );
}

// ------------------------------------------------------------------
// Supabase queries
// ------------------------------------------------------------------

class ReportsData {
  ReportsData._();

  static SupabaseClient get _db => Supabase.instance.client;

  static Future<List<ClassInfo>> classes() => AttendanceData.allClasses();

  /// Students of one class, or every admitted student when [cls]
  /// is null (whole school).
  static Future<List<StudentInfo>> students({ClassInfo? cls}) async {
    var query = _db.from('students').select(
          'profile_id, roll_number, admission_no, class_id, '
          'profiles(full_name, avatar_url), classes(name)',
        );
    if (cls != null) query = query.eq('class_id', cls.id);
    final rows = await query;
    return [
      for (final row in rows)
        StudentInfo(
          id: row['profile_id']?.toString() ?? '',
          name: studentDisplayName(
            name: row['profiles'] is Map
                ? row['profiles']['full_name']?.toString()
                : null,
            roll: row['roll_number']?.toString(),
            admissionNo: row['admission_no']?.toString(),
          ),
          roll: row['roll_number']?.toString() ?? '',
          classId: row['class_id']?.toString() ?? '',
          className: cls?.name ??
              (row['classes'] is Map
                  ? (row['classes']['name']?.toString() ?? '')
                  : ''),
          avatarUrl: row['profiles'] is Map
              ? (row['profiles']['avatar_url']?.toString() ?? '')
              : '',
        ),
    ];
  }

  /// Monthly attendance for one class or the whole school.
  static Future<AttendanceReportData> attendanceReport({
    ClassInfo? cls,
    required DateTime month,
  }) async {
    final start = monthStart(month);
    var marksQuery = _db
        .from('attendance')
        .select('student_id, status, date')
        .gte('date', dateKey(start))
        .lt('date', dateKey(nextMonthStart(start)));
    if (cls != null) marksQuery = marksQuery.eq('class_id', cls.id);

    final results = await Future.wait<dynamic>([
      students(cls: cls),
      marksQuery,
    ]);
    final studentList = results[0] as List<StudentInfo>;
    final markRows = results[1] as List;
    return buildAttendanceReport(
      scopeLabel: cls?.name ?? 'Whole School',
      monthLabel: monthLabel(start),
      students: studentList,
      marks: [
        for (final row in markRows)
          AttendanceMark(
            studentId: row['student_id']?.toString() ?? '',
            status: row['status']?.toString() ?? '',
            date: DateTime.tryParse(row['date']?.toString() ?? '') ?? start,
          ),
      ],
    );
  }

  /// Every voucher issued for [month] ('MMMM yyyy'), with student
  /// name/class/roll joined in and effective status applied.
  static Future<List<FeeVoucherRow>> feeVouchersForMonth(
      String month) async {
    final results = await Future.wait<dynamic>([
      _db
          .from('fee_vouchers')
          .select(
            'student_id, voucher_no, month, due_date, tuition_fee, '
            'exam_fee, lab_charges, discount, status',
          )
          .eq('month', month),
      students(),
    ]);
    final voucherRows = results[0] as List;
    final studentList = results[1] as List<StudentInfo>;
    final byId = {for (final s in studentList) s.id: s};
    return [
      for (final row in voucherRows)
        _voucherRow(row, byId[row['student_id']?.toString() ?? '']),
    ];
  }

  static FeeVoucherRow _voucherRow(
    Map<String, dynamic> row,
    StudentInfo? student,
  ) {
    final total = ((row['tuition_fee'] as num?)?.toInt() ?? 0) +
        ((row['exam_fee'] as num?)?.toInt() ?? 0) +
        ((row['lab_charges'] as num?)?.toInt() ?? 0) -
        ((row['discount'] as num?)?.toInt() ?? 0);
    final dueDate = DateTime.tryParse(row['due_date']?.toString() ?? '');
    return FeeVoucherRow(
      studentId: row['student_id']?.toString() ?? '',
      studentName: (student?.name.isNotEmpty ?? false)
          ? student!.name
          : 'Student',
      className: student?.className ?? '',
      roll: student?.roll ?? '',
      voucherNo: row['voucher_no']?.toString() ?? '',
      month: row['month']?.toString() ?? '',
      dueDate: dueDate,
      total: total,
      status: effectiveVoucherStatus(
        status: row['status']?.toString() ?? 'unpaid',
        dueDate: dueDate,
      ),
    );
  }

  static Future<FeesReportData> feesReport(String month) async {
    final vouchers = await feeVouchersForMonth(month);
    return buildFeesReport(monthLabel: month, vouchers: vouchers);
  }

  static Future<DefaultersReportData> defaultersReport(
      String month) async {
    final vouchers = await feeVouchersForMonth(month);
    return DefaultersReportData(
      monthLabel: month,
      rows: defaultersFrom(vouchers),
    );
  }

  /// Tests entered for a class, newest first.
  static Future<List<ClassTest>> testsForClass(String classId) =>
      AttendanceData.classTests(classId);

  /// Ranked result sheet for one test of one class.
  static Future<ResultSheetData> resultSheet({
    required ClassInfo cls,
    required ClassTest test,
  }) async {
    final results = await Future.wait<dynamic>([
      AttendanceData.classStudents(cls),
      _db
          .from('test_results')
          .select(
            'id, student_id, class_id, subject, test_name, '
            'total_marks, obtained_marks, test_date, published',
          )
          .eq('class_id', cls.id)
          .eq('subject', test.subject)
          .eq('test_name', test.testName)
          .eq('test_date', dateKey(test.testDate)),
    ]);
    final studentList = results[0] as List<StudentInfo>;
    final resultRows = results[1] as List;
    return buildResultSheet(
      className: cls.name,
      test: test,
      students: studentList,
      results: [
        for (final row in resultRows)
          TestResult(
            id: row['id']?.toString() ?? '',
            studentId: row['student_id']?.toString() ?? '',
            classId: row['class_id']?.toString() ?? '',
            subject: row['subject']?.toString() ?? '',
            testName: row['test_name']?.toString() ?? '',
            totalMarks: (row['total_marks'] as num?)?.toInt() ?? 0,
            obtainedMarks: (row['obtained_marks'] as num?)?.toInt() ?? 0,
            testDate:
                DateTime.tryParse(row['test_date']?.toString() ?? '') ??
                    test.testDate,
            published: row['published'] == true,
          ),
      ],
    );
  }
}
