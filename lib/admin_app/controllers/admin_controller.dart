import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Admin data backed by Supabase (Phase 1 tables: profiles, classes,
/// teachers, students, teacher_classes; events/exams come from the
/// Phase 2 tables and simply stay empty until that SQL has run).
///
/// The list item shapes are the same maps the Admin UI was built with;
/// DB-backed rows additionally carry an 'id' key (the profile id) used
/// for updates/deletes.
class AdminController extends GetxController {
  SupabaseClient get _db => Supabase.instance.client;

  final isLoading = false.obs;

  // Class name -> classes.id, needed for assignments and student rows.
  final Map<String, String> _classIds = {};

  // ---------------------------------------------------------------------------
  // Teachers: name, email, subject, assignedClasses (List<String>), id
  // ---------------------------------------------------------------------------
  final teachers = <Map<String, dynamic>>[].obs;

  // ---------------------------------------------------------------------------
  // Students: name, email, roll, className, id
  // ---------------------------------------------------------------------------
  final students = <Map<String, String>>[].obs;

  // ---------------------------------------------------------------------------
  // Classes
  // ---------------------------------------------------------------------------
  final classes = <String>[].obs;

  // ---------------------------------------------------------------------------
  // Events / Exams (Phase 2 tables — empty until that SQL runs)
  // ---------------------------------------------------------------------------
  final events = <Map<String, String>>[].obs;
  final exams = <Map<String, String>>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadAll();
  }

  // ---------------------------------------------------------------------------
  // Loading
  // ---------------------------------------------------------------------------
  Future<void> loadAll() async {
    isLoading.value = true;
    try {
      await _loadClasses();
      await _loadTeachers();
      await _loadStudents();
    } catch (e) {
      _dbError(
        'Admin data load nahi hua. Pehle Supabase mein Phase 1 SQL '
        'chalayen aur internet check karen.',
      );
    } finally {
      isLoading.value = false;
    }
    // Phase 2 data is optional at this stage.
    _loadEventsAndExams();
  }

  Future<void> _loadClasses() async {
    final rows = await _db.from('classes').select('id, name').order('name');
    _classIds.clear();
    final names = <String>[];
    for (final row in rows) {
      final name = row['name'] as String;
      _classIds[name] = row['id'] as String;
      names.add(name);
    }
    // Keep the school order (Nursery, Prep, Class 1..10) instead of the
    // plain alphabetical order returned above.
    names.sort(_classOrder);
    classes.assignAll(names);
  }

  static int _classOrder(String a, String b) {
    int rank(String name) {
      if (name == 'Nursery') return 0;
      if (name == 'Prep') return 1;
      final n = int.tryParse(name.replaceAll(RegExp(r'[^0-9]'), ''));
      return n == null ? 99 : n + 1;
    }

    return rank(a).compareTo(rank(b));
  }

  Future<void> _loadTeachers() async {
    final rows = await _db
        .from('profiles')
        .select(
          'id, full_name, email, teachers(subject), '
          'teacher_classes(classes(name))',
        )
        .eq('role', 'teacher')
        .order('full_name');

    final loaded = <Map<String, dynamic>>[];
    for (final row in rows) {
      final assigned = <String>[];
      final links = row['teacher_classes'];
      if (links is List) {
        for (final link in links) {
          final cls = link is Map ? link['classes'] : null;
          final name = cls is Map ? cls['name'] : null;
          if (name is String) assigned.add(name);
        }
      }
      assigned.sort(_classOrder);

      var subject = '';
      final teacherRow = row['teachers'];
      if (teacherRow is Map) {
        subject = (teacherRow['subject'] ?? '') as String;
      } else if (teacherRow is List && teacherRow.isNotEmpty) {
        subject = (teacherRow.first['subject'] ?? '') as String;
      }

      loaded.add({
        'id': row['id'],
        'name': row['full_name'] ?? '',
        'email': row['email'] ?? '',
        'subject': subject,
        'assignedClasses': assigned,
      });
    }
    teachers.assignAll(loaded);
  }

  Future<void> _loadStudents() async {
    final rows = await _db.from('students').select(
      'profile_id, roll_number, admission_no, classes(name), '
      'profiles(full_name, email)',
    );

    final loaded = <Map<String, String>>[];
    for (final row in rows) {
      final profile = row['profiles'];
      final cls = row['classes'];
      loaded.add({
        'id': row['profile_id']?.toString() ?? '',
        'name': profile is Map ? (profile['full_name'] ?? '') : '',
        'email': profile is Map ? (profile['email'] ?? '') : '',
        'roll': row['roll_number']?.toString() ?? '',
        'className': cls is Map ? (cls['name'] ?? '') : '',
        'admissionNo': row['admission_no']?.toString() ?? '',
      });
    }
    loaded.sort((a, b) => (a['name'] ?? '').compareTo(b['name'] ?? ''));
    students.assignAll(loaded);
  }

  Future<void> _loadEventsAndExams() async {
    try {
      final eventRows = await _db
          .from('events')
          .select('title, event_date, start_time, end_time, location, event_type')
          .order('event_date');
      events.assignAll([
        for (final row in eventRows)
          {
            'title': (row['title'] ?? '') as String,
            'time': _timeRange(row['start_time'], row['end_time']),
            'location': (row['location'] ?? '') as String,
            'type': (row['event_type'] ?? '') as String,
          },
      ]);
    } catch (_) {
      // Phase 2 SQL not run yet — leave empty.
    }

    try {
      final examRows = await _db
          .from('exams')
          .select(
            'subject, exam_date, start_time, end_time, room, exam_type, '
            'classes(name)',
          )
          .order('exam_date');
      exams.assignAll([
        for (final row in examRows)
          {
            'date': _formatDate(row['exam_date']),
            'day': _weekday(row['exam_date']),
            'subject': (row['subject'] ?? '') as String,
            'class': row['classes'] is Map
                ? ((row['classes']['name'] ?? '') as String)
                : '',
            'time': _timeRange(row['start_time'], row['end_time']),
            'room': (row['room'] ?? '') as String,
            'type': (row['exam_type'] ?? '') as String,
          },
      ]);
    } catch (_) {
      // Phase 2 SQL not run yet — leave empty.
    }
  }

  static String _formatDate(dynamic value) {
    if (value == null) return '';
    final d = DateTime.tryParse(value.toString());
    return d == null ? value.toString() : DateFormat('dd MMM yyyy').format(d);
  }

  static String _weekday(dynamic value) {
    if (value == null) return '';
    final d = DateTime.tryParse(value.toString());
    return d == null ? '' : DateFormat('EEEE').format(d);
  }

  static String _timeRange(dynamic start, dynamic end) {
    String fmt(dynamic t) {
      if (t == null) return '';
      final parts = t.toString().split(':');
      if (parts.length < 2) return t.toString();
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

  void _dbError(String message) {
    Get.snackbar(
      'Database',
      message,
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  // ---------------------------------------------------------------------------
  // Getters
  // ---------------------------------------------------------------------------
  int get totalTeachers => teachers.length;

  int get totalStudents => students.length;

  int get totalClasses => classes.length;

  int studentsInClass(String className) {
    return students.where((s) => s['className'] == className).length;
  }

  List<Map<String, dynamic>> teachersForClass(String className) {
    return teachers.where((t) {
      final assigned = t['assignedClasses'];
      return assigned is List && assigned.contains(className);
    }).toList();
  }

  // ---------------------------------------------------------------------------
  // Teacher CRUD
  //
  // A teacher's login is created by signing up with the Teacher role
  // (creating logins for other people from inside the app needs an
  // Edge Function — planned later). "Add Teacher" therefore links an
  // existing signed-up teacher account by email.
  // ---------------------------------------------------------------------------
  Future<void> addTeacher(Map<String, dynamic> teacher) async {
    final email = (teacher['email'] ?? '').toString().trim();
    try {
      final profile = await _db
          .from('profiles')
          .select('id, full_name')
          .eq('email', email)
          .eq('role', 'teacher')
          .maybeSingle();
      if (profile == null) {
        _dbError(
          'Is email ka teacher account nahi mila. Pehle is email se '
          'Teacher role ke saath signup karwayen, phir yahan add karen.',
        );
        return;
      }
      final id = profile['id'] as String;
      await _db.from('teachers').upsert(
        {'profile_id': id, 'subject': (teacher['subject'] ?? '').toString()},
        onConflict: 'profile_id',
      );
      teachers.add({
        'id': id,
        'name': (teacher['name'] ?? profile['full_name'] ?? '').toString(),
        'email': email,
        'subject': (teacher['subject'] ?? '').toString(),
        'assignedClasses': <String>[],
      });
    } catch (e) {
      _dbError('Teacher add nahi hua. Dobara koshish karen.');
    }
  }

  Future<void> updateTeacher(
    Map<String, dynamic> oldTeacher,
    Map<String, dynamic> newTeacher,
  ) async {
    final index = teachers.indexOf(oldTeacher);
    if (index == -1) return;
    final id = oldTeacher['id']?.toString();
    newTeacher['id'] = oldTeacher['id'];
    newTeacher['assignedClasses'] ??= oldTeacher['assignedClasses'];
    // Email belongs to the login account and is not changed here.
    newTeacher['email'] = oldTeacher['email'];
    try {
      if (id != null && id.isNotEmpty) {
        await _db
            .from('profiles')
            .update({'full_name': (newTeacher['name'] ?? '').toString()})
            .eq('id', id);
        await _db.from('teachers').upsert(
          {'profile_id': id, 'subject': (newTeacher['subject'] ?? '').toString()},
          onConflict: 'profile_id',
        );
      }
      teachers[index] = newTeacher;
      teachers.refresh();
    } catch (e) {
      _dbError('Teacher update nahi hua. Dobara koshish karen.');
    }
  }

  Future<void> deleteTeacher(Map<String, dynamic> teacher) async {
    final id = teacher['id']?.toString();
    try {
      if (id != null && id.isNotEmpty) {
        // Deleting the profile cascades to teachers + teacher_classes.
        // The login account itself remains in Supabase Auth.
        await _db.from('profiles').delete().eq('id', id);
      }
      teachers.remove(teacher);
    } catch (e) {
      _dbError('Teacher delete nahi hua. Dobara koshish karen.');
    }
  }

  // ---------------------------------------------------------------------------
  // Student CRUD (admitStudent is the admission entry point)
  //
  // Like teachers, a student's login comes from signing up with the
  // Student role; admission links that account by email and sets the
  // class + roll number.
  // ---------------------------------------------------------------------------
  Future<void> admitStudent(Map<String, String> student) async {
    final email = (student['email'] ?? '').trim();
    try {
      final profile = await _db
          .from('profiles')
          .select('id, full_name')
          .eq('email', email)
          .eq('role', 'student')
          .maybeSingle();
      if (profile == null) {
        _dbError(
          'Is email ka student account nahi mila. Pehle is email se '
          'Student role ke saath signup karwayen, phir admission karen.',
        );
        return;
      }
      final id = profile['id'] as String;
      await _db.from('students').upsert(
        {
          'profile_id': id,
          'class_id': _classIds[student['className']],
          'roll_number': student['roll'] ?? '',
          'admission_no': (student['admissionNo'] ?? '').isEmpty
              ? null
              : student['admissionNo'],
        },
        onConflict: 'profile_id',
      );
      students.add({
        'id': id,
        'name': student['name'] ?? (profile['full_name'] ?? ''),
        'email': email,
        'roll': student['roll'] ?? '',
        'className': student['className'] ?? '',
        'admissionNo': student['admissionNo'] ?? '',
      });
    } catch (e) {
      _dbError('Student admit nahi hua. Dobara koshish karen.');
    }
  }

  Future<void> updateStudent(
    Map<String, String> oldStudent,
    Map<String, String> newStudent,
  ) async {
    final index = students.indexOf(oldStudent);
    if (index == -1) return;
    final id = oldStudent['id'] ?? '';
    newStudent['id'] = id;
    newStudent['email'] = oldStudent['email'] ?? '';
    newStudent['admissionNo'] =
        newStudent['admissionNo'] ?? oldStudent['admissionNo'] ?? '';
    try {
      if (id.isNotEmpty) {
        await _db
            .from('profiles')
            .update({'full_name': newStudent['name'] ?? ''})
            .eq('id', id);
        await _db.from('students').upsert(
          {
            'profile_id': id,
            'class_id': _classIds[newStudent['className']],
            'roll_number': newStudent['roll'] ?? '',
            'admission_no': (newStudent['admissionNo'] ?? '').isEmpty
                ? null
                : newStudent['admissionNo'],
          },
          onConflict: 'profile_id',
        );
      }
      students[index] = newStudent;
      students.refresh();
    } catch (e) {
      _dbError('Student update nahi hua. Dobara koshish karen.');
    }
  }

  Future<void> deleteStudent(Map<String, String> student) async {
    final id = student['id'] ?? '';
    try {
      if (id.isNotEmpty) {
        // Cascades to the students row. The login account itself
        // remains in Supabase Auth.
        await _db.from('profiles').delete().eq('id', id);
      }
      students.remove(student);
    } catch (e) {
      _dbError('Student delete nahi hua. Dobara koshish karen.');
    }
  }

  // ---------------------------------------------------------------------------
  // Class CRUD
  // ---------------------------------------------------------------------------
  Future<void> addClass(String className) async {
    final name = className.trim();
    if (name.isEmpty || classes.contains(name)) return;
    try {
      final row = await _db
          .from('classes')
          .insert({'name': name})
          .select('id')
          .single();
      _classIds[name] = row['id'] as String;
      classes.add(name);
      classes.sort(_classOrder);
    } catch (e) {
      _dbError('Class add nahi hui. Shayad ye naam pehle se maujood hai.');
    }
  }

  Future<void> deleteClass(String className) async {
    final id = _classIds[className];
    try {
      if (id != null) {
        await _db.from('classes').delete().eq('id', id);
        _classIds.remove(className);
      }
      classes.remove(className);
    } catch (e) {
      _dbError('Class delete nahi hui. Dobara koshish karen.');
    }
  }

  // ---------------------------------------------------------------------------
  // Class assignment
  // ---------------------------------------------------------------------------
  Future<void> assignClassToTeacher(
    Map<String, dynamic> teacher,
    String className,
  ) async {
    final teacherId = teacher['id']?.toString();
    final classId = _classIds[className];
    if (teacherId == null || teacherId.isEmpty || classId == null) {
      _dbError('Assignment save nahi hui — data pehle load hone den.');
      return;
    }
    try {
      await _db.from('teacher_classes').insert({
        'teacher_id': teacherId,
        'class_id': classId,
      });
      final assigned = teacher['assignedClasses'];
      if (assigned is List && !assigned.contains(className)) {
        assigned.add(className);
        teachers.refresh();
      }
    } catch (e) {
      _dbError('Class assign nahi hui. Dobara koshish karen.');
    }
  }

  Future<void> removeClassFromTeacher(
    Map<String, dynamic> teacher,
    String className,
  ) async {
    final teacherId = teacher['id']?.toString();
    final classId = _classIds[className];
    try {
      if (teacherId != null && teacherId.isNotEmpty && classId != null) {
        await _db
            .from('teacher_classes')
            .delete()
            .eq('teacher_id', teacherId)
            .eq('class_id', classId);
      }
      final assigned = teacher['assignedClasses'];
      if (assigned is List) {
        assigned.remove(className);
        teachers.refresh();
      }
    } catch (e) {
      _dbError('Class remove nahi hui. Dobara koshish karen.');
    }
  }
}
