import 'package:get/get.dart';
import 'package:phintech/widgets/teaching_data.dart';

/// Student homework, backed by the `homework` table through
/// [TeachingData] — the same rows the teacher adds. RLS plus the
/// explicit own-class filter mean only the student's own class is
/// ever shown; there is no dummy/default class.
class StdHomeworkController extends GetxController {
  /// Display maps (see [HomeworkItem.toDisplayMap]), due soonest
  /// first, homework without a due date last.
  final homeworkList = <Map<String, dynamic>>[].obs;

  final isLoading = true.obs;

  /// Friendly message when a load fails; empty when all is well.
  final errorMessage = ''.obs;

  /// The student's own class name ('' until loaded / not admitted).
  final className = ''.obs;

  /// False when the student has not been admitted into a class yet.
  final hasClass = false.obs;

  @override
  void onInit() {
    super.onInit();
    refresh();
  }

  /// Reloads homework for the student's own class. Safe to call
  /// from pull-to-refresh: existing rows stay on screen while the
  /// fresh copy loads.
  Future<void> refresh() async {
    if (homeworkList.isEmpty) isLoading.value = true;
    try {
      final myClass = await TeachingData.myClass();
      hasClass.value = myClass != null;
      className.value = myClass?.name ?? '';
      if (myClass == null) {
        homeworkList.clear();
        errorMessage.value = '';
        return;
      }
      final items = await TeachingData.homeworkForClass(myClass.id);
      // The query already orders due-soonest first; sort again so
      // the order holds even if the query ever changes.
      items.sort((a, b) {
        if (a.dueDate == null && b.dueDate == null) return 0;
        if (a.dueDate == null) return 1;
        if (b.dueDate == null) return -1;
        return a.dueDate!.compareTo(b.dueDate!);
      });
      homeworkList.assignAll([for (final item in items) item.toDisplayMap()]);
      errorMessage.value = '';
    } catch (_) {
      errorMessage.value =
          "Couldn't load your homework. Check your connection and try again.";
    } finally {
      isLoading.value = false;
    }
  }

  /// Homework for [className]. The list only ever holds the
  /// student's own class, so an empty name (class not loaded yet)
  /// returns everything loaded.
  List<Map<String, dynamic>> getHomeworkForClass(String className) {
    if (className.trim().isEmpty) return homeworkList.toList();
    return homeworkList.where((hw) => hw['className'] == className).toList();
  }
}
