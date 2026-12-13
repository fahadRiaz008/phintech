import 'package:get/get.dart';
import 'package:phintech/widgets/attendance_data.dart';
import 'package:phintech/widgets/teaching_data.dart';

/// Teacher timetable, backed by the `timetable_entries` table via
/// [TeachingData]. Shows only the teacher's assigned classes, with
/// full add / edit / delete for periods.
class TimetableController extends GetxController {
  /// Monday..Friday; weekends clamp to Monday (next school day).
  final selectedDay = _clampSchoolDay(DateTime.now().weekday).obs;

  /// 'All Classes' or one assigned class name.
  final selectedClass = 'All Classes'.obs;

  final isLoading = false.obs;

  /// Classes assigned to the signed-in teacher.
  final assignedClasses = <ClassInfo>[].obs;

  /// Every loaded period for the assigned classes (unfiltered).
  final entries = <TimetableEntry>[].obs;

  // day of week (1 = Monday .. 5 = Friday) -> periods for that day,
  // filtered by [selectedClass]. Each map carries id / classId /
  // day / period / startTime / endTime / time / subject / class /
  // room (see TimetableEntry.toDisplayMap).
  final timetable = <int, List<Map<String, String>>>{}.obs;

  static int _clampSchoolDay(int weekday) =>
      weekday >= 1 && weekday <= 5 ? weekday : 1;

  /// Filter chip labels: 'All Classes' + assigned class names.
  List<String> get classNames => [
    'All Classes',
    for (final cls in assignedClasses) cls.name,
  ];

  /// Total periods in the week for the current class filter.
  int get weekPeriodCount =>
      timetable.values.fold(0, (sum, list) => sum + list.length);

  @override
  void onInit() {
    super.onInit();
    refresh();
  }

  Future<void> refresh() async {
    isLoading.value = true;
    try {
      final classes = await AttendanceData.myAssignedClasses();
      assignedClasses.assignAll(classes);
      if (selectedClass.value != 'All Classes' &&
          !classes.any((c) => c.name == selectedClass.value)) {
        selectedClass.value = 'All Classes';
      }
      final loaded = await TeachingData.timetableForClasses([
        for (final cls in classes) cls.id,
      ]);
      entries.assignAll(loaded);
      _rebuild();
    } catch (_) {
      // Tables not live yet / offline — keep whatever is shown.
    } finally {
      isLoading.value = false;
    }
  }

  void _rebuild() {
    final filter = selectedClass.value;
    final visible = filter == 'All Classes'
        ? entries
        : entries.where((e) => e.className == filter).toList();
    final grouped = groupTimetableByDay(visible);
    timetable.assignAll({
      for (final entry in grouped.entries)
        entry.key: [for (final item in entry.value) item.toDisplayMap()],
    });
  }

  void selectDay(int day) {
    selectedDay.value = _clampSchoolDay(day);
  }

  void changeClass(String value) {
    selectedClass.value = value;
    _rebuild();
  }

  /// Alias matching the datesheet controller's naming.
  void selectClass(String value) => changeClass(value);

  List<Map<String, String>> getScheduleForDay(int day) {
    return timetable[day] ?? [];
  }

  /// Period count per school day (1..5) for the current filter —
  /// used by the week-overview panel.
  int periodCountForDay(int day) => timetable[day]?.length ?? 0;

  String dayName(int day) {
    if (day >= 1 && day <= kWeekDays.length) return kWeekDays[day - 1];
    const weekend = ['Saturday', 'Sunday'];
    if (day == 6 || day == 7) return weekend[day - 6];
    return kWeekDays.first;
  }

  bool isToday(int day) {
    return DateTime.now().weekday == day;
  }

  /// Insert (id empty) or update one period. True on success.
  Future<bool> saveEntry(TimetableEntry entry) async {
    try {
      await TeachingData.saveTimetableEntry(entry);
      await refresh();
      Get.snackbar(
        'Timetable',
        entry.id.isEmpty ? 'Period added successfully.' : 'Period updated.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return true;
    } catch (_) {
      Get.snackbar(
        'Timetable',
        'Could not save this period. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    }
  }

  Future<bool> deleteEntry(String id) async {
    if (id.isEmpty) return false;
    try {
      await TeachingData.deleteTimetableEntry(id);
      await refresh();
      Get.snackbar(
        'Timetable',
        'Period deleted.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return true;
    } catch (_) {
      Get.snackbar(
        'Timetable',
        'Could not delete this period. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    }
  }
}
