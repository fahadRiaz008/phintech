import 'package:get/get.dart';
import 'package:phintech/widgets/attendance_data.dart';

/// The signed-in teacher's assigned classes only (teacher_classes,
/// managed by the Admin). Starts empty + loading — never a fake
/// full-school list.
class ClassesController extends GetxController {
  /// Assigned class names, in school order.
  final classes = <String>[].obs;

  /// Assigned classes with ids, same order as [classes].
  final classInfos = <ClassInfo>[].obs;

  final isLoading = true.obs;

  /// Friendly load failure message; empty when there is none.
  final loadError = ''.obs;

  @override
  void onInit() {
    super.onInit();
    refresh();
  }

  Future<void> refresh() async {
    isLoading.value = true;
    loadError.value = '';
    try {
      final assigned = await AttendanceData.myAssignedClasses()
        ..sort((a, b) => compareClassNames(a.name, b.name));
      classInfos.assignAll(assigned);
      classes.assignAll([for (final cls in assigned) cls.name]);
    } catch (_) {
      if (classes.isEmpty) {
        loadError.value =
            'Your classes could not be loaded. Check your connection and try again.';
      } else {
        Get.snackbar(
          'Classes',
          'Your classes could not be refreshed. Please try again.',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } finally {
      isLoading.value = false;
    }
  }

  /// Kept for existing callers; same as [refresh].
  Future<void> loadAssignedClasses() => refresh();

  void selectClass(String className) {
    // Class screen navigation later
  }
}
