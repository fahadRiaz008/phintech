import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'attendance_data.dart';
import 'notifications_data.dart';

/// Shared data layer for the Phase 2 teaching screens (homework,
/// timetable, date sheet, calendar), used by Teacher and Student.
/// All reads/writes go to the real Supabase tables from
/// supabase/phase2_teaching.sql — no dummy data; RLS scopes every
/// query to the teacher's assigned classes / the student's own
/// class, and the queries below filter explicitly as well.

const List<String> kSubjects = [
  'English',
  'Mathematics',
  'Science',
  'Urdu',
  'Computer',
  'Islamiyat',
  'Physics',
  'Chemistry',
  'Biology',
  'Social Studies',
  'Art',
  'Physical Education',
];

const List<String> kWeekDays = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
];

/// '08:00:00' / '08:00' -> '08:00 AM'. Empty stays empty.
String prettyTime(String? raw) {
  final t = (raw ?? '').trim();
  if (t.isEmpty) return '';
  final parts = t.split(':');
  if (parts.length < 2) return t;
  final dt = DateTime(
    2000,
    1,
    1,
    int.tryParse(parts[0]) ?? 0,
    int.tryParse(parts[1]) ?? 0,
  );
  return DateFormat('hh:mm a').format(dt);
}

/// '08:00 AM' -> '08:00' (Postgres time). Null when unparseable.
String? dbTime(String pretty) {
  final t = pretty.trim();
  if (t.isEmpty) return null;
  try {
    final dt = DateFormat('hh:mm a').parse(t);
    return DateFormat('HH:mm').format(dt);
  } catch (_) {
    // Already HH:mm?
    final parts = t.split(':');
    if (parts.length >= 2 &&
        int.tryParse(parts[0]) != null &&
        int.tryParse(parts[1]) != null) {
      return '${parts[0].padLeft(2, '0')}:${parts[1].padLeft(2, '0')}';
    }
    return null;
  }
}

String timeRange(String? start, String? end) {
  final s = prettyTime(start);
  final e = prettyTime(end);
  if (s.isEmpty && e.isEmpty) return 'All Day';
  if (e.isEmpty) return s;
  if (s.isEmpty) return e;
  return '$s - $e';
}

class HomeworkItem {
  final String id;
  final String classId;
  final String className;
  final String subject;
  final String title;
  final String description;
  final DateTime? dueDate;

  /// When the teacher gave this homework (row `created_at`, local
  /// time). Student homework is grouped by this date.
  final DateTime? createdAt;

  const HomeworkItem({
    this.id = '',
    this.classId = '',
    this.className = '',
    required this.subject,
    required this.title,
    this.description = '',
    this.dueDate,
    this.createdAt,
  });

  factory HomeworkItem.fromRow(Map<String, dynamic> row) {
    final cls = row['classes'];
    return HomeworkItem(
      id: row['id']?.toString() ?? '',
      classId: row['class_id']?.toString() ?? '',
      className: cls is Map ? (cls['name']?.toString() ?? '') : '',
      subject: row['subject']?.toString() ?? '',
      title: row['title']?.toString() ?? '',
      description: row['description']?.toString() ?? '',
      dueDate: DateTime.tryParse(row['due_date']?.toString() ?? ''),
      createdAt: DateTime.tryParse(
        row['created_at']?.toString() ?? '',
      )?.toLocal(),
    );
  }

  Map<String, dynamic> toDisplayMap() => {
    'id': id,
    'classId': classId,
    'className': className,
    'subject': subject,
    'title': title,
    'description': description,
    'dueDate': dueDate == null
        ? ''
        : DateFormat('dd MMM yyyy').format(dueDate!),
    'dueRaw': dueDate == null ? '' : dateKey(dueDate!),
    'givenDate': createdAt == null
        ? ''
        : DateFormat('dd MMM yyyy').format(createdAt!),
    'givenRaw': createdAt == null ? '' : dateKey(createdAt!),
  };
}

class TimetableEntry {
  final String id;
  final String classId;
  final String className;
  final int dayOfWeek; // 1 = Monday .. 5 = Friday
  final int periodNo;
  final String startTime; // HH:mm
  final String endTime; // HH:mm
  final String subject;
  final String room;

  /// Teacher taking this period (set by the Admin; timetable
  /// management is Admin-only). Empty when unassigned.
  final String teacherId;
  final String teacherName;

  const TimetableEntry({
    this.id = '',
    this.classId = '',
    this.className = '',
    required this.dayOfWeek,
    required this.periodNo,
    required this.startTime,
    required this.endTime,
    required this.subject,
    this.room = '',
    this.teacherId = '',
    this.teacherName = '',
  });

  factory TimetableEntry.fromRow(Map<String, dynamic> row) {
    final cls = row['classes'];
    String hhmm(dynamic t) {
      final s = t?.toString() ?? '';
      return s.length >= 5 ? s.substring(0, 5) : s;
    }

    return TimetableEntry(
      id: row['id']?.toString() ?? '',
      classId: row['class_id']?.toString() ?? '',
      className: cls is Map ? (cls['name']?.toString() ?? '') : '',
      dayOfWeek: (row['day_of_week'] as num?)?.toInt() ?? 1,
      periodNo: (row['period_no'] as num?)?.toInt() ?? 1,
      startTime: hhmm(row['start_time']),
      endTime: hhmm(row['end_time']),
      subject: row['subject']?.toString() ?? '',
      room: row['room']?.toString() ?? '',
      teacherId: row['teacher_id']?.toString() ?? '',
      // Blank only when no teacher is assigned; an assigned
      // teacher whose profile could not be read shows 'Teacher'
      // instead of a blank name (phase11 fixes the read itself).
      teacherName: () {
        final n = row['profiles'] is Map
            ? ((row['profiles'] as Map)['full_name']?.toString() ?? '')
                .trim()
            : '';
        if (n.isNotEmpty) return n;
        return (row['teacher_id']?.toString() ?? '').isEmpty
            ? ''
            : 'Teacher';
      }(),
    );
  }

  Map<String, String> toDisplayMap() => {
    'id': id,
    'classId': classId,
    'class': className,
    'day': '$dayOfWeek',
    'period': '$periodNo',
    'startTime': startTime,
    'endTime': endTime,
    'time': timeRange(startTime, endTime),
    'subject': subject,
    'room': room,
    'teacherId': teacherId,
    'teacher': teacherName,
  };
}

/// A teacher the Admin can assign to a timetable period.
class TeacherInfo {
  final String id;
  final String name;
  const TeacherInfo({required this.id, required this.name});
}

/// The existing period clashing with [candidate] — same class,
/// day and period number, and not the candidate itself when
/// editing. Null when the slot is free. Pure, unit-tested.
TimetableEntry? findTimetableConflict(
  List<TimetableEntry> entries,
  TimetableEntry candidate,
) {
  for (final entry in entries) {
    if (entry.id == candidate.id && candidate.id.isNotEmpty) continue;
    if (entry.classId == candidate.classId &&
        entry.dayOfWeek == candidate.dayOfWeek &&
        entry.periodNo == candidate.periodNo) {
      return entry;
    }
  }
  return null;
}

/// dayOfWeek -> entries sorted by period. Pure, unit-tested.
Map<int, List<TimetableEntry>> groupTimetableByDay(
  List<TimetableEntry> entries,
) {
  final grouped = <int, List<TimetableEntry>>{};
  for (final entry in entries) {
    (grouped[entry.dayOfWeek] ??= []).add(entry);
  }
  for (final list in grouped.values) {
    list.sort((a, b) => a.periodNo.compareTo(b.periodNo));
  }
  return grouped;
}

class ExamItem {
  final String id;
  final String classId;
  final String className;
  final String subject;
  final DateTime examDate;
  final String startTime; // HH:mm
  final String endTime; // HH:mm
  final String room;
  final String examType; // Written / Practical

  const ExamItem({
    this.id = '',
    this.classId = '',
    this.className = '',
    required this.subject,
    required this.examDate,
    required this.startTime,
    required this.endTime,
    this.room = '',
    this.examType = 'Written',
  });

  factory ExamItem.fromRow(Map<String, dynamic> row) {
    final cls = row['classes'];
    String hhmm(dynamic t) {
      final s = t?.toString() ?? '';
      return s.length >= 5 ? s.substring(0, 5) : s;
    }

    return ExamItem(
      id: row['id']?.toString() ?? '',
      classId: row['class_id']?.toString() ?? '',
      className: cls is Map ? (cls['name']?.toString() ?? '') : '',
      subject: row['subject']?.toString() ?? '',
      examDate:
          DateTime.tryParse(row['exam_date']?.toString() ?? '') ??
          DateTime.now(),
      startTime: hhmm(row['start_time']),
      endTime: hhmm(row['end_time']),
      room: row['room']?.toString() ?? '',
      examType: row['exam_type']?.toString() ?? 'Written',
    );
  }

  Map<String, String> toDisplayMap() => {
    'id': id,
    'classId': classId,
    'class': className,
    'subject': subject,
    'date': DateFormat('dd MMM yyyy').format(examDate),
    'dateRaw': dateKey(examDate),
    'day': DateFormat('EEEE').format(examDate),
    'startTime': startTime,
    'endTime': endTime,
    'time': timeRange(startTime, endTime),
    'room': room,
    'type': examType,
  };
}

class SchoolEvent {
  final String id;
  final String title;
  final DateTime date;
  final String startTime; // HH:mm, '' = all day
  final String endTime;
  final String location;
  final String type; // Meeting / Holiday / Exam / Other
  final String? classId; // null = whole school
  final String className;
  final String createdBy;

  /// True when this row came from the exams table (read-only here;
  /// exams are edited from the Date Sheet screen).
  final bool isExam;

  const SchoolEvent({
    this.id = '',
    required this.title,
    required this.date,
    this.startTime = '',
    this.endTime = '',
    this.location = '',
    this.type = 'Other',
    this.classId,
    this.className = '',
    this.createdBy = '',
    this.isExam = false,
  });

  factory SchoolEvent.fromRow(Map<String, dynamic> row) {
    final cls = row['classes'];
    String hhmm(dynamic t) {
      final s = t?.toString() ?? '';
      return s.length >= 5 ? s.substring(0, 5) : s;
    }

    return SchoolEvent(
      id: row['id']?.toString() ?? '',
      title: row['title']?.toString() ?? '',
      date:
          DateTime.tryParse(row['event_date']?.toString() ?? '') ??
          DateTime.now(),
      startTime: hhmm(row['start_time']),
      endTime: hhmm(row['end_time']),
      location: row['location']?.toString() ?? '',
      type: row['event_type']?.toString() ?? 'Other',
      classId: row['class_id']?.toString(),
      className: cls is Map ? (cls['name']?.toString() ?? '') : '',
      createdBy: row['created_by']?.toString() ?? '',
    );
  }

  factory SchoolEvent.fromExam(ExamItem exam) => SchoolEvent(
    id: exam.id,
    title: '${exam.subject} Exam',
    date: exam.examDate,
    startTime: exam.startTime,
    endTime: exam.endTime,
    location: exam.room,
    type: 'Exam',
    classId: exam.classId.isEmpty ? null : exam.classId,
    className: exam.className,
    isExam: true,
  );

  Map<String, String> toDisplayMap() => {
    'id': id,
    'title': title,
    'date': dateKey(date),
    'time': timeRange(startTime, endTime),
    'startTime': startTime,
    'endTime': endTime,
    'location': location,
    'type': type,
    'classId': classId ?? '',
    'class': className,
    'createdBy': createdBy,
    'kind': isExam ? 'exam' : 'event',
  };
}

/// 'yyyy-MM-dd' -> events that day, all-day first then by start.
Map<String, List<SchoolEvent>> groupEventsByDate(List<SchoolEvent> events) {
  final grouped = <String, List<SchoolEvent>>{};
  for (final event in events) {
    (grouped[dateKey(event.date)] ??= []).add(event);
  }
  for (final list in grouped.values) {
    list.sort((a, b) => a.startTime.compareTo(b.startTime));
  }
  return grouped;
}

class TeachingData {
  TeachingData._();

  static SupabaseClient get _db => Supabase.instance.client;
  static String? get currentUserId => _db.auth.currentUser?.id;

  /// The signed-in student's own class, or null when not admitted
  /// into a class yet.
  static Future<ClassInfo?> myClass() async {
    final userId = currentUserId;
    if (userId == null) return null;
    final me = await _db
        .from('students')
        .select('class_id, classes(id, name)')
        .eq('profile_id', userId)
        .maybeSingle();
    final cls = me?['classes'];
    if (cls is Map && cls['id'] != null) {
      return ClassInfo(
        id: cls['id'].toString(),
        name: cls['name']?.toString() ?? '',
      );
    }
    final classId = me?['class_id']?.toString();
    if (classId == null || classId.isEmpty) return null;
    return ClassInfo(id: classId, name: '');
  }

  // ------------------------------------------------------------------
  // Homework
  // ------------------------------------------------------------------

  static const _homeworkSelect =
      'id, class_id, subject, title, description, due_date, '
      'created_at, classes(name)';

  /// Homework for the given classes (teacher's assigned set),
  /// due soonest first, newest first within a day.
  static Future<List<HomeworkItem>> homeworkForClasses(
    List<String> classIds,
  ) async {
    if (classIds.isEmpty) return const [];
    final rows = await _db
        .from('homework')
        .select(_homeworkSelect)
        .inFilter('class_id', classIds)
        .order('due_date', ascending: true, nullsFirst: false)
        .order('created_at', ascending: false);
    return [for (final row in rows) HomeworkItem.fromRow(row)];
  }

  static Future<List<HomeworkItem>> homeworkForClass(String classId) =>
      homeworkForClasses([classId]);

  /// Insert (id empty) or update one homework row. Returns the
  /// saved row as stored.
  static Future<HomeworkItem> saveHomework(HomeworkItem item) async {
    final userId = currentUserId;
    final payload = {
      'class_id': item.classId,
      'teacher_id': userId,
      'subject': item.subject,
      'title': item.title,
      'description': item.description,
      'due_date': item.dueDate == null ? null : dateKey(item.dueDate!),
    };
    if (item.id.isEmpty) {
      final row = await _db
          .from('homework')
          .insert(payload)
          .select(_homeworkSelect)
          .single();
      final saved = HomeworkItem.fromRow(row);
      // Best-effort: tell the class (never blocks the save).
      await NotificationsService.instance.notifyClass(
        classId: saved.classId,
        title: 'New Homework',
        body:
            '${saved.subject}: ${saved.title}'
            '${saved.dueDate == null ? '' : ' (due ${dateKey(saved.dueDate!)})'}',
        type: 'homework',
        relatedId: saved.id,
      );
      return saved;
    }
    final row = await _db
        .from('homework')
        .update(payload)
        .eq('id', item.id)
        .select(_homeworkSelect)
        .single();
    return HomeworkItem.fromRow(row);
  }

  static Future<void> deleteHomework(String id) async {
    await _db.from('homework').delete().eq('id', id);
  }

  // ------------------------------------------------------------------
  // Timetable
  // ------------------------------------------------------------------

  static const _timetableSelect =
      'id, class_id, day_of_week, period_no, start_time, end_time, '
      'subject, room, teacher_id, classes(name)';

  static Future<List<TimetableEntry>> timetableForClasses(
    List<String> classIds,
  ) async {
    if (classIds.isEmpty) return const [];
    final rows = await _db
        .from('timetable_entries')
        .select(_timetableSelect)
        .inFilter('class_id', classIds)
        .order('day_of_week')
        .order('period_no');
    return [for (final row in rows) TimetableEntry.fromRow(row)];
  }

  static Future<TimetableEntry> saveTimetableEntry(TimetableEntry entry) async {
    final payload = {
      'class_id': entry.classId,
      'day_of_week': entry.dayOfWeek,
      'period_no': entry.periodNo,
      'start_time': entry.startTime,
      'end_time': entry.endTime,
      'subject': entry.subject,
      'room': entry.room,
      // Admin-only management: the period's teacher is whoever
      // the Admin picked in the form (null = unassigned).
      'teacher_id': entry.teacherId.isEmpty ? null : entry.teacherId,
    };
    if (entry.id.isEmpty) {
      final row = await _db
          .from('timetable_entries')
          .insert(payload)
          .select(_timetableSelect)
          .single();
      return TimetableEntry.fromRow(row);
    }
    final row = await _db
        .from('timetable_entries')
        .update(payload)
        .eq('id', entry.id)
        .select(_timetableSelect)
        .single();
    return TimetableEntry.fromRow(row);
  }

  static Future<void> deleteTimetableEntry(String id) async {
    await _db.from('timetable_entries').delete().eq('id', id);
  }

  /// Every teacher account, name order — for the Admin timetable
  /// form's optional teacher dropdown.
  static Future<List<TeacherInfo>> allTeachers() async {
    final rows = await _db
        .from('profiles')
        .select('id, full_name')
        .eq('role', 'teacher')
        .order('full_name');
    return [
      for (final row in rows)
        TeacherInfo(
          id: row['id']?.toString() ?? '',
          name: (row['full_name']?.toString() ?? '').trim().isEmpty
              ? 'Teacher'
              : row['full_name'].toString().trim(),
        ),
    ];
  }

  // ------------------------------------------------------------------
  // Exams (date sheet)
  // ------------------------------------------------------------------

  static const _examSelect =
      'id, class_id, subject, exam_date, start_time, end_time, '
      'room, exam_type, classes(name)';

  static Future<List<ExamItem>> examsForClasses(List<String> classIds) async {
    if (classIds.isEmpty) return const [];
    final rows = await _db
        .from('exams')
        .select(_examSelect)
        .inFilter('class_id', classIds)
        .order('exam_date')
        .order('start_time');
    return [for (final row in rows) ExamItem.fromRow(row)];
  }

  static Future<ExamItem> saveExam(ExamItem exam) async {
    final payload = {
      'class_id': exam.classId,
      'subject': exam.subject,
      'exam_date': dateKey(exam.examDate),
      'start_time': exam.startTime,
      'end_time': exam.endTime,
      'room': exam.room,
      'exam_type': exam.examType,
      'created_by': currentUserId,
    };
    if (exam.id.isEmpty) {
      final row = await _db
          .from('exams')
          .insert(payload)
          .select(_examSelect)
          .single();
      return ExamItem.fromRow(row);
    }
    final row = await _db
        .from('exams')
        .update(payload)
        .eq('id', exam.id)
        .select(_examSelect)
        .single();
    return ExamItem.fromRow(row);
  }

  static Future<void> deleteExam(String id) async {
    await _db.from('exams').delete().eq('id', id);
  }

  // ------------------------------------------------------------------
  // Events (calendar)
  // ------------------------------------------------------------------

  static const _eventSelect =
      'id, title, event_date, start_time, end_time, location, '
      'event_type, class_id, created_by, classes(name)';

  /// Events visible to the caller (RLS: school-wide + assigned /
  /// own class), merged with exams for [examClassIds] so the
  /// calendar shows the full picture in one place.
  static Future<List<SchoolEvent>> calendarItems({
    required List<String> examClassIds,
  }) async {
    final results = await Future.wait<dynamic>([
      _db.from('events').select(_eventSelect).order('event_date'),
      examsForClasses(examClassIds),
    ]);
    final eventRows = results[0] as List;
    final exams = results[1] as List<ExamItem>;
    return [
      for (final row in eventRows)
        SchoolEvent.fromRow(Map<String, dynamic>.from(row as Map)),
      for (final exam in exams) SchoolEvent.fromExam(exam),
    ];
  }

  static Future<SchoolEvent> saveEvent(SchoolEvent event) async {
    final payload = {
      'title': event.title,
      'event_date': dateKey(event.date),
      'start_time': event.startTime.isEmpty ? null : event.startTime,
      'end_time': event.endTime.isEmpty ? null : event.endTime,
      'location': event.location,
      'event_type': event.type,
      'class_id': event.classId,
      'created_by': currentUserId,
    };
    if (event.id.isEmpty) {
      final row = await _db
          .from('events')
          .insert(payload)
          .select(_eventSelect)
          .single();
      final saved = SchoolEvent.fromRow(row);
      await _notifyEvent(saved);
      return saved;
    }
    // created_by stays the original creator on edit (RLS update
    // policy is admin-or-creator).
    payload.remove('created_by');
    final row = await _db
        .from('events')
        .update(payload)
        .eq('id', event.id)
        .select(_eventSelect)
        .single();
    return SchoolEvent.fromRow(row);
  }

  static Future<void> deleteEvent(String id) async {
    await _db.from('events').delete().eq('id', id);
  }
}

/// Best-effort event notification: class events go to that class;
/// whole-school events go to everyone (admin) or, for a teacher,
/// to each of their assigned classes. Never throws.
Future<void> _notifyEvent(SchoolEvent event) async {
  final service = NotificationsService.instance;
  final body =
      '${event.title} on ${dateKey(event.date)}'
      '${event.location.isEmpty ? '' : ' at ${event.location}'}';
  try {
    if (event.classId != null && event.classId!.isNotEmpty) {
      await service.notifyClass(
        classId: event.classId!,
        title: 'New Event',
        body: body,
        type: 'event',
        relatedId: event.id,
      );
      return;
    }
    await service.notifySchool(
      title: 'New Event',
      body: body,
      type: 'event',
      relatedId: event.id,
    );
    // notify_school is admin-only; a teacher's whole-school event
    // still reaches their own classes.
    final userId = TeachingData.currentUserId;
    if (userId == null) return;
    final rows = await Supabase.instance.client
        .from('teacher_classes')
        .select('class_id')
        .eq('teacher_id', userId);
    for (final row in rows) {
      final classId = (row as Map)['class_id']?.toString() ?? '';
      if (classId.isEmpty) continue;
      await service.notifyClass(
        classId: classId,
        title: 'New Event',
        body: body,
        type: 'event',
        relatedId: event.id,
      );
    }
  } catch (_) {
    // Notifications are best-effort only.
  }
}
