import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:phintech/teachers_app/utils/AppColors/app_colors.dart';
import 'package:phintech/widgets/animated_widgets.dart';
import 'package:phintech/widgets/attendance_data.dart';
import 'package:phintech/widgets/attendance_widgets.dart';
import 'package:phintech/widgets/glass_polish.dart';

/// Teacher test results: pick an assigned class, enter a test
/// (subject, name, total marks, date) with every student's
/// obtained marks, then Save as Draft or Publish. Published
/// results appear in the student portal; drafts stay hidden from
/// students. Existing tests are listed with a publish toggle and
/// can be tapped to re-open and edit their marks.
///
/// The `initial*` parameters exist for widget tests; in the app
/// everything loads from Supabase.
class TeacherResultsScreen extends StatefulWidget {
  final List<ClassInfo>? initialClasses;
  final List<StudentInfo>? initialStudents;
  final List<ClassTest>? initialTests;
  final bool? initialTableReady;

  const TeacherResultsScreen({
    super.key,
    this.initialClasses,
    this.initialStudents,
    this.initialTests,
    this.initialTableReady,
  });

  @override
  State<TeacherResultsScreen> createState() => _TeacherResultsScreenState();
}

class _TeacherResultsScreenState extends State<TeacherResultsScreen> {
  List<ClassInfo> _classes = const [];
  ClassInfo? _selectedClass;
  List<StudentInfo> _students = const [];
  List<ClassTest> _tests = const [];
  bool _loading = true;
  bool _saving = false;
  bool _tableReady = true;

  final _subjectController = TextEditingController();
  final _testNameController = TextEditingController();
  final _totalMarksController = TextEditingController(text: '50');
  DateTime _testDate = DateTime.now();
  final Map<String, TextEditingController> _marksControllers = {};

  bool get _testMode => widget.initialClasses != null;

  @override
  void initState() {
    super.initState();
    if (_testMode) {
      _classes = widget.initialClasses!;
      _selectedClass = _classes.isEmpty ? null : _classes.first;
      _students = widget.initialStudents ?? const [];
      _tests = widget.initialTests ?? const [];
      _tableReady = widget.initialTableReady ?? true;
      _syncMarksControllers();
      _loading = false;
    } else {
      _loadClasses();
    }
  }

  @override
  void dispose() {
    _subjectController.dispose();
    _testNameController.dispose();
    _totalMarksController.dispose();
    for (final controller in _marksControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void _syncMarksControllers([Map<String, int> existing = const {}]) {
    final ids = _students.map((s) => s.id).toSet();
    _marksControllers.removeWhere((id, controller) {
      if (!ids.contains(id)) {
        controller.dispose();
        return true;
      }
      return false;
    });
    for (final student in _students) {
      final controller = _marksControllers.putIfAbsent(
        student.id,
        () => TextEditingController(),
      );
      final value = existing[student.id];
      controller.text = value == null ? '' : '$value';
    }
  }

  Future<void> _loadClasses() async {
    try {
      final ready = await AttendanceData.resultsTableReady();
      if (!mounted) return;
      setState(() => _tableReady = ready);
      if (!ready) {
        setState(() => _loading = false);
        return;
      }
      final classes = await AttendanceData.myAssignedClasses();
      if (!mounted) return;
      setState(() {
        _classes = classes;
        _selectedClass = classes.isEmpty ? null : classes.first;
      });
      if (_selectedClass != null) await _loadClass();
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _loadClass() async {
    final cls = _selectedClass;
    if (cls == null) {
      setState(() => _loading = false);
      return;
    }
    setState(() => _loading = true);
    try {
      final students = await AttendanceData.classStudents(cls);
      final tests = await AttendanceData.classTests(cls.id);
      if (!mounted) return;
      setState(() {
        _students = students;
        _tests = tests;
        _syncMarksControllers();
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
      Get.snackbar(
        'Results',
        'Could not load this class. Please check your connection.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> _editTest(ClassTest test) async {
    setState(() {
      _subjectController.text = test.subject;
      _testNameController.text = test.testName;
      _totalMarksController.text = '${test.totalMarks}';
      _testDate = test.testDate;
    });
    if (_testMode || _selectedClass == null) return;
    try {
      final marks = await AttendanceData.marksForTest(
        classId: _selectedClass!.id,
        subject: test.subject,
        testName: test.testName,
        testDate: test.testDate,
      );
      if (!mounted) return;
      setState(() => _syncMarksControllers(marks));
    } catch (_) {
      // Form keeps the test details; marks can be re-entered.
    }
  }

  Future<void> _togglePublished(ClassTest test, bool published) async {
    if (_testMode || _selectedClass == null) {
      setState(() {
        _tests = [
          for (final t in _tests)
            if (t.key == test.key)
              ClassTest(
                subject: t.subject,
                testName: t.testName,
                totalMarks: t.totalMarks,
                testDate: t.testDate,
                published: published,
                entries: t.entries,
              )
            else
              t,
        ];
      });
      return;
    }
    try {
      await AttendanceData.setTestPublished(
        classId: _selectedClass!.id,
        test: test,
        published: published,
      );
      await _loadClass();
      Get.snackbar(
        published ? 'Result published' : 'Result unpublished',
        published
            ? 'Students can now see ${test.subject} • ${test.testName}.'
            : '${test.subject} • ${test.testName} is hidden from students.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (_) {
      Get.snackbar(
        'Results',
        'Could not update this result. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> _save({required bool published}) async {
    final cls = _selectedClass;
    if (cls == null) return;
    final subject = _subjectController.text.trim();
    final testName = _testNameController.text.trim();
    final totalMarks = int.tryParse(_totalMarksController.text.trim());
    if (subject.isEmpty || testName.isEmpty) {
      Get.snackbar(
        'Results',
        'Please enter the subject and test name first.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    if (totalMarks == null || totalMarks <= 0) {
      Get.snackbar(
        'Results',
        'Total marks must be a number greater than zero.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    final obtained = <String, int>{};
    for (final student in _students) {
      final text = _marksControllers[student.id]?.text.trim() ?? '';
      if (text.isEmpty) continue;
      final value = int.tryParse(text);
      if (value == null || value < 0 || value > totalMarks) {
        Get.snackbar(
          'Results',
          'Marks for ${student.name} must be between 0 and $totalMarks.',
          snackPosition: SnackPosition.BOTTOM,
        );
        return;
      }
      obtained[student.id] = value;
    }
    if (obtained.isEmpty) {
      Get.snackbar(
        'Results',
        'Enter marks for at least one student first.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    if (_testMode) {
      Get.snackbar(
        published ? 'Result published' : 'Draft saved',
        '$subject • $testName saved for ${cls.name}.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    setState(() => _saving = true);
    try {
      await AttendanceData.saveResults(
        classId: cls.id,
        subject: subject,
        testName: testName,
        totalMarks: totalMarks,
        testDate: _testDate,
        obtainedByStudent: obtained,
        published: published,
      );
      if (!mounted) return;
      setState(() => _saving = false);
      Get.snackbar(
        published ? 'Result published' : 'Draft saved',
        published
            ? 'Students of ${cls.name} can now see $subject • $testName.'
            : '$subject • $testName is saved as a draft. '
                'Publish it when you are ready.',
        snackPosition: SnackPosition.BOTTOM,
      );
      await _loadClass();
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      Get.snackbar(
        'Results',
        'The result could not be saved. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AttendanceScaffold(
      title: 'Test Results',
      subtitle: 'Enter marks and publish to students ✦',
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(
                color: AppColors.results,
              ),
            )
          : !_tableReady
              ? const GlassEmptyState(
                  icon: Icons.storage_rounded,
                  title: 'One quick setup step',
                  subtitle:
                      'Run supabase/phase4_results.sql in the Supabase '
                      'SQL Editor once, then test results will open here.',
                  color: AppColors.results,
                )
              : _classes.isEmpty
                  ? const GlassEmptyState(
                      icon: Icons.meeting_room_rounded,
                      title: 'No classes assigned yet',
                      subtitle:
                          'Ask the Admin to assign you a class from '
                          'Assign Classes, then results will open here.',
                      color: AppColors.results,
                    )
                  : _content(),
    );
  }

  Widget _content() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(0, 10, 0, 28),
      children: [
        ClassChipsRow(
          classes: _classes,
          selectedId: _selectedClass?.id,
          color: AppColors.results,
          onSelected: (cls) {
            if (cls.id == _selectedClass?.id) return;
            setState(() => _selectedClass = cls);
            if (!_testMode) _loadClass();
          },
        ),
        const SizedBox(height: 14),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: GlassSummaryBand(
            title: _selectedClass?.name ?? 'Class',
            subtitle: 'Tests, marks and publishing',
            icon: Icons.assignment_turned_in_rounded,
            gradientColors: const [
              AppColors.results,
              AppColors.datesheet,
            ],
            stats: [
              GlassStat(
                icon: Icons.description_rounded,
                label: 'Tests',
                value: _tests.length,
              ),
              GlassStat(
                icon: Icons.publish_rounded,
                label: 'Published',
                value: _tests.where((t) => t.published).length,
              ),
              GlassStat(
                icon: Icons.groups_rounded,
                label: 'Students',
                value: _students.length,
              ),
            ],
          ),
        ),
        if (_tests.isNotEmpty) ...[
          const SizedBox(height: 18),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: SectionTitle(
              text: 'Existing Tests',
              color: AppColors.results,
            ),
          ),
          const SizedBox(height: 10),
          for (var i = 0; i < _tests.length; i++)
            StaggeredItem(
              index: i,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                child: _testRow(_tests[i]),
              ),
            ),
        ],
        const SizedBox(height: 18),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: SectionTitle(
            text: 'New / Edit Test',
            color: AppColors.results,
          ),
        ),
        const SizedBox(height: 10),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: FadeSlideIn(child: _formCard()),
        ),
      ],
    );
  }

  Widget _testRow(ClassTest test) {
    return PressScale(
      onTap: () => _editTest(test),
      child: SectionCard(
        padding: const EdgeInsets.fromLTRB(16, 13, 10, 13),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: AppColors.results.withOpacity(0.11),
                borderRadius: BorderRadius.circular(13),
              ),
              child: const Icon(
                Icons.description_rounded,
                color: AppColors.results,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${test.subject} • ${test.testName}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    '${DateFormat('d MMM yyyy').format(test.testDate)} • '
                    'out of ${test.totalMarks} • '
                    '${test.entries} students • tap to edit',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Switch(
                  value: test.published,
                  activeThumbColor: AppColors.results,
                  onChanged: (value) => _togglePublished(test, value),
                ),
                Text(
                  test.published ? 'Published' : 'Draft',
                  style: TextStyle(
                    color: test.published
                        ? AppColors.results
                        : AppColors.textSecondary,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _formCard() {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth > 560;
              final subjectField = _field(
                controller: _subjectController,
                label: 'Subject',
                hint: 'e.g. Mathematics',
                icon: Icons.menu_book_rounded,
              );
              final testField = _field(
                controller: _testNameController,
                label: 'Test name',
                hint: 'e.g. Chapter 3 Test',
                icon: Icons.description_rounded,
              );
              if (!wide) {
                return Column(
                  children: [
                    subjectField,
                    const SizedBox(height: 12),
                    testField,
                  ],
                );
              }
              return Row(
                children: [
                  Expanded(child: subjectField),
                  const SizedBox(width: 12),
                  Expanded(child: testField),
                ],
              );
            },
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _field(
                  controller: _totalMarksController,
                  label: 'Total marks',
                  hint: '50',
                  icon: Icons.numbers_rounded,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DateSelectorButton(
                  date: _testDate,
                  color: AppColors.results,
                  onChanged: (date) =>
                      setState(() => _testDate = date),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          const SectionTitle(
            text: 'Student Marks',
            color: AppColors.results,
          ),
          const SizedBox(height: 6),
          const Text(
            'Leave a student blank to skip them in this test.',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 12),
          if (_students.isEmpty)
            const Text(
              'No students in this class yet.',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
              ),
            )
          else
            for (var i = 0; i < _students.length; i++) ...[
              if (i > 0) const SizedBox(height: 10),
              _marksRow(_students[i]),
            ],
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: PressScale(
                  onTap: _saving ? null : () => _save(published: false),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      color: AppColors.results.withOpacity(0.09),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AppColors.results.withOpacity(0.30),
                      ),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.save_outlined,
                            size: 17, color: AppColors.results),
                        SizedBox(width: 7),
                        Flexible(
                          child: Text(
                            'Save Draft',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: AppColors.results,
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: PressScale(
                  onTap: _saving ? null : () => _save(published: true),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppColors.results, AppColors.datesheet],
                      ),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.results.withOpacity(0.32),
                          blurRadius: 14,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: _saving
                        ? const Center(
                            child: SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.4,
                                color: Colors.white,
                              ),
                            ),
                          )
                        : const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.publish_rounded,
                                  size: 17, color: Colors.white),
                              SizedBox(width: 7),
                              Flexible(
                                child: Text(
                                  'Publish Result',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _marksRow(StudentInfo student) {
    return Row(
      children: [
        StudentAvatar(
          student: student,
          size: 42,
          color: AppColors.results,
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                student.name.isEmpty ? 'Student' : student.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (student.roll.isNotEmpty)
                Text(
                  'Roll ${student.roll}',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        SizedBox(
          width: 86,
          child: TextField(
            controller: _marksControllers[student.id],
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
            decoration: InputDecoration(
              hintText: 'Marks',
              hintStyle: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
              ),
              filled: true,
              fillColor: AppColors.background,
              contentPadding: const EdgeInsets.symmetric(
                  horizontal: 10, vertical: 11),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(13),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(13),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(13),
                borderSide: const BorderSide(
                  color: AppColors.results,
                  width: 1.6,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      style: const TextStyle(
        color: AppColors.textPrimary,
        fontSize: 14,
        fontWeight: FontWeight.w600,
      ),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        labelStyle: const TextStyle(
          color: AppColors.textSecondary,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
        hintStyle: const TextStyle(
          color: AppColors.textSecondary,
          fontSize: 13,
        ),
        prefixIcon: Icon(icon, size: 19, color: AppColors.results),
        filled: true,
        fillColor: AppColors.background,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(
            color: AppColors.results,
            width: 1.6,
          ),
        ),
      ),
    );
  }
}
