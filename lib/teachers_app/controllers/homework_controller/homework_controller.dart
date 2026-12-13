import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:phintech/widgets/attendance_data.dart';
import 'package:phintech/widgets/teaching_data.dart';

/// Teacher homework, backed by the real `homework` table through
/// [TeachingData]. Only the teacher's assigned classes are shown
/// (RLS enforces this too); homework added here is what students
/// of that class see. Starts empty + loading — never a fake
/// full-school list.
class HomeworkController extends GetxController {
  /// Assigned classes (school order), names only for the screens.
  final homeworkClasses = <String>[].obs;

  /// Assigned classes with ids, same order as [homeworkClasses].
  final classInfos = <ClassInfo>[].obs;

  /// Display maps: id/classId/className/subject/title/description/
  /// dueDate ('dd MMM yyyy')/dueRaw ('yyyy-MM-dd').
  final homeworkList = <Map<String, dynamic>>[].obs;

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
      final items = await TeachingData.homeworkForClasses([
        for (final cls in assigned) cls.id,
      ]);
      classInfos.assignAll(assigned);
      homeworkClasses.assignAll([for (final cls in assigned) cls.name]);
      homeworkList.assignAll([for (final item in items) item.toDisplayMap()]);
      _sortHomework();
    } catch (_) {
      if (homeworkClasses.isEmpty && homeworkList.isEmpty) {
        loadError.value =
            'Homework could not be loaded. Check your connection and try again.';
      } else {
        _snack('Homework could not be refreshed. Please try again.');
      }
    } finally {
      isLoading.value = false;
    }
  }

  List<Map<String, dynamic>> getHomeworkForClass(String className) {
    return homeworkList
        .where((homework) => homework['className'] == className)
        .toList();
  }

  int homeworkCountForClass(String className) =>
      getHomeworkForClass(className).length;

  String? _classIdFor(Map<String, dynamic> homework) {
    final givenId = (homework['classId'] ?? '').toString();
    if (givenId.isNotEmpty && classInfos.any((cls) => cls.id == givenId)) {
      return givenId;
    }
    final className = (homework['className'] ?? '').toString();
    for (final cls in classInfos) {
      if (cls.name == className) return cls.id;
    }
    return null;
  }

  DateTime? _dueDateOf(Map<String, dynamic> homework) {
    final raw = (homework['dueRaw'] ?? '').toString();
    final fromRaw = DateTime.tryParse(raw);
    if (fromRaw != null) return fromRaw;
    final pretty = (homework['dueDate'] ?? '').toString();
    if (pretty.isEmpty) return null;
    try {
      return DateFormat('dd MMM yyyy').parse(pretty);
    } catch (_) {
      return DateTime.tryParse(pretty);
    }
  }

  HomeworkItem? _itemFrom(Map<String, dynamic> homework, {String id = ''}) {
    final classId = _classIdFor(homework);
    if (classId == null) return null;
    return HomeworkItem(
      id: id,
      classId: classId,
      className: (homework['className'] ?? '').toString(),
      subject: (homework['subject'] ?? '').toString(),
      title: (homework['title'] ?? '').toString(),
      description: (homework['description'] ?? '').toString(),
      dueDate: _dueDateOf(homework),
    );
  }

  /// Adds homework; the list only changes once the database has
  /// accepted the row. Returns true on success.
  Future<bool> addHomework(Map<String, dynamic> homework) async {
    final item = _itemFrom(homework);
    if (item == null) {
      _snack('This class is not assigned to you, so homework cannot be added.');
      return false;
    }
    try {
      final saved = await TeachingData.saveHomework(item);
      homeworkList.add(saved.toDisplayMap());
      _sortHomework();
      return true;
    } catch (_) {
      _snack('The homework could not be saved. Please try again.');
      return false;
    }
  }

  /// Updates homework; the list only changes on database success.
  Future<bool> updateHomework(
    Map<String, dynamic> oldHomework,
    Map<String, dynamic> updatedHomework,
  ) async {
    final id = (oldHomework['id'] ?? '').toString();
    final item = id.isEmpty ? null : _itemFrom(updatedHomework, id: id);
    if (item == null) {
      _snack('This homework could not be updated. Please try again.');
      return false;
    }
    try {
      final saved = await TeachingData.saveHomework(item);
      final index = homeworkList.indexWhere((h) => h['id'] == id);
      if (index == -1) {
        homeworkList.add(saved.toDisplayMap());
      } else {
        homeworkList[index] = saved.toDisplayMap();
      }
      _sortHomework();
      return true;
    } catch (_) {
      _snack('The homework could not be updated. Please try again.');
      return false;
    }
  }

  /// Deletes homework; the row leaves the list only after the
  /// database delete succeeds.
  Future<bool> deleteHomework(Map<String, dynamic> homework) async {
    final id = (homework['id'] ?? '').toString();
    if (id.isEmpty) {
      _snack('This homework could not be deleted. Please try again.');
      return false;
    }
    try {
      await TeachingData.deleteHomework(id);
      homeworkList.removeWhere((h) => h['id'] == id);
      return true;
    } catch (_) {
      _snack('The homework could not be deleted. Please try again.');
      return false;
    }
  }

  /// Due soonest first; no due date last, then title.
  void _sortHomework() {
    homeworkList.sort((a, b) {
      final aDue = (a['dueRaw'] ?? '').toString();
      final bDue = (b['dueRaw'] ?? '').toString();
      if (aDue.isEmpty != bDue.isEmpty) return aDue.isEmpty ? 1 : -1;
      final byDue = aDue.compareTo(bDue);
      if (byDue != 0) return byDue;
      return (a['title'] ?? '').toString().compareTo(
        (b['title'] ?? '').toString(),
      );
    });
    homeworkList.refresh();
  }

  void _snack(String message) {
    Get.snackbar('Homework', message, snackPosition: SnackPosition.BOTTOM);
  }
}
