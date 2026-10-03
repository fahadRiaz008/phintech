import 'package:get/get.dart';
import 'package:phintech/students_app/views/std_datesheet_screen.dart';
import 'package:phintech/students_app/views/std_fee_screen.dart';
import 'package:phintech/students_app/views/std_homework_screen.dart';
import 'package:phintech/students_app/views/std_timetable_screen.dart';
import 'std_timetable_controller.dart';
import 'std_homework_controller.dart';
import 'std_datesheet_controller.dart';
import 'std_fee_controller.dart';


class StdDashboardController extends GetxController {
  final studentName = 'Muhammad Ali'.obs;
  final studentClass = 'Class 5'.obs;
  final rollNumber = '24'.obs;
  final attendancePercentage = 92.5.obs;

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
  }

  List<Map<String, String>> get todayClasses {
    final int currentWeekday = DateTime.now().weekday;
    final daySchedule = timetableController.getScheduleForDay(currentWeekday);
    return daySchedule.where((period) => period['class'] == studentClass.value).toList();
  }

  List<Map<String, dynamic>> get myHomework {
    return homeworkController.getHomeworkForClass(studentClass.value);
  }

  Map<String, String>? get nextExam {
    final list = dateSheetController.dateSheet
        .where((exam) => exam['class'] == studentClass.value)
        .toList();
    return list.isNotEmpty ? list.first : null;
  }

  int get pendingHomeworkCount => myHomework.length;
  int get todayPeriodsCount => todayClasses.length;

  void openTimetable() => Get.to(() => const StdTimetableScreen());
  void openHomework() => Get.to(() => StdHomeworkScreen(studentClass: studentClass.value));
  void openDateSheet() => Get.to(() => const StdDateSheetScreen());
  void openFeeScreen() => Get.to(() => const StdFeeScreen());
}