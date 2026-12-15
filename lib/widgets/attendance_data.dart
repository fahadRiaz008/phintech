import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Shared data layer for Attendance + Test Results, used by the
/// Teacher, Admin and Student screens. All reads/writes go to the
/// real Supabase tables (`attendance` from Phase 2, `test_results`
/// from Phase 4) — no dummy data anywhere; screens show clean
/// empty states until real rows exist.

const String kStatusPresent = 'Present';
const String kStatusAbsent = 'Absent';
const String kStatusLeave = 'Leave';
const List<String> kAttendanceStatuses = [
  kStatusPresent,
  kStatusAbsent,
  kStatusLeave,
];

String dateKey(DateTime date) => DateFormat('yyyy-MM-dd').format(date);

String prettyDate(DateTime date) =>
    DateFormat('EEE, d MMM yyyy').format(date);

/// Display name for a student whose profile row could not be
/// read (RLS) or has a blank name: never blank — falls back to
/// 'Roll 5', then the admission number, then plain 'Student'.
/// A real name is returned trimmed and unchanged.
String studentDisplayName({String? name, String? roll, String? admissionNo}) {
  final n = (name ?? '').trim();
  if (n.isNotEmpty) return n;
  final r = (roll ?? '').trim();
  if (r.isNotEmpty) return 'Roll $r';
  final a = (admissionNo ?? '').trim();
  if (a.isNotEmpty) return 'Student $a';
  return 'Student';
}

/// School order: Nursery, Prep, Class 1..10, then anything else.
int classOrderRank(String name) {
  if (name == 'Nursery') return 0;
  if (name == 'Prep') return 1;
  final n = int.tryParse(name.replaceAll(RegExp(r'[^0-9]'), ''));
  return n == null ? 99 : n + 1;
}

int compareClassNames(String a, String b) {
  final byRank = classOrderRank(a).compareTo(classOrderRank(b));
  return byRank != 0 ? byRank : a.compareTo(b);
}

/// Attendance % = Present / total marked days. Leave counts as a
/// marked day but not as present (same rule the student dashboard
/// chip already uses). Returns 0 when nothing is marked yet.
double attendancePercent({
  required int present,
  required int absent,
  required int leave,
}) {
  final total = present + absent + leave;
  if (total == 0) return 0;
  return present / total * 100;
}

/// Overall test average % across results (marks-weighted, so a
/// 100-mark test counts more than a 10-mark quiz). 0 when empty.
double resultsAveragePercent(List<TestResult> results) {
  var obtained = 0;
  var total = 0;
  for (final r in results) {
    obtained += r.obtainedMarks;
    total += r.totalMarks;
  }
  if (total == 0) return 0;
  return obtained / total * 100;
}

class ClassInfo {
  final String id;
  final String name;

  const ClassInfo({required this.id, required this.name});
}

class StudentInfo {
  final String id; // profiles.id
  final String name;
  final String roll;
  final String classId;
  final String className;
  final String avatarUrl;

  const StudentInfo({
    required this.id,
    required this.name,
    this.roll = '',
    this.classId = '',
    this.className = '',
    this.avatarUrl = '',
  });

  int get rollNum =>
      int.tryParse(roll.replaceAll(RegExp(r'[^0-9]'), '')) ?? 999999;

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }
}

class AttendanceDay {
  final DateTime date;
  final String status;
  final String className;

  const AttendanceDay({
    required this.date,
    required this.status,
    this.className = '',
  });
}

/// One class's attendance picture for a single day (Admin report).
class ClassDaySummary {
  final ClassInfo classInfo;
  final int totalStudents;
  final int present;
  final int absent;
  final int leave;

  const ClassDaySummary({
    required this.classInfo,
    required this.totalStudents,
    this.present = 0,
    this.absent = 0,
    this.leave = 0,
  });

  int get marked => present + absent + leave;
  bool get isMarked => marked > 0;

  /// % present out of the whole class strength.
  double get presentPercent =>
      totalStudents == 0 ? 0 : present / totalStudents * 100;
}

class TestResult {
  final String id;
  final String studentId;
  final String classId;
  final String subject;
  final String testName;
  final int totalMarks;
  final int obtainedMarks;
  final DateTime testDate;
  final bool published;

  const TestResult({
    this.id = '',
    required this.studentId,
    this.classId = '',
    required this.subject,
    required this.testName,
    required this.totalMarks,
    required this.obtainedMarks,
    required this.testDate,
    this.published = false,
  });

  double get percent =>
      totalMarks == 0 ? 0 : obtainedMarks / totalMarks * 100;
}

/// A whole test (one subject + name + date) as entered for a class.
class ClassTest {
  final String subject;
  final String testName;
  final int totalMarks;
  final DateTime testDate;
  final bool published;
  final int entries;

  const ClassTest({
    required this.subject,
    required this.testName,
    required this.totalMarks,
    required this.testDate,
    required this.published,
    required this.entries,
  });

  String get key => '$subject|$testName|${dateKey(testDate)}';
}

class AttendanceData {
  AttendanceData._();

  static SupabaseClient get _db => Supabase.instance.client;
  static String? get currentUserId => _db.auth.currentUser?.id;

  // ------------------------------------------------------------------
  // Classes & students
  // ------------------------------------------------------------------

  /// Every class in the school, in school order.
  static Future<List<ClassInfo>> allClasses() async {
    final rows = await _db.from('classes').select('id, name');
    final classes = [
      for (final row in rows)
        ClassInfo(
          id: row['id']?.toString() ?? '',
          name: row['name']?.toString() ?? '',
        ),
    ]..sort((a, b) => compareClassNames(a.name, b.name));
    return classes;
  }

  /// Only the classes assigned to the signed-in teacher.
  static Future<List<ClassInfo>> myAssignedClasses() async {
    final userId = currentUserId;
    if (userId == null) return const [];
    final rows = await _db
        .from('teacher_classes')
        .select('classes(id, name)')
        .eq('teacher_id', userId);
    final classes = <ClassInfo>[];
    for (final row in rows) {
      final cls = row['classes'];
      if (cls is Map) {
        classes.add(ClassInfo(
          id: cls['id']?.toString() ?? '',
          name: cls['name']?.toString() ?? '',
        ));
      }
    }
    classes.sort((a, b) => compareClassNames(a.name, b.name));
    return classes;
  }

  /// Students admitted into one class, roll-number order.
  static Future<List<StudentInfo>> classStudents(ClassInfo cls) async {
    final rows = await _db
        .from('students')
        .select(
          'profile_id, roll_number, admission_no, '
          'profiles(full_name, avatar_url)',
        )
        .eq('class_id', cls.id);
    final students = [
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
          classId: cls.id,
          className: cls.name,
          avatarUrl: row['profiles'] is Map
              ? (row['profiles']['avatar_url']?.toString() ?? '')
              : '',
        ),
    ]..sort((a, b) {
        final byRoll = a.rollNum.compareTo(b.rollNum);
        return byRoll != 0 ? byRoll : a.name.compareTo(b.name);
      });
    return students;
  }

  // ------------------------------------------------------------------
  // Attendance
  // ------------------------------------------------------------------

  /// Existing marks for a class on a date: studentId -> status.
  static Future<Map<String, String>> marksForClassDate(
    String classId,
    DateTime date,
  ) async {
    final rows = await _db
        .from('attendance')
        .select('student_id, status')
        .eq('class_id', classId)
        .eq('date', dateKey(date));
    return {
      for (final row in rows)
        row['student_id'].toString(): row['status'].toString(),
    };
  }

  /// Saves (insert or update) one day's marks for a class.
  /// [marks] is studentId -> Present/Absent/Leave.
  static Future<void> saveAttendance({
    required String classId,
    required DateTime date,
    required Map<String, String> marks,
  }) async {
    final userId = currentUserId;
    if (userId == null || marks.isEmpty) return;
    await _db.from('attendance').upsert(
      [
        for (final entry in marks.entries)
          {
            'student_id': entry.key,
            'class_id': classId,
            'date': dateKey(date),
            'status': entry.value,
            'marked_by': userId,
          },
      ],
      onConflict: 'student_id,date',
    );
  }

  /// A student's full attendance history, newest first.
  static Future<List<AttendanceDay>> studentHistory(
    String studentId,
  ) async {
    final rows = await _db
        .from('attendance')
        .select('date, status, classes(name)')
        .eq('student_id', studentId)
        .order('date', ascending: false);
    return [
      for (final row in rows)
        AttendanceDay(
          date: DateTime.tryParse(row['date']?.toString() ?? '') ??
              DateTime.now(),
          status: row['status']?.toString() ?? '',
          className: row['classes'] is Map
              ? (row['classes']['name']?.toString() ?? '')
              : '',
        ),
    ];
  }

  /// Last school summary per date, kept in memory so reopening
  /// the Admin Attendance tab paints instantly while fresh data
  /// loads in the background (stale-while-revalidate).
  static final Map<String, List<ClassDaySummary>> _summaryCache = {};

  /// Cached summary for [date], or null if never loaded.
  static List<ClassDaySummary>? cachedSchoolSummary(DateTime date) =>
      _summaryCache[dateKey(date)];

  /// Whole-school picture for one date: every class with its
  /// strength and Present/Absent/Leave counts (Admin report).
  /// The three queries are independent, so they run in parallel.
  static Future<List<ClassDaySummary>> schoolSummary(DateTime date) async {
    final results = await Future.wait<dynamic>([
      allClasses(),
      _db.from('students').select('class_id'),
      _db
          .from('attendance')
          .select('class_id, status')
          .eq('date', dateKey(date)),
    ]);
    final classes = results[0] as List<ClassInfo>;
    final studentRows = results[1] as List;
    final markRows = results[2] as List;

    final strength = <String, int>{};
    for (final row in studentRows) {
      final classId = row['class_id']?.toString() ?? '';
      strength[classId] = (strength[classId] ?? 0) + 1;
    }

    final counts = <String, Map<String, int>>{};
    for (final row in markRows) {
      final classId = row['class_id']?.toString() ?? '';
      final status = row['status']?.toString() ?? '';
      final bucket = counts.putIfAbsent(classId, () => {});
      bucket[status] = (bucket[status] ?? 0) + 1;
    }

    final summary = [
      for (final cls in classes)
        ClassDaySummary(
          classInfo: cls,
          totalStudents: strength[cls.id] ?? 0,
          present: counts[cls.id]?[kStatusPresent] ?? 0,
          absent: counts[cls.id]?[kStatusAbsent] ?? 0,
          leave: counts[cls.id]?[kStatusLeave] ?? 0,
        ),
    ];
    _summaryCache[dateKey(date)] = summary;
    return summary;
  }

  // ------------------------------------------------------------------
  // Test results (Phase 4)
  // ------------------------------------------------------------------

  /// True once phase4_results.sql has run. A missing table comes
  /// back as a PostgREST/schema error mentioning test_results;
  /// other failures (network etc.) are treated as "ready" so the
  /// screen shows its normal error/empty handling instead of
  /// wrongly asking for the SQL.
  static Future<bool> resultsTableReady() async {
    try {
      await _db.from('test_results').select('id').limit(1);
      return true;
    } catch (e) {
      final message = e.toString().toLowerCase();
      final missing = message.contains('test_results') &&
          (message.contains('does not exist') ||
              message.contains('could not find') ||
              message.contains('pgrst205') ||
              message.contains('42p01') ||
              message.contains('schema cache'));
      return !missing;
    }
  }

  /// Results visible to the caller for one student (RLS keeps a
  /// student's own view to published rows only), newest first.
  static Future<List<TestResult>> studentResults(String studentId) async {
    final rows = await _db
        .from('test_results')
        .select(
          'id, student_id, class_id, subject, test_name, total_marks, '
          'obtained_marks, test_date, published',
        )
        .eq('student_id', studentId)
        .order('test_date', ascending: false);
    return [for (final row in rows) _resultFromRow(row)];
  }

  /// Every test entered for a class, grouped, newest first.
  static Future<List<ClassTest>> classTests(String classId) async {
    final rows = await _db
        .from('test_results')
        .select('subject, test_name, total_marks, test_date, published')
        .eq('class_id', classId)
        .order('test_date', ascending: false);
    final grouped = <String, ClassTest>{};
    for (final row in rows) {
      final subject = row['subject']?.toString() ?? '';
      final testName = row['test_name']?.toString() ?? '';
      final date =
          DateTime.tryParse(row['test_date']?.toString() ?? '') ??
              DateTime.now();
      final key = '$subject|$testName|${dateKey(date)}';
      final existing = grouped[key];
      grouped[key] = ClassTest(
        subject: subject,
        testName: testName,
        totalMarks: (row['total_marks'] as num?)?.toInt() ?? 0,
        testDate: date,
        published: (existing?.published ?? true) &&
            (row['published'] == true),
        entries: (existing?.entries ?? 0) + 1,
      );
    }
    return grouped.values.toList();
  }

  /// Existing obtained marks for one test: studentId -> marks.
  /// Lets the teacher re-open a saved test and edit it.
  static Future<Map<String, int>> marksForTest({
    required String classId,
    required String subject,
    required String testName,
    required DateTime testDate,
  }) async {
    final rows = await _db
        .from('test_results')
        .select('student_id, obtained_marks')
        .eq('class_id', classId)
        .eq('subject', subject)
        .eq('test_name', testName)
        .eq('test_date', dateKey(testDate));
    return {
      for (final row in rows)
        row['student_id'].toString():
            (row['obtained_marks'] as num?)?.toInt() ?? 0,
    };
  }

  /// Saves (insert or update) a whole test's marks for a class.
  static Future<void> saveResults({
    required String classId,
    required String subject,
    required String testName,
    required int totalMarks,
    required DateTime testDate,
    required Map<String, int> obtainedByStudent,
    required bool published,
  }) async {
    final userId = currentUserId;
    if (obtainedByStudent.isEmpty) return;
    await _db.from('test_results').upsert(
      [
        for (final entry in obtainedByStudent.entries)
          {
            'student_id': entry.key,
            'class_id': classId,
            'subject': subject,
            'test_name': testName,
            'total_marks': totalMarks,
            'obtained_marks': entry.value,
            'test_date': dateKey(testDate),
            'published': published,
            'created_by': userId,
          },
      ],
      onConflict: 'student_id,subject,test_name,test_date',
    );
  }

  /// Publishes / unpublishes every row of one test at once.
  static Future<void> setTestPublished({
    required String classId,
    required ClassTest test,
    required bool published,
  }) async {
    await _db
        .from('test_results')
        .update({'published': published})
        .eq('class_id', classId)
        .eq('subject', test.subject)
        .eq('test_name', test.testName)
        .eq('test_date', dateKey(test.testDate));
  }

  static TestResult _resultFromRow(Map<String, dynamic> row) {
    return TestResult(
      id: row['id']?.toString() ?? '',
      studentId: row['student_id']?.toString() ?? '',
      classId: row['class_id']?.toString() ?? '',
      subject: row['subject']?.toString() ?? '',
      testName: row['test_name']?.toString() ?? '',
      totalMarks: (row['total_marks'] as num?)?.toInt() ?? 0,
      obtainedMarks: (row['obtained_marks'] as num?)?.toInt() ?? 0,
      testDate:
          DateTime.tryParse(row['test_date']?.toString() ?? '') ??
              DateTime.now(),
      published: row['published'] == true,
    );
  }
}
