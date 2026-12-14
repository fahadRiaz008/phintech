import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:phintech/widgets/notifications_data.dart';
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

  // Events & Exams load state, so the tab can show a spinner /
  // a friendly error with Retry instead of a silent empty list.
  final eventsExamsLoading = false.obs;
  final eventsExamsError = ''.obs;

  // ---------------------------------------------------------------------------
  // Fees (Phase 3 tables — empty until that SQL runs). The admin
  // generates vouchers; each student sees their own bill.
  // ---------------------------------------------------------------------------
  final feeVouchers = <Map<String, dynamic>>[].obs;

  // True once fee_vouchers has loaded successfully (SQL has run).
  final feesTableReady = false.obs;

  // Class-wise fee structure (Phase 3b): class name ->
  // {tuition, exam, lab}. Empty until that SQL runs.
  final feeStructures = <String, Map<String, int>>{}.obs;
  final feeStructuresReady = false.obs;

  RealtimeChannel? _profilesChannel;

  @override
  void onInit() {
    super.onInit();
    loadAll();
    _watchProfiles();
  }

  @override
  void onClose() {
    if (_profilesChannel != null) {
      _db.removeChannel(_profilesChannel!);
    }
    super.onClose();
  }

  // Realtime: when a teacher or student changes their own profile
  // (e.g. sets a profile photo), reload the lists so the admin sees
  // it live. Needs public.profiles in the supabase_realtime
  // publication; if that is not enabled this simply never fires and
  // the manage screens still refresh on open / pull-to-refresh.
  void _watchProfiles() {
    try {
      _profilesChannel = _db.channel('admin-profiles-watch');
      _profilesChannel!
          .onPostgresChanges(
            event: PostgresChangeEvent.all,
            schema: 'public',
            table: 'profiles',
            callback: (_) => refreshLists(),
          )
          .subscribe();
    } catch (_) {
      // Realtime is a bonus; ignore if unavailable.
    }
  }

  // Reloads just the teacher/student lists (fresh data + photos).
  Future<void> refreshLists() async {
    try {
      await _loadTeachers();
      await _loadStudents();
    } catch (_) {}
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
        'Admin data could not be loaded. Please run the Phase 1 SQL in '
        'Supabase first and check your internet connection.',
      );
    } finally {
      isLoading.value = false;
    }
    // Phase 2 data (events/exams) loads alongside; the Events &
    // Exams tab also reloads on open, so it never shows stale
    // or silently-failed data.
    loadEventsAndExams();
    // Phase 3 fees are optional too.
    loadFeeVouchers();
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
          'id, full_name, email, avatar_url, '
          'teachers(subject, phone, qualification, experience_years, '
          'gender, address, joining_date), '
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

      var details = <String, dynamic>{};
      final teacherRow = row['teachers'];
      if (teacherRow is Map) {
        details = teacherRow.map((k, v) => MapEntry(k.toString(), v));
      } else if (teacherRow is List && teacherRow.isNotEmpty) {
        details = (teacherRow.first as Map)
            .map((k, v) => MapEntry(k.toString(), v));
      }

      loaded.add({
        'id': row['id'],
        'name': row['full_name'] ?? '',
        'email': row['email'] ?? '',
        'avatarUrl': row['avatar_url']?.toString() ?? '',
        'subject': details['subject']?.toString() ?? '',
        'phone': details['phone']?.toString() ?? '',
        'qualification': details['qualification']?.toString() ?? '',
        'experience': details['experience_years']?.toString() ?? '',
        'gender': details['gender']?.toString() ?? '',
        'address': details['address']?.toString() ?? '',
        'joiningDate': details['joining_date']?.toString() ?? '',
        'assignedClasses': assigned,
      });
    }
    teachers.assignAll(loaded);
  }

  Future<void> _loadStudents() async {
    final rows = await _db.from('students').select(
      'profile_id, roll_number, admission_no, father_name, guardian_phone, '
      'address, date_of_birth, gender, classes(name), '
      'profiles(full_name, email, avatar_url)',
    );

    final loaded = <Map<String, String>>[];
    for (final row in rows) {
      final profile = row['profiles'];
      final cls = row['classes'];
      loaded.add({
        'id': row['profile_id']?.toString() ?? '',
        'name': profile is Map ? (profile['full_name'] ?? '') : '',
        'email': profile is Map ? (profile['email'] ?? '') : '',
        'avatarUrl':
            profile is Map ? (profile['avatar_url']?.toString() ?? '') : '',
        'roll': row['roll_number']?.toString() ?? '',
        'className': cls is Map ? (cls['name'] ?? '') : '',
        'admissionNo': row['admission_no']?.toString() ?? '',
        'fatherName': row['father_name']?.toString() ?? '',
        'guardianPhone': row['guardian_phone']?.toString() ?? '',
        'address': row['address']?.toString() ?? '',
        'dob': row['date_of_birth']?.toString() ?? '',
        'gender': row['gender']?.toString() ?? '',
      });
    }
    loaded.sort((a, b) => (a['name'] ?? '').compareTo(b['name'] ?? ''));
    students.assignAll(loaded);
  }

  /// Loads events + exams in parallel. Safe to call on every
  /// open of the Events & Exams tab: failures land in
  /// [eventsExamsError] for the UI instead of being swallowed
  /// (previously a failed one-time load at login left the tab
  /// empty forever with no error and no way to retry).
  Future<void> loadEventsAndExams() async {
    eventsExamsLoading.value = true;
    try {
      final results = await Future.wait<dynamic>([
        _db
            .from('events')
            .select(
              'id, title, event_date, start_time, end_time, location, '
              'event_type, classes(name)',
            )
            .order('event_date'),
        _db
            .from('exams')
            .select(
              'id, subject, exam_date, start_time, end_time, room, '
              'exam_type, classes(name)',
            )
            .order('exam_date'),
      ]);
      events.assignAll([
        for (final row in results[0] as List)
          eventDisplay(Map<String, dynamic>.from(row as Map)),
      ]);
      exams.assignAll([
        for (final row in results[1] as List)
          examDisplay(Map<String, dynamic>.from(row as Map)),
      ]);
      eventsExamsError.value = '';
    } catch (e) {
      eventsExamsError.value = _eventsExamsErrorMessage(e);
    } finally {
      eventsExamsLoading.value = false;
    }
  }

  static String _eventsExamsErrorMessage(Object e) {
    final text = e.toString().toLowerCase();
    if (text.contains('42p01') ||
        text.contains('pgrst205') ||
        text.contains('does not exist') ||
        text.contains('could not find the table')) {
      return 'Events & Exams tables are not set up yet. Please run '
          'supabase/phase2_teaching.sql in the Supabase SQL Editor, '
          'then tap Retry.';
    }
    return 'Events & Exams could not be loaded. Please check your '
        'internet connection and tap Retry.';
  }

  // Display maps keep the keys the UI was built with, plus the raw
  // values ('id', 'dateRaw', 'startRaw', 'endRaw', 'className') the
  // edit forms need.
  static Map<String, String> eventDisplay(Map<String, dynamic> row) {
    final cls = row['classes'];
    return {
      'id': row['id']?.toString() ?? '',
      'title': row['title']?.toString() ?? '',
      'date': _formatDate(row['event_date']),
      'dateRaw': row['event_date']?.toString() ?? '',
      'time': _timeRange(row['start_time'], row['end_time']),
      'startRaw': row['start_time']?.toString() ?? '',
      'endRaw': row['end_time']?.toString() ?? '',
      'location': row['location']?.toString() ?? '',
      'type': row['event_type']?.toString() ?? '',
      'className': cls is Map ? (cls['name']?.toString() ?? '') : '',
    };
  }

  static Map<String, String> examDisplay(Map<String, dynamic> row) {
    final cls = row['classes'];
    return {
      'id': row['id']?.toString() ?? '',
      'date': _formatDate(row['exam_date']),
      'day': _weekday(row['exam_date']),
      'dateRaw': row['exam_date']?.toString() ?? '',
      'subject': row['subject']?.toString() ?? '',
      'class': cls is Map ? (cls['name']?.toString() ?? '') : '',
      'className': cls is Map ? (cls['name']?.toString() ?? '') : '',
      'time': _timeRange(row['start_time'], row['end_time']),
      'startRaw': row['start_time']?.toString() ?? '',
      'endRaw': row['end_time']?.toString() ?? '',
      'room': row['room']?.toString() ?? '',
      'type': row['exam_type']?.toString() ?? '',
    };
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

  // Builds the teachers-table row from a form map.
  Map<String, dynamic> _teacherPayload(
    String profileId,
    Map<String, dynamic> data,
  ) {
    final experience = int.tryParse((data['experience'] ?? '').toString());
    final joining = (data['joiningDate'] ?? '').toString().trim();
    return {
      'profile_id': profileId,
      'subject': (data['subject'] ?? '').toString(),
      'phone': (data['phone'] ?? '').toString(),
      'qualification': (data['qualification'] ?? '').toString(),
      'experience_years': experience,
      'gender': (data['gender'] ?? '').toString(),
      'address': (data['address'] ?? '').toString(),
      'joining_date': joining.isEmpty ? null : joining,
    };
  }

  // Builds the students-table row from a form map.
  Map<String, dynamic> _studentPayload(
    String profileId,
    Map<String, String> data,
  ) {
    final dob = (data['dob'] ?? '').trim();
    return {
      'profile_id': profileId,
      'class_id': _classIds[data['className']],
      'roll_number': data['roll'] ?? '',
      'admission_no': (data['admissionNo'] ?? '').isEmpty
          ? null
          : data['admissionNo'],
      'father_name': data['fatherName'] ?? '',
      'guardian_phone': data['guardianPhone'] ?? '',
      'address': data['address'] ?? '',
      'date_of_birth': dob.isEmpty ? null : dob,
      'gender': data['gender'] ?? '',
    };
  }

  // Creates a login account for a teacher/student through the
  // create-user Edge Function (service role lives there, never in
  // the app). Returns the new user's id.
  Future<String> _createAccount({
    required String email,
    required String password,
    required String fullName,
    required String role,
    required Map<String, dynamic> details,
  }) async {
    try {
      final response = await _db.functions.invoke(
        'create-user',
        body: {
          'email': email,
          'password': password,
          'full_name': fullName,
          'role': role,
          'details': details,
        },
      );
      final data = response.data;
      if (data is Map && data['id'] != null) {
        return data['id'].toString();
      }
      if (data is Map && data['error'] != null) {
        throw data['error'].toString();
      }
      throw 'Unknown response';
    } on FunctionException catch (e) {
      // Surface the server's real reason (e.g. "Only admin can create
      // accounts", "User already registered") instead of guessing.
      final raw = e.details;
      String? serverError;
      if (raw is Map && raw['error'] != null) {
        serverError = raw['error'].toString();
      } else if (raw is String && raw.trim().isNotEmpty) {
        serverError = raw.trim();
      }
      if (serverError != null) {
        throw serverError;
      }
      if (e.status == 404) {
        throw 'The create-user function was not found — please deploy '
            'the Edge Function in Supabase first.';
      }
      throw 'The create-user function failed (status ${e.status}). '
          'Please try again.';
    }
  }

  // ---------------------------------------------------------------------------
  // Teacher CRUD
  //
  // "Add Teacher" creates the teacher's login + record in one step
  // (via the create-user Edge Function). The teacher then signs in
  // with the email/password the admin set here.
  // ---------------------------------------------------------------------------
  Future<void> addTeacher(Map<String, dynamic> teacher) async {
    final email = (teacher['email'] ?? '').toString().trim();
    try {
      final details = _teacherPayload('', teacher)..remove('profile_id');
      final id = await _createAccount(
        email: email,
        password: (teacher['password'] ?? '').toString(),
        fullName: (teacher['name'] ?? '').toString(),
        role: 'teacher',
        details: details,
      );
      teachers.add({
        'id': id,
        'name': (teacher['name'] ?? '').toString(),
        'email': email,
        'subject': (teacher['subject'] ?? '').toString(),
        'phone': (teacher['phone'] ?? '').toString(),
        'qualification': (teacher['qualification'] ?? '').toString(),
        'experience': (teacher['experience'] ?? '').toString(),
        'gender': (teacher['gender'] ?? '').toString(),
        'address': (teacher['address'] ?? '').toString(),
        'joiningDate': (teacher['joiningDate'] ?? '').toString(),
        'assignedClasses': <String>[],
      });
      Get.snackbar(
        'Teacher Added',
        'Account created — the teacher can now log in with this email and password.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      _dbError('Could not add the teacher: $e');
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
          _teacherPayload(id, newTeacher),
          onConflict: 'profile_id',
        );
      }
      teachers[index] = newTeacher;
      teachers.refresh();
    } catch (e) {
      _dbError('The teacher could not be updated. Please try again.');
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
      _dbError('The teacher could not be deleted. Please try again.');
    }
  }

  // ---------------------------------------------------------------------------
  // Student CRUD (admitStudent is the admission entry point)
  //
  // Admission creates the student's login + record in one step (via
  // the create-user Edge Function). The student then signs in with
  // the email/password the admin set here.
  // ---------------------------------------------------------------------------
  Future<void> admitStudent(Map<String, String> student) async {
    final email = (student['email'] ?? '').trim();
    try {
      final details = _studentPayload('', student)..remove('profile_id');
      final id = await _createAccount(
        email: email,
        password: student['password'] ?? '',
        fullName: student['name'] ?? '',
        role: 'student',
        details: details,
      );
      students.add({
        'id': id,
        'name': student['name'] ?? '',
        'email': email,
        'roll': student['roll'] ?? '',
        'className': student['className'] ?? '',
        'admissionNo': student['admissionNo'] ?? '',
        'fatherName': student['fatherName'] ?? '',
        'guardianPhone': student['guardianPhone'] ?? '',
        'address': student['address'] ?? '',
        'dob': student['dob'] ?? '',
        'gender': student['gender'] ?? '',
      });
      Get.snackbar(
        'Student Admitted',
        'Account created — the student can now log in with this email and password.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      _dbError('Could not admit the student: $e');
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
          _studentPayload(id, newStudent),
          onConflict: 'profile_id',
        );
      }
      students[index] = newStudent;
      students.refresh();
    } catch (e) {
      _dbError('The student could not be updated. Please try again.');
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
      _dbError('The student could not be deleted. Please try again.');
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
      _dbError('The class could not be added. A class with this name may already exist.');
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
      _dbError('The class could not be deleted. Please try again.');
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
      _dbError('The assignment could not be saved — please let the data load first.');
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
      _dbError('The class could not be assigned. Please try again.');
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
      _dbError('The class could not be removed. Please try again.');
    }
  }

  // ---------------------------------------------------------------------------
  // Event CRUD (Phase 2 events table)
  // Form data keys: title, dateRaw, startRaw, endRaw, location, type,
  // className ('' = whole school)
  // ---------------------------------------------------------------------------
  /// Class ids are loaded at login; if that load failed the map
  /// is empty and writes would silently lose their class (or
  /// fail on the exams class_id NOT NULL). Reload on demand.
  Future<bool> _ensureClassIds() async {
    if (_classIds.isNotEmpty) return true;
    try {
      await _loadClasses();
    } catch (_) {}
    return _classIds.isNotEmpty;
  }

  Map<String, dynamic> _eventPayload(Map<String, String> data) {
    final className = (data['className'] ?? '').trim();
    return {
      'title': (data['title'] ?? '').trim(),
      'event_date': data['dateRaw'],
      'start_time': (data['startRaw'] ?? '').isEmpty ? null : data['startRaw'],
      'end_time': (data['endRaw'] ?? '').isEmpty ? null : data['endRaw'],
      'location': (data['location'] ?? '').trim(),
      'event_type': data['type'] ?? 'Other',
      'class_id': className.isEmpty ? null : _classIds[className],
    };
  }

  Future<bool> addEvent(Map<String, String> data) async {
    final userId = _db.auth.currentUser?.id;
    if (userId == null) {
      _dbError('You are not signed in. Please log in again.');
      return false;
    }
    if ((data['className'] ?? '').trim().isNotEmpty &&
        !await _ensureClassIds()) {
      _dbError('Classes could not be loaded. Please try again.');
      return false;
    }
    try {
      final payload = _eventPayload(data)..['created_by'] = userId;
      final row =
          await _db.from('events').insert(payload).select('id').single();
      final display = eventDisplay({...payload, 'id': row['id']});
      // Keep the class name the form used (payload holds class_id).
      display['className'] = data['className'] ?? '';
      events.add(display);
      events.sort((a, b) => (a['dateRaw'] ?? '').compareTo(b['dateRaw'] ?? ''));
      // Best-effort notification (never blocks the save).
      final classId = payload['class_id']?.toString() ?? '';
      if (classId.isEmpty) {
        await NotificationsService.instance.notifySchool(
          title: 'New Event',
          body: '${data['title'] ?? 'Event'} on ${data['date'] ?? ''}',
          type: 'event',
          relatedId: row['id']?.toString(),
        );
      } else {
        await NotificationsService.instance.notifyClass(
          classId: classId,
          title: 'New Event',
          body: '${data['title'] ?? 'Event'} on ${data['date'] ?? ''}',
          type: 'event',
          relatedId: row['id']?.toString(),
        );
      }
      return true;
    } catch (e) {
      _dbError(_eventsExamsErrorMessage(e).replaceFirst(
        'Events & Exams could not be loaded',
        'The event could not be saved',
      ));
      return false;
    }
  }

  Future<bool> updateEvent(
    Map<String, String> oldEvent,
    Map<String, String> data,
  ) async {
    final index = events.indexOf(oldEvent);
    if (index == -1) return false;
    if ((data['className'] ?? '').trim().isNotEmpty &&
        !await _ensureClassIds()) {
      _dbError('Classes could not be loaded. Please try again.');
      return false;
    }
    final id = oldEvent['id'] ?? '';
    try {
      if (id.isNotEmpty) {
        await _db.from('events').update(_eventPayload(data)).eq('id', id);
      }
      final display = eventDisplay({..._eventPayload(data), 'id': id});
      display['className'] = data['className'] ?? '';
      events[index] = display;
      events.sort((a, b) => (a['dateRaw'] ?? '').compareTo(b['dateRaw'] ?? ''));
      return true;
    } catch (e) {
      _dbError('The event could not be updated. Please try again.');
      return false;
    }
  }

  Future<bool> deleteEvent(Map<String, String> event) async {
    final id = event['id'] ?? '';
    try {
      if (id.isNotEmpty) {
        await _db.from('events').delete().eq('id', id);
      }
      events.remove(event);
      return true;
    } catch (e) {
      _dbError('The event could not be deleted. Please try again.');
      return false;
    }
  }

  // ---------------------------------------------------------------------------
  // Exam CRUD (Phase 2 exams table)
  // Form data keys: subject, className, dateRaw, startRaw, endRaw,
  // room, type
  // ---------------------------------------------------------------------------
  Map<String, dynamic> _examPayload(Map<String, String> data) {
    return {
      'subject': (data['subject'] ?? '').trim(),
      'exam_date': data['dateRaw'],
      'start_time': data['startRaw'],
      'end_time': data['endRaw'],
      'room': (data['room'] ?? '').trim(),
      'exam_type': data['type'] ?? 'Written',
      'class_id': _classIds[(data['className'] ?? '').trim()],
    };
  }

  Future<bool> addExam(Map<String, String> data) async {
    final userId = _db.auth.currentUser?.id;
    if (userId == null) {
      _dbError('You are not signed in. Please log in again.');
      return false;
    }
    if (!await _ensureClassIds() ||
        _classIds[(data['className'] ?? '').trim()] == null) {
      _dbError(
        'Please choose a class. If no classes are listed, check '
        'your connection and reopen this tab.',
      );
      return false;
    }
    try {
      final payload = _examPayload(data)..['created_by'] = userId;
      final row = await _db.from('exams').insert(payload).select('id').single();
      final display = examDisplay({...payload, 'id': row['id']});
      display['class'] = data['className'] ?? '';
      display['className'] = data['className'] ?? '';
      exams.add(display);
      exams.sort((a, b) => (a['dateRaw'] ?? '').compareTo(b['dateRaw'] ?? ''));
      return true;
    } catch (e) {
      _dbError(_eventsExamsErrorMessage(e).replaceFirst(
        'Events & Exams could not be loaded',
        'The exam could not be saved',
      ));
      return false;
    }
  }

  Future<bool> updateExam(
    Map<String, String> oldExam,
    Map<String, String> data,
  ) async {
    final index = exams.indexOf(oldExam);
    if (index == -1) return false;
    if (!await _ensureClassIds() ||
        _classIds[(data['className'] ?? '').trim()] == null) {
      _dbError('Please choose a class and try again.');
      return false;
    }
    final id = oldExam['id'] ?? '';
    try {
      if (id.isNotEmpty) {
        await _db.from('exams').update(_examPayload(data)).eq('id', id);
      }
      final display = examDisplay({..._examPayload(data), 'id': id});
      display['class'] = data['className'] ?? '';
      display['className'] = data['className'] ?? '';
      exams[index] = display;
      exams.sort((a, b) => (a['dateRaw'] ?? '').compareTo(b['dateRaw'] ?? ''));
      return true;
    } catch (e) {
      _dbError('The exam could not be updated. Please try again.');
      return false;
    }
  }

  Future<bool> deleteExam(Map<String, String> exam) async {
    final id = exam['id'] ?? '';
    try {
      if (id.isNotEmpty) {
        await _db.from('exams').delete().eq('id', id);
      }
      exams.remove(exam);
      return true;
    } catch (e) {
      _dbError('The exam could not be deleted. Please try again.');
      return false;
    }
  }

  // ---------------------------------------------------------------------------
  // Fees: load vouchers, generate bills for a class, record
  // payments, delete vouchers.
  // ---------------------------------------------------------------------------
  Future<void> loadFeeVouchers() async {
    try {
      final rows = await _db
          .from('fee_vouchers')
          .select(
            'id, student_id, voucher_no, month, issue_date, due_date, '
            'tuition_fee, exam_fee, lab_charges, discount, status',
          )
          .order('created_at', ascending: false);
      final byId = <String, Map<String, String>>{
        for (final s in students) (s['id'] ?? ''): s,
      };
      feeVouchers.assignAll([
        for (final row in rows) _voucherMap(row, byId),
      ]);
      feesTableReady.value = true;
    } catch (_) {
      // Phase 3 SQL not run yet — the Fees screen explains this.
      feesTableReady.value = false;
    }
  }

  Map<String, dynamic> _voucherMap(
    Map<String, dynamic> row,
    Map<String, Map<String, String>> byId,
  ) {
    final student = byId[row['student_id']?.toString() ?? ''];
    final tuition = (row['tuition_fee'] as num?)?.toInt() ?? 0;
    final exam = (row['exam_fee'] as num?)?.toInt() ?? 0;
    final lab = (row['lab_charges'] as num?)?.toInt() ?? 0;
    final discount = (row['discount'] as num?)?.toInt() ?? 0;
    final dueRaw = row['due_date']?.toString() ?? '';
    final due = DateTime.tryParse(dueRaw);
    var status = row['status']?.toString() ?? 'unpaid';
    if (status == 'unpaid' &&
        due != null &&
        due.isBefore(DateTime.now().subtract(const Duration(days: 1)))) {
      status = 'overdue';
    }
    return {
      'id': row['id']?.toString() ?? '',
      'studentId': row['student_id']?.toString() ?? '',
      'studentName': student?['name'] ?? 'Student',
      'className': student?['className'] ?? '',
      'roll': student?['roll'] ?? '',
      'avatarUrl': student?['avatarUrl'] ?? '',
      'voucherNo': row['voucher_no']?.toString() ?? '',
      'month': row['month']?.toString() ?? '',
      'issueDate': row['issue_date']?.toString() ?? '',
      'dueDate': dueRaw,
      'tuition': tuition,
      'exam': exam,
      'lab': lab,
      'discount': discount,
      'total': tuition + exam + lab - discount,
      'status': status,
    };
  }

  // Generates one voucher per student of [className] (or every
  // student when [className] is 'All Classes') for [month]
  // ('MMMM yyyy', e.g. 'December 2026'). Students who already
  // have a voucher for that month are skipped. Each voucher
  // appears on that student's Fee screen immediately.
  Future<void> generateFees({
    required String className,
    required String month,
    required DateTime dueDate,
    required int tuition,
    required int exam,
    required int lab,
    required int discount,
  }) async {
    try {
      final targets = students.where(
        (s) => className == 'All Classes' || s['className'] == className,
      );
      final alreadyIssued = <String>{
        for (final v in feeVouchers)
          if (v['month'] == month) v['studentId'] as String,
      };
      final monthDate = DateFormat('MMMM yyyy').parse(month);
      final rows = <Map<String, dynamic>>[];
      var skipped = 0;
      for (final s in targets) {
        final studentId = s['id'] ?? '';
        if (studentId.isEmpty || alreadyIssued.contains(studentId)) {
          skipped++;
          continue;
        }
        // Whole-school generation bills each class at its own
        // fee structure (Phase 3b) when one is saved; the amounts
        // passed in are the fallback.
        final structure = className == 'All Classes'
            ? feeStructures[s['className']]
            : null;
        rows.add({
          'student_id': studentId,
          'voucher_no': _voucherNo(monthDate, s),
          'month': month,
          'issue_date': _dateOnly(DateTime.now()),
          'due_date': _dateOnly(dueDate),
          'tuition_fee': structure?['tuition'] ?? tuition,
          'exam_fee': structure?['exam'] ?? exam,
          'lab_charges': structure?['lab'] ?? lab,
          'discount': discount,
          'status': 'unpaid',
        });
      }
      if (rows.isEmpty) {
        Get.snackbar(
          'Fees',
          skipped > 0
              ? 'Every student already has a $month voucher.'
              : 'No students found in $className.',
          snackPosition: SnackPosition.BOTTOM,
        );
        return;
      }
      await _db.from('fee_vouchers').insert(rows);
      await loadFeeVouchers();
      // Best-effort: tell every billed student.
      await NotificationsService.instance.notifyUsers(
        userIds: [for (final r in rows) r['student_id'].toString()],
        title: 'Fee Bill Issued',
        body: 'Your $month fee bill has been issued. '
            'Please pay by ${DateFormat('dd MMM yyyy').format(dueDate)}.',
        type: 'fees',
      );
      Get.snackbar(
        'Fees Generated',
        '${rows.length} voucher${rows.length == 1 ? '' : 's'} issued '
            'for $className ($month)'
            '${skipped > 0 ? ' • $skipped skipped (already issued)' : ''}. '
            'Students can now see their bill.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      if (e.toString().contains('duplicate')) {
        _dbError(
          'Some voucher numbers already exist for this month. '
          'Refresh and try again.',
        );
      } else {
        _dbError(
          'Fees could not be generated. Have you run the Phase 3 '
          'SQL in Supabase?',
        );
      }
    }
  }

  String _voucherNo(DateTime monthDate, Map<String, String> student) {
    final className = student['className'] ?? '';
    String classCode;
    if (className == 'Nursery') {
      classCode = 'NUR';
    } else if (className == 'Prep') {
      classCode = 'PREP';
    } else {
      final n = className.replaceAll(RegExp(r'[^0-9]'), '');
      classCode = n.isEmpty ? 'GEN' : 'C$n';
    }
    final roll = (student['roll'] ?? '').trim();
    final suffix = roll.isNotEmpty
        ? 'R$roll'
        : (student['id'] ?? '')
            .replaceAll('-', '')
            .substring(0, 6)
            .toUpperCase();
    final mmm = DateFormat('MMM').format(monthDate).toUpperCase();
    return 'VCH-${monthDate.year}-$mmm-$classCode-$suffix';
  }

  String _dateOnly(DateTime d) => DateFormat('yyyy-MM-dd').format(d);

  Future<void> markVoucherPaid(Map<String, dynamic> voucher) async {
    try {
      await _db.from('fee_payments').insert({
        'voucher_id': voucher['id'],
        'paid_date': _dateOnly(DateTime.now()),
        'amount': voucher['total'],
        'payment_method': 'Cash',
      });
      await _db
          .from('fee_vouchers')
          .update({'status': 'paid'}).eq('id', voucher['id']);
      await loadFeeVouchers();
      final studentId = voucher['studentId']?.toString() ?? '';
      if (studentId.isNotEmpty) {
        await NotificationsService.instance.notifyUsers(
          userIds: [studentId],
          title: 'Fee Payment Recorded',
          body: 'Your ${voucher['month']} fee of Rs ${voucher['total']} '
              'has been marked as paid. Thank you!',
          type: 'payment',
          relatedId: voucher['id']?.toString(),
        );
      }
      Get.snackbar(
        'Payment Recorded',
        '${voucher['studentName']} — Rs ${voucher['total']} '
            'marked as paid.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      _dbError('The payment could not be recorded. Please try again.');
    }
  }

  Future<void> deleteVoucher(Map<String, dynamic> voucher) async {
    try {
      await _db.from('fee_vouchers').delete().eq('id', voucher['id']);
      feeVouchers.removeWhere((v) => v['id'] == voucher['id']);
      Get.snackbar(
        'Voucher Deleted',
        '${voucher['voucherNo']} has been removed.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      _dbError('The voucher could not be deleted. Please try again.');
    }
  }

  // ---------------------------------------------------------------------------
  // Class-wise fee structures (Phase 3b) + defaulters report.
  // ---------------------------------------------------------------------------
  Future<void> loadFeeStructures() async {
    try {
      final rows = await _db
          .from('fee_structures')
          .select('tuition_fee, exam_fee, lab_charges, classes(name)');
      final map = <String, Map<String, int>>{};
      for (final row in rows) {
        final cls = row['classes'];
        final name = cls is Map ? (cls['name'] ?? '').toString() : '';
        if (name.isEmpty) continue;
        map[name] = {
          'tuition': (row['tuition_fee'] as num?)?.toInt() ?? 0,
          'exam': (row['exam_fee'] as num?)?.toInt() ?? 0,
          'lab': (row['lab_charges'] as num?)?.toInt() ?? 0,
        };
      }
      feeStructures.assignAll(map);
      feeStructuresReady.value = true;
    } catch (_) {
      // Phase 3b SQL not run yet.
      feeStructuresReady.value = false;
    }
  }

  Future<bool> saveFeeStructures(
    Map<String, Map<String, int>> structures,
  ) async {
    try {
      final rows = <Map<String, dynamic>>[];
      for (final entry in structures.entries) {
        final classId = _classIds[entry.key];
        if (classId == null) continue;
        rows.add({
          'class_id': classId,
          'tuition_fee': entry.value['tuition'] ?? 0,
          'exam_fee': entry.value['exam'] ?? 0,
          'lab_charges': entry.value['lab'] ?? 0,
          'updated_at': DateTime.now().toUtc().toIso8601String(),
        });
      }
      if (rows.isEmpty) return false;
      await _db
          .from('fee_structures')
          .upsert(rows, onConflict: 'class_id');
      feeStructures.assignAll(structures);
      feeStructuresReady.value = true;
      Get.snackbar(
        'Fee Structure Saved',
        'Each class will now be billed at its own amounts.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return true;
    } catch (e) {
      _dbError(
        'Fee structure could not be saved. Have you run '
        'supabase/phase3b_fee_structures.sql in Supabase?',
      );
      return false;
    }
  }

  /// Students with unpaid/overdue vouchers, class order then roll.
  List<Map<String, dynamic>> get defaulters {
    final list = feeVouchers
        .where((v) => v['status'] == 'unpaid' || v['status'] == 'overdue')
        .toList();
    list.sort((a, b) {
      final byClass = _classOrder(
        (a['className'] ?? '').toString(),
        (b['className'] ?? '').toString(),
      );
      if (byClass != 0) return byClass;
      final rollA = int.tryParse((a['roll'] ?? '').toString()) ?? 999;
      final rollB = int.tryParse((b['roll'] ?? '').toString()) ?? 999;
      return rollA.compareTo(rollB);
    });
    return list;
  }

  /// Outstanding totals per class for the defaulters report:
  /// [{className, count, amount}] in school class order.
  List<Map<String, dynamic>> get defaultersByClass {
    final totals = <String, Map<String, dynamic>>{};
    for (final v in defaulters) {
      final className = (v['className'] ?? '').toString();
      final row = totals.putIfAbsent(
        className,
        () => {'className': className, 'count': 0, 'amount': 0},
      );
      row['count'] = (row['count'] as int) + 1;
      row['amount'] = (row['amount'] as int) + (v['total'] as int? ?? 0);
    }
    final list = totals.values.toList();
    list.sort((a, b) => _classOrder(
          (a['className'] ?? '').toString(),
          (b['className'] ?? '').toString(),
        ));
    return list;
  }

  int get totalOutstanding =>
      defaulters.fold(0, (sum, v) => sum + (v['total'] as int? ?? 0));
}
