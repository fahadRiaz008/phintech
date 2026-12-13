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
    return _ScreenShell(
      title: 'Test Results',
      subtitle: 'Enter marks and publish to students ✦',
      icon: Icons.assignment_turned_in_rounded,
      gradientColors: const [AppColors.results, AppColors.datesheet],
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.results),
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
    final published = _tests.where((t) => t.published).length;
    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(0, 4, 0, 28),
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
            gradientColors: const [AppColors.results, AppColors.datesheet],
            stats: [
              GlassStat(
                icon: Icons.description_rounded,
                label: 'Tests',
                value: _tests.length,
              ),
              GlassStat(
                icon: Icons.publish_rounded,
                label: 'Published',
                value: published,
              ),
              GlassStat(
                icon: Icons.edit_note_rounded,
                label: 'Drafts',
                value: _tests.length - published,
              ),
              GlassStat(
                icon: Icons.groups_rounded,
                label: 'Students',
                value: _students.length,
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        // Wide web: existing tests and the entry form sit side by
        // side so the whole width works; mobile stacks them.
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 1024) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _testsSection(),
                    const SizedBox(height: 20),
                    _formSection(),
                  ],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 5, child: _testsSection()),
                  const SizedBox(width: 16),
                  Expanded(flex: 6, child: _formSection()),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _testsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Expanded(
              child: SectionTitle(
                text: 'Existing Tests',
                color: AppColors.results,
              ),
            ),
            if (_tests.isNotEmpty)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.results.withOpacity(0.16),
                      AppColors.datesheet.withOpacity(0.10),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppColors.results.withOpacity(0.22),
                  ),
                ),
                child: Text(
                  '${_tests.length} ${_tests.length == 1 ? 'test' : 'tests'}',
                  style: const TextStyle(
                    color: AppColors.results,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        if (_tests.isEmpty)
          FadeSlideIn(
            child: SoftCard(
              tint: AppColors.results,
              padding: const EdgeInsets.fromLTRB(18, 22, 18, 22),
              child: Column(
                children: [
                  Container(
                    height: 64,
                    width: 64,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          AppColors.results.withOpacity(0.16),
                          AppColors.datesheet.withOpacity(0.08),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AppColors.results.withOpacity(0.20),
                      ),
                    ),
                    child: const Icon(
                      Icons.description_rounded,
                      color: AppColors.results,
                      size: 30,
                    ),
                  ),
                  const SizedBox(height: 13),
                  const Text(
                    'No tests yet',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 5),
                  const Text(
                    'Enter your first test in the form and it will '
                    'appear here, ready to publish to students.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12.5,
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          for (var i = 0; i < _tests.length; i++)
            StaggeredItem(
              index: i,
              child: Padding(
                padding: EdgeInsets.only(
                  bottom: i == _tests.length - 1 ? 0 : 10,
                ),
                child: _testRow(_tests[i]),
              ),
            ),
      ],
    );
  }

  Widget _formSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionTitle(text: 'New / Edit Test', color: AppColors.results),
        const SizedBox(height: 12),
        FadeSlideIn(child: _formCard()),
      ],
    );
  }

  Widget _testRow(ClassTest test) {
    final color = SubjectColors.of(test.subject);
    return PressScale(
      onTap: () => _editTest(test),
      child: SoftCard(
        tint: color,
        padding: const EdgeInsets.fromLTRB(14, 13, 12, 13),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [color, color.withOpacity(0.68)],
                ),
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(
                    color: color.withOpacity(0.35),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Icon(
                SubjectColors.iconOf(test.subject),
                color: Colors.white,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: SubjectPill(subject: test.subject),
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    test.testName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.2,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${DateFormat('d MMM yyyy').format(test.testDate)} • '
                    'out of ${test.totalMarks} • '
                    '${test.entries} students',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.edit_rounded, size: 12, color: color),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          'Tap to edit marks',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: color,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Switch(
                  value: test.published,
                  activeThumbColor: AppColors.results,
                  onChanged: (value) => _togglePublished(test, value),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: test.published
                        ? AppColors.results.withOpacity(0.12)
                        : const Color(0xFFF59E0B).withOpacity(0.13),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    test.published ? 'Published' : 'Draft',
                    style: TextStyle(
                      color: test.published
                          ? AppColors.results
                          : const Color(0xFFF59E0B),
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                    ),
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
    return SoftCard(
      tint: AppColors.results,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 38,
                width: 38,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.results, AppColors.datesheet],
                  ),
                  borderRadius: BorderRadius.circular(13),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.results.withOpacity(0.30),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.edit_note_rounded,
                  color: Colors.white,
                  size: 19,
                ),
              ),
              const SizedBox(width: 11),
              const Expanded(
                child: Text(
                  'Test Details',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.2,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // Live subject colour preview as the teacher types.
              ValueListenableBuilder<TextEditingValue>(
                valueListenable: _subjectController,
                builder: (context, value, _) {
                  final subject = value.text.trim();
                  if (subject.isEmpty) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: const Text(
                        'Subject',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    );
                  }
                  return SubjectPill(subject: subject);
                },
              ),
            ],
          ),
          const SizedBox(height: 14),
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _field(
                  controller: _totalMarksController,
                  label: 'Total marks',
                  hint: '50',
                  icon: Icons.numbers_rounded,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(left: 4, bottom: 6),
                      child: Text(
                        'Test date',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: double.infinity,
                      child: DateSelectorButton(
                        date: _testDate,
                        color: AppColors.results,
                        onChanged: (date) => setState(() => _testDate = date),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const SectionTitle(text: 'Student Marks', color: AppColors.results),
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
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
              decoration: BoxDecoration(
                color: AppColors.results.withOpacity(0.05),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.results.withOpacity(0.16)),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.school_rounded,
                    color: AppColors.results,
                    size: 20,
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'No students in this class yet.',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            )
          else
            LayoutBuilder(
              builder: (context, constraints) {
                // Two marks columns when the form is wide enough.
                final cols = constraints.maxWidth >= 540 ? 2 : 1;
                final gap = 10.0;
                final width = (constraints.maxWidth - gap * (cols - 1)) / cols;
                return Wrap(
                  spacing: gap,
                  runSpacing: gap,
                  children: [
                    for (var i = 0; i < _students.length; i++)
                      SizedBox(
                        width: width,
                        child: StaggeredItem(
                          index: i,
                          child: _marksRow(_students[i]),
                        ),
                      ),
                  ],
                );
              },
            ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: PressScale(
                  onTap: _saving ? null : () => _save(published: false),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppColors.results.withOpacity(0.12),
                          AppColors.datesheet.withOpacity(0.07),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AppColors.results.withOpacity(0.30),
                      ),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.save_outlined,
                          size: 17,
                          color: AppColors.results,
                        ),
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
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [AppColors.results, AppColors.datesheet],
                      ),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.results.withOpacity(0.34),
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
                              Icon(
                                Icons.publish_rounded,
                                size: 17,
                                color: Colors.white,
                              ),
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
    final controller = _marksControllers[student.id];
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.background, AppColors.results.withOpacity(0.045)],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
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
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      student.name.isEmpty ? 'Student' : student.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.2,
                      ),
                    ),
                    const SizedBox(height: 3),
                    if (student.roll.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.results.withOpacity(0.10),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          'Roll ${student.roll}',
                          style: const TextStyle(
                            color: AppColors.results,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                width: 84,
                child: TextField(
                  controller: controller,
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
                    fillColor: AppColors.white,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 11,
                    ),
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
          ),
          // Live percentage bar (display only — validation on
          // save is unchanged).
          if (controller != null)
            AnimatedBuilder(
              animation: Listenable.merge([
                controller,
                _totalMarksController,
                _subjectController,
              ]),
              builder: (context, _) {
                final obtained = int.tryParse(controller.text.trim());
                final total = int.tryParse(_totalMarksController.text.trim());
                if (obtained == null || total == null || total <= 0) {
                  return const SizedBox.shrink();
                }
                final percent = (obtained / total * 100).clamp(0.0, 100.0);
                final color = SubjectColors.of(_subjectController.text.trim());
                return Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: AnimatedPercentBar(
                          percent: percent,
                          color: color,
                          height: 7,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        '${percent.round()}%',
                        style: TextStyle(
                          color: color,
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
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
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 13,
        ),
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
          borderSide: const BorderSide(color: AppColors.results, width: 1.6),
        ),
      ),
    );
  }
}

/// Modern gradient inner-screen shell: gradient header with a
/// glass back tile, centred max-width content on wide screens.
/// (Mirrors ModernInnerHeader's look without its infinite
/// GentleFloat loop, so widget tests can pumpAndSettle.)
class _ScreenShell extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final List<Color> gradientColors;
  final Widget body;

  const _ScreenShell({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.gradientColors,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.of(context).size.width >= 1024;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: wide ? 1160 : 980),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                  child: _gradientHeader(),
                ),
                Expanded(child: body),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _gradientHeader() {
    return FadeSlideIn(
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: gradientColors,
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: gradientColors.first.withOpacity(0.28),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Stack(
            children: [
              Positioned(top: -46, right: -16, child: _circle(124, 0.10)),
              Positioned(bottom: -56, left: 56, child: _circle(104, 0.07)),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 14, 14, 14),
                child: Row(
                  children: [
                    PressScale(
                      onTap: () => Get.back(),
                      child: Container(
                        height: 44,
                        width: 44,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.16),
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.22),
                          ),
                        ),
                        child: const Icon(
                          Icons.arrow_back_rounded,
                          color: Colors.white,
                          size: 21,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 19,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.3,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.85),
                              fontSize: 11.5,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      height: 46,
                      width: 46,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.16),
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.22),
                        ),
                      ),
                      child: Icon(icon, color: Colors.white, size: 23),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _circle(double size, double opacity) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withOpacity(opacity),
      ),
    );
  }
}
