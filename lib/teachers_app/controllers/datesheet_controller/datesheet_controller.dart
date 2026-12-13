import 'package:get/get.dart';
import 'package:phintech/widgets/attendance_data.dart';
import 'package:phintech/widgets/teaching_data.dart';

/// Teacher date sheet, backed by the `exams` table via
/// [TeachingData] (shared with the Admin's Events & Exams screen
/// and the students' date sheet). Only the teacher's assigned
/// classes are listed — no fake class list — with full add / edit /
/// delete for exams.
class DateSheetController extends GetxController {
  final selectedClass = 'All Classes'.obs;

  final isLoading = false.obs;

  /// Classes assigned to the signed-in teacher.
  final assignedClasses = <ClassInfo>[].obs;

  /// Filter labels: 'All Classes' + assigned class names.
  final classes = <String>['All Classes'].obs;

  /// Every loaded exam for the assigned classes (unfiltered).
  final exams = <ExamItem>[].obs;

  // Display maps for [exams]; each carries id / classId / class /
  // subject / date / dateRaw / day / startTime / endTime / time /
  // room / type (see ExamItem.toDisplayMap).
  final dateSheet = <Map<String, String>>[].obs;

  @override
  void onInit() {
    super.onInit();
    refresh();
  }

  Future<void> refresh() async {
    isLoading.value = true;
    try {
      final assigned = await AttendanceData.myAssignedClasses();
      assignedClasses.assignAll(assigned);
      classes.assignAll(['All Classes', for (final cls in assigned) cls.name]);
      if (!classes.contains(selectedClass.value)) {
        selectedClass.value = 'All Classes';
      }
      final loaded = await TeachingData.examsForClasses([
        for (final cls in assigned) cls.id,
      ]);
      exams.assignAll(loaded);
      dateSheet.assignAll([for (final exam in loaded) exam.toDisplayMap()]);
    } catch (_) {
      // Tables not live yet / offline — keep whatever is shown.
    } finally {
      isLoading.value = false;
    }
  }

  List<Map<String, String>> get filteredDateSheet {
    if (selectedClass.value == 'All Classes') {
      return dateSheet;
    }
    return dateSheet
        .where((item) => item['class'] == selectedClass.value)
        .toList();
  }

  void changeClass(String value) {
    selectedClass.value = value;
  }

  /// The assigned class currently selected in the filter, or null
  /// for 'All Classes' (used to pre-fill the add-exam form).
  ClassInfo? get selectedClassInfo {
    for (final cls in assignedClasses) {
      if (cls.name == selectedClass.value) return cls;
    }
    return null;
  }

  /// Insert (id empty) or update one exam. True on success.
  Future<bool> saveExam(ExamItem exam) async {
    try {
      await TeachingData.saveExam(exam);
      await refresh();
      Get.snackbar(
        'Date Sheet',
        exam.id.isEmpty ? 'Exam added successfully.' : 'Exam updated.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return true;
    } catch (_) {
      Get.snackbar(
        'Date Sheet',
        'Could not save this exam. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    }
  }

  Future<bool> deleteExam(String id) async {
    if (id.isEmpty) return false;
    try {
      await TeachingData.deleteExam(id);
      await refresh();
      Get.snackbar(
        'Date Sheet',
        'Exam deleted.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return true;
    } catch (_) {
      Get.snackbar(
        'Date Sheet',
        'Could not delete this exam. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    }
  }
}
