import 'package:get/get.dart';
import 'package:phintech/widgets/teaching_data.dart';

/// Student timetable, backed by `timetable_entries` through
/// [TeachingData] for the student's own class only. Days are
/// Monday (1) to Friday (5); weekends open on Monday.
class StdTimetableController extends GetxController {
  /// Today clamped into the school week: Saturday/Sunday show
  /// Monday, the next school day.
  static int get _initialDay {
    final weekday = DateTime.now().weekday;
    return weekday > 5 ? 1 : weekday;
  }

  final selectedDay = _initialDay.obs;

  /// dayOfWeek (1-5) -> display maps (see
  /// [TimetableEntry.toDisplayMap]), sorted by period.
  final timetable = <int, List<Map<String, String>>>{}.obs;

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

  /// Reloads the timetable for the student's own class. Safe to
  /// call from pull-to-refresh: existing rows stay on screen while
  /// the fresh copy loads.
  Future<void> refresh() async {
    if (timetable.isEmpty) isLoading.value = true;
    try {
      final myClass = await TeachingData.myClass();
      hasClass.value = myClass != null;
      className.value = myClass?.name ?? '';
      if (myClass == null) {
        timetable.clear();
        errorMessage.value = '';
        return;
      }
      final entries = await TeachingData.timetableForClasses([myClass.id]);
      final grouped = groupTimetableByDay(entries);
      timetable.assignAll({
        for (final day in grouped.entries)
          day.key: [for (final entry in day.value) entry.toDisplayMap()],
      });
      errorMessage.value = '';
    } catch (_) {
      errorMessage.value =
          "Couldn't load your timetable. Check your connection and try again.";
    } finally {
      isLoading.value = false;
    }
  }

  /// Total periods across the whole week.
  int get totalPeriods =>
      timetable.values.fold(0, (sum, day) => sum + day.length);

  void selectDay(int day) {
    selectedDay.value = day.clamp(1, 5);
  }

  List<Map<String, String>> getScheduleForDay(int day) {
    return timetable[day.clamp(1, 5)] ?? [];
  }

  String dayName(int day) {
    return kWeekDays[day.clamp(1, 5) - 1];
  }
}
