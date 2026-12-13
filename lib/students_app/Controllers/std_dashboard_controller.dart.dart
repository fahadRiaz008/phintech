import 'package:get/get.dart';
import 'package:phintech/students_app/views/std_datesheet_screen.dart';
import 'package:phintech/students_app/views/std_fee_screen.dart';
import 'package:phintech/students_app/views/std_homework_screen.dart';
import 'package:phintech/students_app/views/std_timetable_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'std_timetable_controller.dart';
import 'std_homework_controller.dart';
import 'std_datesheet_controller.dart';
import 'std_fee_controller.dart';

class StdDashboardController extends GetxController {
  SupabaseClient get _db => Supabase.instance.client;
  String? get _userId => _db.auth.currentUser?.id;

  final studentName = ''.obs;
  final studentClass = ''.obs;
  final rollNumber = ''.obs;
  final attendancePercentage = 0.0.obs;

  late final StdTimetableController timetableController;
  late final StdHomeworkController homeworkController;
  late final StdDateSheetController dateSheetController;
  late final StdFeeController feeController;

  @override
  void onInit() {
    super.onInit();
    timetableController = Get.put(StdTimetableController());
    homeworkController = Get.put(StdHomeworkController());
    dateSheetController = Get.put(StdDateSheetController());
    feeController = Get.put(StdFeeController());
    _loadProfile();
  }

  // Real name, class and roll number from profiles + students,
  // and a real attendance % from the attendance table.
  Future<void> _loadProfile() async {
    try {
      final userId = _userId;
      if (userId == null) return;

      final profile = await _db
          .from('profiles')
          .select('full_name')
          .eq('id', userId)
          .maybeSingle();
      if (profile != null) {
        studentName.value = (profile['full_name'] ?? '') as String;
      }

      final me = await _db
          .from('students')
          .select('roll_number, classes(name)')
          .eq('profile_id', userId)
          .maybeSingle();
      if (me != null) {
        rollNumber.value = (me['roll_number'] ?? '').toString();
        final cls = me['classes'];
        if (cls is Map) {
          studentClass.value = (cls['name'] ?? '') as String;
        }
      }

      final marks = await _db
          .from('attendance')
          .select('status')
          .eq('student_id', userId);
      if (marks.isNotEmpty) {
        final present = marks.where((m) => m['status'] == 'Present').length;
        attendancePercentage.value = present / marks.length * 100;
      }
    } catch (_) {
      // Profile stays blank until the tables are live.
    }
  }

  // The teaching controllers only ever load the student's own
  // class, so these getters read them directly instead of
  // re-filtering by class name (which returned nothing while the
  // profile was still loading).
  List<Map<String, String>> get todayClasses {
    final int currentWeekday = DateTime.now().weekday;
    if (currentWeekday > 5) return const []; // Weekend: no classes.
    return timetableController.getScheduleForDay(currentWeekday);
  }

  List<Map<String, dynamic>> get myHomework {
    return homeworkController.homeworkList.toList();
  }

  /// The next upcoming exam for the student's class, or null when
  /// every scheduled exam is already over.
  Map<String, String>? get nextExam {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    for (final exam in dateSheetController.dateSheet) {
      final date = DateTime.tryParse(exam['dateRaw'] ?? '');
      if (date != null && !date.isBefore(today)) return exam;
    }
    return null;
  }

  int get pendingHomeworkCount => myHomework.length;
  int get todayPeriodsCount => todayClasses.length;

  void openTimetable() => Get.to(() => const StdTimetableScreen());
  void openHomework() =>
      Get.to(() => StdHomeworkScreen(studentClass: studentClass.value));
  void openDateSheet() => Get.to(() => const StdDateSheetScreen());
  void openFeeScreen() => Get.to(() => const StdFeeScreen());
}
