import 'package:get/get.dart';
import 'package:phintech/widgets/attendance_data.dart' hide dateKey;
import 'package:phintech/widgets/teaching_data.dart';

/// Teacher calendar: school events merged with exams (read-only
/// here — exams are edited from the Date Sheet) via
/// [TeachingData.calendarItems]. Teachers can add events and edit /
/// delete their own; RLS scopes reads to whole-school plus assigned
/// classes and writes to creator-or-admin.
class CalendarController extends GetxController {
  final selectedDate = DateTime.now().obs;
  final displayedMonth = DateTime(
    DateTime.now().year,
    DateTime.now().month,
  ).obs;

  final isLoading = false.obs;

  /// Classes assigned to the signed-in teacher (event form options;
  /// exams are loaded for these classes).
  final assignedClasses = <ClassInfo>[].obs;

  /// Every loaded calendar item (events + exams, unfiltered).
  final items = <SchoolEvent>[].obs;

  // 'yyyy-MM-dd' -> items on that day. Each map carries id / kind
  // ('event' or 'exam') / classId / class / createdBy / title /
  // date / time / startTime / endTime / location / type
  // (see SchoolEvent.toDisplayMap).
  final events = <String, List<Map<String, String>>>{}.obs;

  /// Signed-in teacher id — own events (kind == 'event' and
  /// createdBy == currentUserId) get edit / delete affordances.
  String? get currentUserId {
    try {
      return TeachingData.currentUserId;
    } catch (_) {
      return null;
    }
  }

  /// Total items (events + exams) across the whole calendar.
  int get totalItems => events.values.fold(0, (sum, list) => sum + list.length);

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
      final loaded = await TeachingData.calendarItems(
        examClassIds: [for (final cls in assigned) cls.id],
      );
      items.assignAll(loaded);
      final grouped = groupEventsByDate(loaded);
      events.assignAll({
        for (final entry in grouped.entries)
          entry.key: [for (final item in entry.value) item.toDisplayMap()],
      });
    } catch (_) {
      // Tables not live yet / offline — keep whatever is shown.
    } finally {
      isLoading.value = false;
    }
  }

  void selectDate(DateTime date) {
    selectedDate.value = date;
    if (date.year != displayedMonth.value.year ||
        date.month != displayedMonth.value.month) {
      displayedMonth.value = DateTime(date.year, date.month);
    }
  }

  void previousMonth() {
    final current = displayedMonth.value;
    displayedMonth.value = DateTime(current.year, current.month - 1);
  }

  void nextMonth() {
    final current = displayedMonth.value;
    displayedMonth.value = DateTime(current.year, current.month + 1);
  }

  String dateKey(DateTime date) {
    return '${date.year.toString().padLeft(4, '0')}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
  }

  List<Map<String, String>> getEventsForDate(DateTime date) {
    return events[dateKey(date)] ?? [];
  }

  bool hasEvent(DateTime date) {
    return events.containsKey(dateKey(date));
  }

  void goToToday() {
    final today = DateTime.now();
    displayedMonth.value = DateTime(today.year, today.month);
    selectedDate.value = today;
  }

  /// True when [item] is an event this teacher created (editable
  /// here). Exams are always read-only in the calendar.
  bool isOwnEvent(Map<String, String> item) {
    final userId = currentUserId;
    return item['kind'] == 'event' &&
        userId != null &&
        userId.isNotEmpty &&
        item['createdBy'] == userId;
  }

  /// Insert (id empty) or update one event. True on success.
  Future<bool> saveEvent(SchoolEvent event) async {
    try {
      await TeachingData.saveEvent(event);
      await refresh();
      Get.snackbar(
        'Calendar',
        event.id.isEmpty ? 'Event added successfully.' : 'Event updated.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return true;
    } catch (_) {
      Get.snackbar(
        'Calendar',
        'Could not save this event. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    }
  }

  Future<bool> deleteEvent(String id) async {
    if (id.isEmpty) return false;
    try {
      await TeachingData.deleteEvent(id);
      await refresh();
      Get.snackbar(
        'Calendar',
        'Event deleted.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return true;
    } catch (_) {
      Get.snackbar(
        'Calendar',
        'Could not delete this event. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    }
  }
}
