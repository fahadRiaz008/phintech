import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:phintech/teachers_app/utils/AppColors/app_colors.dart';
import 'package:phintech/widgets/animated_widgets.dart';
import 'package:phintech/widgets/attendance_data.dart';
import 'package:phintech/widgets/attendance_widgets.dart';
import 'package:phintech/widgets/glass_polish.dart';
import 'package:phintech/widgets/notifications_data.dart';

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
      if (published) {
        await NotificationsService.instance.notifyClass(
          classId: _selectedClass!.id,
          title: 'Result Published',
          body:
              '${test.subject} \u2022 ${test.testName} result is now '
              'available in your Results.',
          type: 'result',
        );
      }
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
      if (published) {
        await NotificationsService.instance.notifyClass(
          classId: cls.id,
          title: 'Result Published',
          body:
              '$subject \u2022 $testName result is now '
              'available in your Results.',
          type: 'result',
        );
      }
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
      gradientColors: [AppColors.results, AppColors.datesheet],
      body: _loading
          ? Center(child: CircularProgressIndicator(color: AppColors.results))
          : !_tableReady
          ? GlassEmptyState(
              icon: Icons.storage_rounded,
              title: 'One quick setup step',
              subtitle:
                  'Run supabase/phase4_results.sql in the Supabase '
                  'SQL Editor once, then test results will open here.',
              color: AppColors.results,
            )
          : _classes.isEmpty
          ? GlassEmptyState(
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
    final compact = MediaQuery.sizeOf(context).width < 600;
    final wide = MediaQuery.sizeOf(context).width >= 1024;
    final published = _tests.where((t) => t.published).length;
    // Class selector + summary band: fixed above the scroll area on
    // mobile/tablet (<1024), first items inside the scroll on web
    // (>=1024) so they move away with the list there.
    final classChips = ClassChipsRow(
      classes: _classes,
      selectedId: _selectedClass?.id,
      color: AppColors.results,
      onSelected: (cls) {
        if (cls.id == _selectedClass?.id) return;
        setState(() => _selectedClass = cls);
        if (!_testMode) _loadClass();
      },
    );
    final summaryBand = Padding(
      padding: EdgeInsets.symmetric(horizontal: compact ? 14 : 16),
      child: GlassSummaryBand(
        title: _selectedClass?.name ?? 'Class',
        subtitle: 'Tests, marks and publishing',
        icon: Icons.assignment_turned_in_rounded,
        gradientColors: [AppColors.results, AppColors.datesheet],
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
    );
    return Column(
      children: [
        if (!wide) ...[
          const SizedBox(height: 4),
          classChips,
          SizedBox(height: compact ? 11 : 14),
          summaryBand,
          SizedBox(height: compact ? 12 : 18),
        ],
        Expanded(
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            padding: EdgeInsets.fromLTRB(0, 4, 0, wide ? 420 : 28),
            children: [
              if (wide) ...[
                classChips,
                SizedBox(height: compact ? 11 : 14),
                summaryBand,
                SizedBox(height: compact ? 12 : 18),
              ],
              // Wide web: existing tests and the entry form sit side by
              // side so the whole width works; mobile stacks them.
              Padding(
                padding: EdgeInsets.symmetric(horizontal: compact ? 14 : 16),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    if (constraints.maxWidth < 1024) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _testsSection(),
                          SizedBox(height: compact ? 12 : 20),
                          _formSection(),
                        ],
                      );
                    }
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 5, child: _testsSection()),
                        SizedBox(width: compact ? 12 : 16),
                        Expanded(flex: 6, child: _formSection()),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _testsSection() {
    final compact = MediaQuery.sizeOf(context).width < 600;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: SectionTitle(
                text: 'Existing Tests',
                color: AppColors.results,
              ),
            ),
            if (_tests.isNotEmpty)
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: compact ? 9 : 10,
                  vertical: compact ? 4 : 5,
                ),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.results.withOpacity(0.16),
                      AppColors.datesheet.withOpacity(0.10),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(compact ? 16 : 20),
                  border: Border.all(
                    color: AppColors.results.withOpacity(0.22),
                  ),
                ),
                child: Text(
                  '${_tests.length} ${_tests.length == 1 ? 'test' : 'tests'}',
                  style: TextStyle(
                    color: AppColors.results,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
          ],
        ),
        SizedBox(height: compact ? 9 : 12),
        if (_tests.isEmpty)
          FadeSlideIn(
            child: SoftCard(
              tint: AppColors.results,
              padding: EdgeInsets.fromLTRB(
                compact ? 14 : 18,
                compact ? 14 : 22,
                compact ? 14 : 18,
                compact ? 14 : 22,
              ),
              child: Column(
                children: [
                  Container(
                    height: compact ? 52 : 64,
                    width: compact ? 52 : 64,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          AppColors.results.withOpacity(0.16),
                          AppColors.datesheet.withOpacity(0.08),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(compact ? 16 : 20),
                      border: Border.all(
                        color: AppColors.results.withOpacity(0.20),
                      ),
                    ),
                    child: Icon(
                      Icons.description_rounded,
                      color: AppColors.results,
                      size: 30,
                    ),
                  ),
                  SizedBox(height: compact ? 10 : 13),
                  Text(
                    'No tests yet',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: compact ? 14 : 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    'Enter your first test in the form and it will '
                    'appear here, ready to publish to students.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: compact ? 12 : 12.5,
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
    final compact = MediaQuery.sizeOf(context).width < 600;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(text: 'New / Edit Test', color: AppColors.results),
        SizedBox(height: compact ? 9 : 12),
        FadeSlideIn(child: _formCard()),
      ],
    );
  }

  Widget _testRow(ClassTest test) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    final color = SubjectColors.of(test.subject);
    return PressScale(
      onTap: () => _editTest(test),
      child: SoftCard(
        tint: color,
        padding: EdgeInsets.fromLTRB(
          compact ? 12 : 14,
          compact ? 10 : 13,
          12,
          compact ? 10 : 13,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: compact ? 40 : 46,
              height: compact ? 40 : 46,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [color, color.withOpacity(0.68)],
                ),
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(
                    color: color.withOpacity(compact ? 0.23 : 0.35),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Icon(
                SubjectColors.iconOf(test.subject),
                color: Colors.white,
                size: compact ? 19 : 22,
              ),
            ),
            SizedBox(width: compact ? 10 : 12),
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
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: compact ? 13.5 : 14.5,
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
                    style: TextStyle(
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
                  inactiveThumbColor: AppColors.dark
                      ? AppColors.textSecondary
                      : null,
                  inactiveTrackColor: AppColors.dark
                      ? AppColors.surfaceMuted
                      : null,
                  onChanged: (value) => _togglePublished(test, value),
                ),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: compact ? 7 : 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: test.published
                        ? AppColors.results.withOpacity(0.12)
                        : AppColors.draft.withOpacity(0.13),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    test.published ? 'Published' : 'Draft',
                    style: TextStyle(
                      color: test.published
                          ? AppColors.results
                          : AppColors.draft,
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
    final compact = MediaQuery.sizeOf(context).width < 600;
    return SoftCard(
      tint: AppColors.results,
      padding: EdgeInsets.fromLTRB(
        compact ? 14 : 16,
        compact ? 12 : 16,
        compact ? 14 : 16,
        compact ? 12 : 16,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 38,
                width: 38,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.results, AppColors.datesheet],
                  ),
                  borderRadius: BorderRadius.circular(13),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.results.withOpacity(compact ? 0.2 : 0.3),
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
              SizedBox(width: compact ? 9 : 11),
              Expanded(
                child: Text(
                  'Test Details',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: compact ? 14 : 15,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.2,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // Live subject colour preview as the teacher types.
              // Flexible + scaleDown: a long typed subject must
              // shrink the pill, never overflow the header row.
              Flexible(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: ValueListenableBuilder<TextEditingValue>(
                      valueListenable: _subjectController,
                      builder: (context, value, _) {
                        final subject = value.text.trim();
                        if (subject.isEmpty) {
                          return Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: compact ? 9 : 10,
                              vertical: compact ? 4 : 5,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.background,
                              borderRadius: BorderRadius.circular(
                                compact ? 16 : 20,
                              ),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Text(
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
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: compact ? 11 : 14),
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
                    SizedBox(height: compact ? 9 : 12),
                    testField,
                  ],
                );
              }
              return Row(
                children: [
                  Expanded(child: subjectField),
                  SizedBox(width: compact ? 10 : 12),
                  Expanded(child: testField),
                ],
              );
            },
          ),
          SizedBox(height: compact ? 9 : 12),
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
              SizedBox(width: compact ? 10 : 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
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
          SizedBox(height: compact ? 12 : 20),
          SectionTitle(text: 'Student Marks', color: AppColors.results),
          const SizedBox(height: 6),
          Text(
            'Leave a student blank to skip them in this test.',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: compact ? 9 : 12),
          if (_students.isEmpty)
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(
                horizontal: compact ? 14 : 16,
                vertical: compact ? 15 : 18,
              ),
              decoration: BoxDecoration(
                color: AppColors.results.withOpacity(0.05),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.results.withOpacity(0.16)),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.school_rounded,
                    color: AppColors.results,
                    size: compact ? 18 : 20,
                  ),
                  SizedBox(width: compact ? 8 : 10),
                  Expanded(
                    child: Text(
                      'No students in this class yet.',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: compact ? 12 : 13,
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
                final gap = compact ? 8.0 : 10.0;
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
          SizedBox(height: compact ? 12 : 20),
          Row(
            children: [
              Expanded(
                child: PressScale(
                  onTap: _saving ? null : () => _save(published: false),
                  child: Container(
                    padding: EdgeInsets.symmetric(vertical: compact ? 11 : 14),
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
                    child: Row(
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
                              fontSize: compact ? 13.5 : 14,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(width: compact ? 10 : 12),
              Expanded(
                child: PressScale(
                  onTap: _saving ? null : () => _save(published: true),
                  child: Container(
                    padding: EdgeInsets.symmetric(vertical: compact ? 11 : 14),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [AppColors.results, AppColors.datesheet],
                      ),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.results.withOpacity(
                            compact ? 0.22 : 0.34,
                          ),
                          blurRadius: compact ? 9 : 14,
                          offset: Offset(0, compact ? 4 : 6),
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
                        : Row(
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
                                    fontSize: compact ? 13.5 : 14,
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
    final compact = MediaQuery.sizeOf(context).width < 600;
    final controller = _marksControllers[student.id];
    return Container(
      padding: EdgeInsets.fromLTRB(12, compact ? 8 : 10, 12, compact ? 8 : 10),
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
              SizedBox(width: compact ? 9 : 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      student.name.isEmpty ? 'Student' : student.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: compact ? 12.5 : 13.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.2,
                      ),
                    ),
                    const SizedBox(height: 3),
                    if (student.roll.isNotEmpty)
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: compact ? 6 : 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.results.withOpacity(0.10),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          'Roll ${student.roll}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: AppColors.results,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              SizedBox(width: compact ? 8 : 10),
              SizedBox(
                width: 84,
                child: TextField(
                  controller: controller,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: compact ? 13.5 : 14,
                    fontWeight: FontWeight.w800,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Marks',
                    hintStyle: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: compact ? 12 : 12.5,
                      fontWeight: FontWeight.w500,
                    ),
                    filled: true,
                    fillColor: AppColors.dark
                        ? AppColors.inputFill
                        : AppColors.white,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 11,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(13),
                      borderSide: BorderSide(color: AppColors.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(13),
                      borderSide: BorderSide(color: AppColors.border),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(13),
                      borderSide: BorderSide(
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
                  padding: EdgeInsets.only(top: compact ? 8 : 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: AnimatedPercentBar(
                          percent: percent,
                          color: color,
                          height: 7,
                        ),
                      ),
                      SizedBox(width: compact ? 8 : 10),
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
      style: TextStyle(
        color: AppColors.textPrimary,
        fontSize: 14,
        fontWeight: FontWeight.w600,
      ),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        labelStyle: TextStyle(
          color: AppColors.textSecondary,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
        hintStyle: TextStyle(color: AppColors.textSecondary, fontSize: 13),
        prefixIcon: Icon(icon, size: 19, color: AppColors.results),
        filled: true,
        fillColor: AppColors.dark ? AppColors.inputFill : AppColors.background,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 13,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color: AppColors.results, width: 1.6),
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
    final compact = MediaQuery.sizeOf(context).width < 600;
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
                  padding: EdgeInsets.fromLTRB(
                    compact ? 14 : 16,
                    compact ? 11 : 14,
                    compact ? 14 : 16,
                    compact ? 10 : 12,
                  ),
                  child: _gradientHeader(compact),
                ),
                Expanded(child: body),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _gradientHeader(bool compact) {
    return FadeSlideIn(
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: gradientColors,
          ),
          borderRadius: BorderRadius.circular(compact ? 18 : 24),
          boxShadow: [
            BoxShadow(
              color: gradientColors.first.withOpacity(compact ? 0.18 : 0.28),
              blurRadius: compact ? 13 : 20,
              offset: Offset(0, compact ? 5 : 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(compact ? 18 : 24),
          child: Stack(
            children: [
              Positioned(top: -46, right: -16, child: _circle(124, 0.10)),
              Positioned(bottom: -56, left: 56, child: _circle(104, 0.07)),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  12,
                  compact ? 11 : 14,
                  compact ? 12 : 14,
                  compact ? 11 : 14,
                ),
                child: Row(
                  children: [
                    PressScale(
                      onTap: () => Get.back(),
                      child: Container(
                        height: compact ? 40 : 44,
                        width: compact ? 40 : 44,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.16),
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.22),
                          ),
                        ),
                        child: Icon(
                          Icons.arrow_back_rounded,
                          color: Colors.white,
                          size: compact ? 19 : 21,
                        ),
                      ),
                    ),
                    SizedBox(width: compact ? 10 : 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: compact ? 17.5 : 19,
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
                    SizedBox(width: compact ? 8 : 10),
                    Container(
                      height: compact ? 40 : 46,
                      width: compact ? 40 : 46,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.16),
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.22),
                        ),
                      ),
                      child: Icon(
                        icon,
                        color: Colors.white,
                        size: compact ? 20 : 23,
                      ),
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
