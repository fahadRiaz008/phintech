import 'package:get/get.dart';
import 'package:phintech/widgets/teaching_data.dart';

/// Homework display maps given on [date] (matched on the local
/// `givenRaw` yyyy-MM-dd key, i.e. the day the teacher added it).
/// Rows without a given date never match a day.
List<Map<String, dynamic>> homeworkGivenOn(
  List<Map<String, dynamic>> list,
  DateTime date,
) {
  final key =
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';
  return list.where((hw) => hw['givenRaw'] == key).toList();
}

/// Student homework, backed by the `homework` table through
/// [TeachingData] — the same rows the teacher adds. RLS plus the
/// explicit own-class filter mean only the student's own class is
/// ever shown; there is no dummy/default class.
///
/// Homework is shown one day at a time: today by default, and the
/// student can step back through previous days to see the history.
/// A day with no homework simply shows nothing for that day.
class StdHomeworkController extends GetxController {
  /// Display maps (see [HomeworkItem.toDisplayMap]), newest first.
  final homeworkList = <Map<String, dynamic>>[].obs;

  final isLoading = true.obs;

  /// Friendly message when a load fails; empty when all is well.
  final errorMessage = ''.obs;

  /// The student's own class name ('' until loaded / not admitted).
  final className = ''.obs;

  /// False when the student has not been admitted into a class yet.
  final hasClass = false.obs;

  /// The day being viewed; starts on today and never goes past it.
  final selectedDate = DateTime.now().obs;

  bool get isToday {
    final now = DateTime.now();
    final d = selectedDate.value;
    return d.year == now.year && d.month == now.month && d.day == now.day;
  }

  /// Homework given on the selected day.
  List<Map<String, dynamic>> get selectedDayHomework =>
      homeworkGivenOn(homeworkList, selectedDate.value);

  void previousDay() =>
      selectedDate.value = selectedDate.value.subtract(const Duration(days: 1));

  void nextDay() {
    if (isToday) return;
    selectedDate.value = selectedDate.value.add(const Duration(days: 1));
  }

  void goToday() => selectedDate.value = DateTime.now();

  void selectDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final picked = DateTime(date.year, date.month, date.day);
    selectedDate.value = picked.isAfter(today) ? today : picked;
  }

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
      // Newest given first, so each day reads latest homework first.
      items.sort((a, b) {
        if (a.createdAt == null && b.createdAt == null) return 0;
        if (a.createdAt == null) return 1;
        if (b.createdAt == null) return -1;
        return b.createdAt!.compareTo(a.createdAt!);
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
