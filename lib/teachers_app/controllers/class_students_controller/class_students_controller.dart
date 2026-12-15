import 'package:get/get.dart';
import 'package:phintech/widgets/attendance_data.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Students of one class + today's attendance, backed by the real
/// `students` and `attendance` tables through [AttendanceData].
/// Tapping a student's status cycles Present -> Absent -> Leave
/// -> Not Marked and saves it for today; the UI reverts if the
/// save fails.
class ClassStudentsController extends GetxController {
  final String className;

  ClassStudentsController(this.className);

  /// The resolved class (id + name), once loaded.
  ClassInfo? classInfo;

  /// Student maps: id/name/roll/avatarUrl/classId/className.
  /// (No email — attendance is keyed by student id.)
  final students = <Map<String, String>>[].obs;

  /// studentId -> Present/Absent/Leave/Not Marked, for today.
  final RxMap<String, String> attendance = <String, String>{}.obs;

  final isLoading = true.obs;

  /// Subtle auto-save feedback shown under Mark All Present.
  final savedMessage = ''.obs;

  /// Friendly load failure message; empty when there is none.
  final loadError = ''.obs;

  /// Students with a save in flight (double taps are ignored so a
  /// failed save can revert to the exact previous status).
  final Set<String> _savingIds = {};

  @override
  void onInit() {
    super.onInit();
    refresh();
  }

  Future<void> refresh() async {
    isLoading.value = true;
    loadError.value = '';
    try {
      final cls = await _resolveClass();
      if (cls == null) {
        students.clear();
        attendance.clear();
        if (students.isEmpty) {
          loadError.value =
              'This class could not be found. Please go back and try again.';
        }
        return;
      }
      classInfo = cls;

      // Students and today's marks are independent — fetch both
      // at the same time.
      final results = await Future.wait<dynamic>([
        AttendanceData.classStudents(cls),
        AttendanceData.marksForClassDate(cls.id, DateTime.now()),
      ]);
      final loaded = results[0] as List<StudentInfo>;
      final marks = results[1] as Map<String, String>;

      students.assignAll([
        for (final student in loaded)
          {
            'id': student.id,
            'name': student.name,
            'roll': student.roll,
            'avatarUrl': student.avatarUrl,
            'classId': student.classId,
            'className': student.className,
          },
      ]);
      attendance.assignAll({
        for (final student in loaded)
          student.id: marks[student.id] ?? 'Not Marked',
      });
    } catch (_) {
      if (students.isEmpty) {
        loadError.value =
            'Students could not be loaded. Check your connection and try again.';
      } else {
        Get.snackbar(
          'Students',
          'Students could not be refreshed. Please try again.',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } finally {
      isLoading.value = false;
    }
  }

  /// The teacher's assigned class with this name; falls back to
  /// the school list so the screen still works if it was opened
  /// from somewhere else (RLS still scopes the data).
  Future<ClassInfo?> _resolveClass() async {
    final assigned = await AttendanceData.myAssignedClasses();
    for (final cls in assigned) {
      if (cls.name == className) return cls;
    }
    final all = await AttendanceData.allClasses();
    for (final cls in all) {
      if (cls.name == className) return cls;
    }
    return null;
  }

  String getAttendance(String studentId) {
    return attendance[studentId] ?? 'Not Marked';
  }

  /// Marks every student Present for today in one tap and saves
  /// it. Individual students can still be changed afterwards with
  /// the status toggle. On failure the previous marks return.
  Future<void> markAllPresent() async {
    final cls = classInfo;
    if (cls == null || students.isEmpty) return;
    final previous = Map<String, String>.of(attendance);
    final marks = <String, String>{
      for (final student in students)
        if ((student['id'] ?? '').isNotEmpty) student['id']!: kStatusPresent,
    };
    if (marks.isEmpty) return;
    attendance.assignAll({...attendance, ...marks});
    try {
      await AttendanceData.saveAttendance(
        classId: cls.id,
        date: DateTime.now(),
        marks: marks,
      );
      savedMessage.value =
          'All marked Present — saved automatically ✓ '
          'Tap a student to change anyone individually.';
    } catch (_) {
      attendance.assignAll(previous);
      Get.snackbar(
        'Attendance',
        'The attendance could not be saved. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  /// Cycles today's status for one student and saves it.
  /// 'Not Marked' deletes today's row. On failure the previous
  /// status is restored and a snackbar explains.
  Future<void> markAttendance(String studentId) async {
    if (studentId.isEmpty || _savingIds.contains(studentId)) return;
    final cls = classInfo;
    if (cls == null) return;

    final previous = getAttendance(studentId);
    final next = switch (previous) {
      kStatusPresent => kStatusAbsent,
      kStatusAbsent => kStatusLeave,
      kStatusLeave => 'Not Marked',
      _ => kStatusPresent,
    };

    attendance[studentId] = next;
    _savingIds.add(studentId);
    try {
      if (next == 'Not Marked') {
        // AttendanceData has no delete helper, so remove today's
        // row directly (same table/RLS as saveAttendance).
        await Supabase.instance.client
            .from('attendance')
            .delete()
            .eq('student_id', studentId)
            .eq('date', dateKey(DateTime.now()));
      } else {
        await AttendanceData.saveAttendance(
          classId: cls.id,
          date: DateTime.now(),
          marks: {studentId: next},
        );
      }
      savedMessage.value = 'Saved automatically ✓';
    } catch (_) {
      attendance[studentId] = previous;
      Get.snackbar(
        'Attendance',
        'The attendance could not be saved. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      _savingIds.remove(studentId);
    }
  }
}
