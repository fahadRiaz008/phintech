import 'package:get/get.dart';
import 'package:phintech/widgets/teaching_data.dart';

/// Student date sheet, backed by the `exams` table through
/// [TeachingData] for the student's own class only. There is no
/// dummy class list and no default class: [classes] holds just the
/// student's own class once it loads, and [selectedClass] starts
/// empty.
class StdDateSheetController extends GetxController {
  /// The student's own class name ('' until loaded / not admitted).
  final selectedClass = ''.obs;

  /// Own class only — never a fake list of every class.
  final classes = <String>[].obs;

  /// Display maps (see [ExamItem.toDisplayMap]), earliest exam
  /// first.
  final dateSheet = <Map<String, String>>[].obs;

  final isLoading = true.obs;

  /// Friendly message when a load fails; empty when all is well.
  final errorMessage = ''.obs;

  /// False when the student has not been admitted into a class yet.
  final hasClass = false.obs;

  @override
  void onInit() {
    super.onInit();
    refresh();
  }

  /// Reloads exams for the student's own class. Safe to call from
  /// pull-to-refresh: existing rows stay on screen while the fresh
  /// copy loads.
  Future<void> refresh() async {
    if (dateSheet.isEmpty) isLoading.value = true;
    try {
      final myClass = await TeachingData.myClass();
      hasClass.value = myClass != null;
      if (myClass == null) {
        classes.clear();
        selectedClass.value = '';
        dateSheet.clear();
        errorMessage.value = '';
        return;
      }
      if (myClass.name.isNotEmpty) {
        classes.assignAll([myClass.name]);
        selectedClass.value = myClass.name;
      }
      final exams = await TeachingData.examsForClasses([myClass.id]);
      // The query already orders by exam date; sort again so the
      // order holds even if the query ever changes.
      exams.sort((a, b) {
        final byDate = a.examDate.compareTo(b.examDate);
        return byDate != 0 ? byDate : a.startTime.compareTo(b.startTime);
      });
      dateSheet.assignAll([for (final exam in exams) exam.toDisplayMap()]);
      errorMessage.value = '';
    } catch (_) {
      errorMessage.value =
          "Couldn't load your date sheet. Check your connection and try again.";
    } finally {
      isLoading.value = false;
    }
  }

  /// Exams for [selectedClass]. The sheet only ever holds the
  /// student's own class, so an empty selection (not loaded yet)
  /// returns everything loaded.
  List<Map<String, String>> get filteredDateSheet {
    final selected = selectedClass.value.trim();
    if (selected.isEmpty || selected == 'All Classes') {
      return dateSheet.toList();
    }
    return dateSheet.where((item) => item['class'] == selected).toList();
  }

  /// Only the student's own class can be selected; anything else
  /// is ignored so the sheet can never point at another class.
  void changeClass(String value) {
    if (classes.contains(value)) {
      selectedClass.value = value;
    }
  }
}
