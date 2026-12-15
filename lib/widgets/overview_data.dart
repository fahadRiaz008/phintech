import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:phintech/widgets/attendance_data.dart';
import 'package:phintech/widgets/reports_data.dart';

/// Data layer for the Admin Overview dashboard — the whole
/// school on one screen. Reuses the existing layers
/// ([AttendanceData.schoolSummary] for today + class strength,
/// reports month/money helpers + effective voucher status for
/// fees) and adds the few aggregate queries the overview needs
/// (teacher count, last school days, fee months, upcoming
/// events/exams, recent admissions). All queries run in
/// parallel; aggregation lives in pure top-level builders so it
/// can be unit-tested without a database. No new tables/SQL.

// ------------------------------------------------------------------
// Models
// ------------------------------------------------------------------

/// Today's whole-school attendance picture.
class TodayAttendance {
  final int present;
  final int absent;
  final int leave;
  final int totalStudents;

  /// Classes that have marked at least one student today.
  final int markedClasses;

  /// Classes that have students (empty classes don't count
  /// against the marked progress).
  final int activeClasses;

  /// Highest-% marked class, or null when nothing is marked.
  final ClassDaySummary? bestClass;

  /// Lowest-% marked class under 85%, else first unmarked class
  /// with students, else null (all good) — same rule as the
  /// Admin Attendance tab insights.
  final ClassDaySummary? attentionClass;

  const TodayAttendance({
    required this.present,
    required this.absent,
    required this.leave,
    required this.totalStudents,
    required this.markedClasses,
    required this.activeClasses,
    required this.bestClass,
    required this.attentionClass,
  });

  int get marked => present + absent + leave;
  bool get isMarked => marked > 0;

  double get percent =>
      attendancePercent(present: present, absent: absent, leave: leave);

  double get markedProgress =>
      activeClasses == 0 ? 0 : markedClasses / activeClasses;
}

/// One school day's whole-school attendance (chart point).
class DayAttendance {
  final DateTime date;
  final int present;
  final int absent;
  final int leave;

  const DayAttendance({
    required this.date,
    required this.present,
    required this.absent,
    required this.leave,
  });

  int get marked => present + absent + leave;
  double get percent =>
      attendancePercent(present: present, absent: absent, leave: leave);

  /// 'Mon' style axis label.
  String get dayLabel => DateFormat('EEE').format(date);

  /// '14 Dec' style detail label.
  String get dateLabel => DateFormat('d MMM').format(date);
}

/// One month's fee totals (current month card + 6-month chart).
class MonthFees {
  /// 'December 2026' — the label vouchers store.
  final String month;

  /// 'Dec' axis label.
  final String shortLabel;
  final int billed;
  final int collected;
  final int paidCount;
  final int unpaidCount;
  final int overdueCount;

  const MonthFees({
    required this.month,
    required this.shortLabel,
    required this.billed,
    required this.collected,
    required this.paidCount,
    required this.unpaidCount,
    required this.overdueCount,
  });

  int get outstanding => billed - collected;
  int get voucherCount => paidCount + unpaidCount;

  /// Students still to pay this month.
  int get defaulters => unpaidCount;

  double get collectionPercent => billed == 0 ? 0 : collected / billed * 100;
  bool get isEmpty => voucherCount == 0;
}

/// One upcoming event or exam.
class UpcomingItem {
  final String title;

  /// Class name / type detail line ('Class 5 • Quiz',
  /// 'Whole School', ...).
  final String subtitle;
  final DateTime date;
  final String timeLabel;
  final bool isExam;

  const UpcomingItem({
    required this.title,
    required this.subtitle,
    required this.date,
    required this.timeLabel,
    required this.isExam,
  });

  /// Whole days from [now]'s date (0 = today).
  int daysFrom(DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(date.year, date.month, date.day);
    return day.difference(today).inDays;
  }

  String countdownLabel(DateTime now) {
    final days = daysFrom(now);
    if (days <= 0) return 'Today';
    if (days == 1) return 'Tomorrow';
    return 'In $days days';
  }
}

/// Students admitted into one class.
class ClassStrength {
  final String className;
  final int students;

  const ClassStrength({required this.className, required this.students});
}

/// One of the most recently admitted students.
class RecentAdmission {
  final String name;
  final String className;
  final String roll;
  final String avatarUrl;
  final DateTime? admissionDate;

  const RecentAdmission({
    required this.name,
    required this.className,
    required this.roll,
    required this.avatarUrl,
    required this.admissionDate,
  });

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'))
      ..removeWhere((p) => p.isEmpty);
    if (parts.isEmpty) return '';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
}

/// Everything the Overview screen renders, in one snapshot.
class OverviewData {
  final int totalStudents;
  final int totalTeachers;
  final int totalClasses;
  final TodayAttendance today;

  /// Last marked school days, oldest first (chart order).
  final List<DayAttendance> attendanceWeek;

  /// Current month fees.
  final MonthFees feesThisMonth;

  /// Last 6 months, oldest first (chart order).
  final List<MonthFees> feesMonths;

  /// Next events + exams merged, soonest first.
  final List<UpcomingItem> upcoming;

  /// Every class in school order with its strength.
  final List<ClassStrength> classStrength;

  /// Latest admitted students, newest first.
  final List<RecentAdmission> recentAdmissions;

  const OverviewData({
    required this.totalStudents,
    required this.totalTeachers,
    required this.totalClasses,
    required this.today,
    required this.attendanceWeek,
    required this.feesThisMonth,
    required this.feesMonths,
    required this.upcoming,
    required this.classStrength,
    required this.recentAdmissions,
  });

  bool get feesChartHasData => feesMonths.any((m) => !m.isEmpty);
}

// ------------------------------------------------------------------
// Pure builders
// ------------------------------------------------------------------

/// Whole-school today picture from the per-class summary the
/// Attendance tab already loads.
TodayAttendance buildTodayAttendance(List<ClassDaySummary> summary) {
  var present = 0, absent = 0, leave = 0, total = 0;
  for (final c in summary) {
    present += c.present;
    absent += c.absent;
    leave += c.leave;
    total += c.totalStudents;
  }
  final active = summary.where((c) => c.totalStudents > 0).toList();
  final marked = active.where((c) => c.isMarked).toList();

  ClassDaySummary? best;
  if (marked.isNotEmpty) {
    final sorted = [...marked]
      ..sort((a, b) {
        final byPercent = b.presentPercent.compareTo(a.presentPercent);
        return byPercent != 0 ? byPercent : b.present.compareTo(a.present);
      });
    best = sorted.first;
  }

  ClassDaySummary? attention;
  if (marked.isNotEmpty) {
    final sorted = [...marked]
      ..sort((a, b) => a.presentPercent.compareTo(b.presentPercent));
    if (sorted.first.presentPercent < 85) attention = sorted.first;
  }
  attention ??= active.where((c) => !c.isMarked).firstOrNull;

  return TodayAttendance(
    present: present,
    absent: absent,
    leave: leave,
    totalStudents: total,
    markedClasses: marked.length,
    activeClasses: active.length,
    bestClass: best,
    attentionClass: attention,
  );
}

/// Groups raw attendance rows (date + status) into the last
/// [days] school days that actually have marks, oldest first.
/// Future-dated rows are ignored.
List<DayAttendance> buildAttendanceWeek(
  List<Map<String, dynamic>> rows, {
  int days = 7,
  DateTime? now,
}) {
  final today = now ?? DateTime.now();
  final todayKey = dateKey(today);
  final byDate = <String, Map<String, int>>{};
  for (final row in rows) {
    final key = row['date']?.toString() ?? '';
    if (key.isEmpty || key.compareTo(todayKey) > 0) continue;
    final status = row['status']?.toString() ?? '';
    final bucket = byDate.putIfAbsent(key, () => {});
    bucket[status] = (bucket[status] ?? 0) + 1;
  }
  final keys = byDate.keys.toList()..sort();
  final last = keys.length <= days ? keys : keys.sublist(keys.length - days);
  return [
    for (final key in last)
      DayAttendance(
        date: DateTime.tryParse(key) ?? today,
        present: byDate[key]?[kStatusPresent] ?? 0,
        absent: byDate[key]?[kStatusAbsent] ?? 0,
        leave: byDate[key]?[kStatusLeave] ?? 0,
      ),
  ];
}

int _voucherTotal(Map<String, dynamic> row) =>
    ((row['tuition_fee'] as num?)?.toInt() ?? 0) +
    ((row['exam_fee'] as num?)?.toInt() ?? 0) +
    ((row['lab_charges'] as num?)?.toInt() ?? 0) -
    ((row['discount'] as num?)?.toInt() ?? 0);

/// Fee totals for the last [months] months (oldest first) from
/// raw voucher rows. Months with no vouchers come back zeroed
/// so the chart keeps its axis.
List<MonthFees> buildFeesMonths(
  List<Map<String, dynamic>> rows, {
  int months = 6,
  DateTime? now,
}) {
  final monthDates = recentMonths(count: months, now: now).reversed.toList();
  final byMonth = <String, List<Map<String, dynamic>>>{};
  for (final row in rows) {
    byMonth.putIfAbsent(row['month']?.toString() ?? '', () => []).add(row);
  }
  return [
    for (final date in monthDates)
      () {
        final label = monthLabel(date);
        final vouchers = byMonth[label] ?? const [];
        var billed = 0, collected = 0;
        var paid = 0, unpaid = 0, overdue = 0;
        for (final row in vouchers) {
          final total = _voucherTotal(row);
          billed += total;
          final status = effectiveVoucherStatus(
            status: row['status']?.toString() ?? 'unpaid',
            dueDate: DateTime.tryParse(row['due_date']?.toString() ?? ''),
            now: now,
          );
          if (status == 'paid') {
            collected += total;
            paid++;
          } else {
            unpaid++;
            if (status == 'overdue') overdue++;
          }
        }
        return MonthFees(
          month: label,
          shortLabel: DateFormat('MMM').format(date),
          billed: billed,
          collected: collected,
          paidCount: paid,
          unpaidCount: unpaid,
          overdueCount: overdue,
        );
      }(),
  ];
}

String _timeLabel(dynamic start, dynamic end) {
  String fmt(dynamic t) {
    if (t == null) return '';
    final parts = t.toString().split(':');
    if (parts.length < 2) return '';
    final dt = DateTime(
      2000,
      1,
      1,
      int.tryParse(parts[0]) ?? 0,
      int.tryParse(parts[1]) ?? 0,
    );
    return DateFormat('hh:mm a').format(dt);
  }

  final s = fmt(start);
  final e = fmt(end);
  if (s.isEmpty && e.isEmpty) return 'All Day';
  if (e.isEmpty) return s;
  return '$s - $e';
}

String _classNameOf(Map<String, dynamic> row) {
  final cls = row['classes'];
  return cls is Map ? (cls['name']?.toString() ?? '') : '';
}

/// Merges upcoming event + exam rows into one soonest-first
/// list capped at [limit]. Past items are dropped.
List<UpcomingItem> buildUpcoming({
  required List<Map<String, dynamic>> eventRows,
  required List<Map<String, dynamic>> examRows,
  int limit = 5,
  DateTime? now,
}) {
  final today = now ?? DateTime.now();
  final todayDate = DateTime(today.year, today.month, today.day);
  final items = <UpcomingItem>[];

  for (final row in eventRows) {
    final date = DateTime.tryParse(row['event_date']?.toString() ?? '');
    if (date == null || date.isBefore(todayDate)) continue;
    final className = _classNameOf(row);
    final type = row['event_type']?.toString() ?? '';
    final parts = [
      if (className.isNotEmpty) className else 'Whole School',
      if (type.isNotEmpty) type,
    ];
    items.add(
      UpcomingItem(
        title: row['title']?.toString() ?? 'Event',
        subtitle: parts.join(' • '),
        date: date,
        timeLabel: _timeLabel(row['start_time'], row['end_time']),
        isExam: false,
      ),
    );
  }
  for (final row in examRows) {
    final date = DateTime.tryParse(row['exam_date']?.toString() ?? '');
    if (date == null || date.isBefore(todayDate)) continue;
    final className = _classNameOf(row);
    final type = row['exam_type']?.toString() ?? '';
    final subject = row['subject']?.toString() ?? 'Exam';
    final parts = [
      if (className.isNotEmpty) className,
      if (type.isNotEmpty) type,
    ];
    items.add(
      UpcomingItem(
        title: '$subject Exam',
        subtitle: parts.isEmpty ? 'Exam' : parts.join(' • '),
        date: date,
        timeLabel: _timeLabel(row['start_time'], row['end_time']),
        isExam: true,
      ),
    );
  }
  items.sort((a, b) {
    final byDate = a.date.compareTo(b.date);
    if (byDate != 0) return byDate;
    return a.title.compareTo(b.title);
  });
  return items.length <= limit ? items : items.sublist(0, limit);
}

/// Class strength bars from the per-class summary, school order
/// (the summary already arrives sorted).
List<ClassStrength> buildClassStrength(List<ClassDaySummary> summary) => [
  for (final c in summary)
    ClassStrength(className: c.classInfo.name, students: c.totalStudents),
];

/// Recent admissions from raw student rows (already newest
/// first from the query).
List<RecentAdmission> buildRecentAdmissions(List<Map<String, dynamic>> rows) =>
    [
      for (final row in rows)
        RecentAdmission(
          name: studentDisplayName(
            name: row['profiles'] is Map
                ? row['profiles']['full_name']?.toString()
                : null,
            roll: row['roll_number']?.toString(),
            admissionNo: row['admission_no']?.toString(),
          ),
          className: _classNameOf(row),
          roll: row['roll_number']?.toString() ?? '',
          avatarUrl: row['profiles'] is Map
              ? (row['profiles']['avatar_url']?.toString() ?? '')
              : '',
          admissionDate:
              DateTime.tryParse(row['admission_date']?.toString() ?? '') ??
              DateTime.tryParse(row['created_at']?.toString() ?? ''),
        ),
    ];

// ------------------------------------------------------------------
// Supabase queries
// ------------------------------------------------------------------

class OverviewDataService {
  OverviewDataService._();

  static SupabaseClient get _db => Supabase.instance.client;

  /// Last loaded snapshot, kept in memory so reopening the
  /// Overview paints instantly while fresh data loads in the
  /// background (stale-while-revalidate, same as Attendance).
  static OverviewData? _cache;
  static OverviewData? get cached => _cache;

  /// Whole-school snapshot. Every query is independent, so
  /// they all run in parallel. Optional tables (fees, events,
  /// exams) degrade to empty sections instead of failing the
  /// whole screen if their SQL has not run yet.
  static Future<OverviewData> load({DateTime? now}) async {
    final today = now ?? DateTime.now();
    final feeMonthLabels = [
      for (final m in recentMonths(count: 6, now: today)) monthLabel(m),
    ];

    Future<List<Map<String, dynamic>>> optional(Future<dynamic> query) async {
      try {
        final rows = await query;
        return [
          for (final row in rows as List) Map<String, dynamic>.from(row as Map),
        ];
      } catch (_) {
        return const [];
      }
    }

    final results = await Future.wait<dynamic>([
      AttendanceData.schoolSummary(today),
      optional(_db.from('profiles').select('id').eq('role', 'teacher')),
      optional(
        _db
            .from('attendance')
            .select('date, status')
            .gte('date', dateKey(today.subtract(const Duration(days: 21))))
            .lte('date', dateKey(today)),
      ),
      optional(
        _db
            .from('fee_vouchers')
            .select(
              'month, due_date, tuition_fee, exam_fee, '
              'lab_charges, discount, status',
            )
            .inFilter('month', feeMonthLabels),
      ),
      optional(
        _db
            .from('events')
            .select(
              'title, event_date, start_time, end_time, '
              'event_type, classes(name)',
            )
            .gte('event_date', dateKey(today))
            .order('event_date')
            .limit(10),
      ),
      optional(
        _db
            .from('exams')
            .select(
              'subject, exam_date, start_time, end_time, '
              'exam_type, classes(name)',
            )
            .gte('exam_date', dateKey(today))
            .order('exam_date')
            .limit(10),
      ),
      optional(
        _db
            .from('students')
            .select(
              'roll_number, admission_no, admission_date, created_at, '
              'classes(name), profiles(full_name, avatar_url)',
            )
            .order('created_at', ascending: false)
            .limit(5),
      ),
    ]);

    final summary = results[0] as List<ClassDaySummary>;
    final teacherRows = results[1] as List<Map<String, dynamic>>;
    final attendanceRows = results[2] as List<Map<String, dynamic>>;
    final voucherRows = results[3] as List<Map<String, dynamic>>;
    final eventRows = results[4] as List<Map<String, dynamic>>;
    final examRows = results[5] as List<Map<String, dynamic>>;
    final admissionRows = results[6] as List<Map<String, dynamic>>;

    final todayAttendance = buildTodayAttendance(summary);
    final feesMonths = buildFeesMonths(voucherRows, now: today);
    final data = OverviewData(
      totalStudents: todayAttendance.totalStudents,
      totalTeachers: teacherRows.length,
      totalClasses: summary.length,
      today: todayAttendance,
      attendanceWeek: buildAttendanceWeek(attendanceRows, now: today),
      feesThisMonth: feesMonths.last,
      feesMonths: feesMonths,
      upcoming: buildUpcoming(
        eventRows: eventRows,
        examRows: examRows,
        now: today,
      ),
      classStrength: buildClassStrength(summary),
      recentAdmissions: buildRecentAdmissions(admissionRows),
    );
    _cache = data;
    return data;
  }
}
