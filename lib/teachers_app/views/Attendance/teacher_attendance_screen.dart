import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phintech/teachers_app/utils/AppColors/app_colors.dart';
import 'package:phintech/widgets/animated_widgets.dart';
import 'package:phintech/widgets/attendance_data.dart';
import 'package:phintech/widgets/attendance_widgets.dart';
import 'package:phintech/widgets/glass_polish.dart';

/// Teacher attendance marking: pick an assigned class and a date,
/// tap Present / Absent / Leave for every student, then Save.
/// Saving upserts into the `attendance` table, so the same day can
/// be re-opened and edited, and the Admin report updates at once.
///
/// The `initial*` parameters exist for widget tests; in the app
/// everything loads from Supabase.
class TeacherAttendanceScreen extends StatefulWidget {
  final List<ClassInfo>? initialClasses;
  final List<StudentInfo>? initialStudents;
  final Map<String, String>? initialMarks;

  const TeacherAttendanceScreen({
    super.key,
    this.initialClasses,
    this.initialStudents,
    this.initialMarks,
  });

  @override
  State<TeacherAttendanceScreen> createState() =>
      _TeacherAttendanceScreenState();
}

class _TeacherAttendanceScreenState extends State<TeacherAttendanceScreen> {
  List<ClassInfo> _classes = const [];
  ClassInfo? _selectedClass;
  DateTime _date = DateTime.now();
  List<StudentInfo> _students = const [];
  Map<String, String> _marks = {};
  bool _loading = true;
  bool _saving = false;
  bool _dirty = false;

  bool get _testMode => widget.initialClasses != null;

  @override
  void initState() {
    super.initState();
    if (_testMode) {
      _classes = widget.initialClasses!;
      _selectedClass = _classes.isEmpty ? null : _classes.first;
      _students = widget.initialStudents ?? const [];
      _marks = Map.of(widget.initialMarks ?? const {});
      _loading = false;
    } else {
      _loadClasses();
    }
  }

  Future<void> _loadClasses() async {
    try {
      final classes = await AttendanceData.myAssignedClasses();
      if (!mounted) return;
      setState(() {
        _classes = classes;
        _selectedClass = classes.isEmpty ? null : classes.first;
      });
      if (_selectedClass != null) await _loadClassDay();
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _loadClassDay() async {
    final cls = _selectedClass;
    if (cls == null) {
      setState(() => _loading = false);
      return;
    }
    setState(() => _loading = true);
    try {
      final students = await AttendanceData.classStudents(cls);
      final marks =
          await AttendanceData.marksForClassDate(cls.id, _date);
      if (!mounted) return;
      setState(() {
        _students = students;
        _marks = Map.of(marks);
        _dirty = false;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
      Get.snackbar(
        'Attendance',
        'Could not load this class. Please check your connection.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  int _count(String status) =>
      _marks.values.where((s) => s == status).length;

  void _setStatus(StudentInfo student, String status) {
    setState(() {
      _marks[student.id] = status;
      _dirty = true;
    });
  }

  void _markAllPresent() {
    setState(() {
      for (final student in _students) {
        _marks[student.id] = kStatusPresent;
      }
      _dirty = true;
    });
  }

  Future<void> _save() async {
    final cls = _selectedClass;
    if (cls == null || _marks.isEmpty) return;
    if (_testMode) {
      setState(() => _dirty = false);
      Get.snackbar(
        'Attendance saved',
        '${cls.name} attendance for ${prettyDate(_date)} is saved.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    setState(() => _saving = true);
    try {
      await AttendanceData.saveAttendance(
        classId: cls.id,
        date: _date,
        marks: _marks,
      );
      if (!mounted) return;
      setState(() {
        _saving = false;
        _dirty = false;
      });
      Get.snackbar(
        'Attendance saved',
        '${cls.name} attendance for ${prettyDate(_date)} is saved. '
            'The Admin can see it in the Attendance report.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      Get.snackbar(
        'Attendance',
        'The attendance could not be saved. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AttendanceScaffold(
      title: 'Attendance',
      subtitle: 'Mark your class for the day ✦',
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(
                color: AppColors.attendance,
              ),
            )
          : _classes.isEmpty
              ? const GlassEmptyState(
                  icon: Icons.meeting_room_rounded,
                  title: 'No classes assigned yet',
                  subtitle:
                      'Ask the Admin to assign you a class from '
                      'Assign Classes, then attendance will open here.',
                  color: AppColors.attendance,
                )
              : Column(
                  children: [
                    Expanded(child: _content()),
                    _saveBar(),
                  ],
                ),
    );
  }

  Widget _content() {
    final present = _count(kStatusPresent);
    final absent = _count(kStatusAbsent);
    final leave = _count(kStatusLeave);
    return ListView(
      padding: const EdgeInsets.fromLTRB(0, 10, 0, 18),
      children: [
        ClassChipsRow(
          classes: _classes,
          selectedId: _selectedClass?.id,
          onSelected: (cls) {
            if (cls.id == _selectedClass?.id) return;
            setState(() => _selectedClass = cls);
            if (!_testMode) _loadClassDay();
          },
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Expanded(
                child: DateSelectorButton(
                  date: _date,
                  onChanged: (date) {
                    setState(() => _date = date);
                    if (!_testMode) _loadClassDay();
                  },
                ),
              ),
              const SizedBox(width: 10),
              PressScale(
                onTap: _students.isEmpty ? null : _markAllPresent,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 11),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.fees, Color(0xFF1F7A44)],
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.fees.withOpacity(0.30),
                        blurRadius: 12,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.done_all_rounded,
                          size: 16, color: Colors.white),
                      SizedBox(width: 6),
                      Text(
                        'All Present',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: GlassSummaryBand(
            title: _selectedClass?.name ?? 'Class',
            subtitle: prettyDate(_date),
            icon: Icons.fact_check_rounded,
            gradientColors: const [
              AppColors.attendance,
              AppColors.primary,
            ],
            stats: [
              GlassStat(
                icon: Icons.check_circle_rounded,
                label: 'Present',
                value: present,
              ),
              GlassStat(
                icon: Icons.cancel_rounded,
                label: 'Absent',
                value: absent,
              ),
              GlassStat(
                icon: Icons.schedule_rounded,
                label: 'Leave',
                value: leave,
              ),
              GlassStat(
                icon: Icons.groups_rounded,
                label: 'Students',
                value: _students.length,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (_students.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: SectionCard(
              child: GlassEmptyState(
                icon: Icons.school_rounded,
                title: 'No students in this class yet',
                subtitle:
                    'Students admitted into this class will appear here.',
                color: AppColors.attendance,
              ),
            ),
          )
        else
          for (var i = 0; i < _students.length; i++)
            StaggeredItem(
              index: i,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                child: _studentRow(_students[i]),
              ),
            ),
      ],
    );
  }

  Widget _studentRow(StudentInfo student) {
    final status = _marks[student.id];
    return SectionCard(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              StudentAvatar(student: student, size: 44),
              const SizedBox(width: 12),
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
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (student.roll.isNotEmpty)
                      Text(
                        'Roll ${student.roll}',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                  ],
                ),
              ),
              if (status != null) StatusPill(status: status),
            ],
          ),
          const SizedBox(height: 11),
          Row(
            children: [
              for (final option in kAttendanceStatuses) ...[
                if (option != kAttendanceStatuses.first)
                  const SizedBox(width: 8),
                Expanded(child: _statusButton(student, option, status)),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _statusButton(
    StudentInfo student,
    String option,
    String? current,
  ) {
    final selected = current == option;
    final color = statusColor(option);
    return PressScale(
      onTap: () => _setStatus(student, option),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(vertical: 9),
        decoration: BoxDecoration(
          gradient: selected
              ? LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color.lerp(color, Colors.white, 0.15)!,
                    color,
                  ],
                )
              : null,
          color: selected ? null : color.withOpacity(0.07),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? color : color.withOpacity(0.25),
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: color.withOpacity(0.30),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              statusIcon(option),
              size: 15,
              color: selected ? Colors.white : color,
            ),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                option,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: selected ? Colors.white : color,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _saveBar() {
    final marked = _marks.length;
    final total = _students.length;
    return FadeSlideIn(
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
        decoration: BoxDecoration(
          color: AppColors.white,
          border: const Border(top: BorderSide(color: AppColors.border)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 14,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                total == 0
                    ? 'No students to mark'
                    : '$marked of $total marked'
                        '${_dirty ? ' • unsaved changes' : ''}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: 12),
            PressScale(
              onTap: (_saving || marked == 0) ? null : _save,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                padding: const EdgeInsets.symmetric(
                    horizontal: 22, vertical: 13),
                decoration: BoxDecoration(
                  gradient: marked == 0
                      ? null
                      : const LinearGradient(
                          colors: [
                            AppColors.attendance,
                            AppColors.primary,
                          ],
                        ),
                  color: marked == 0 ? AppColors.border : null,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: marked == 0
                      ? null
                      : [
                          BoxShadow(
                            color: AppColors.attendance.withOpacity(0.32),
                            blurRadius: 14,
                            offset: const Offset(0, 6),
                          ),
                        ],
                ),
                child: _saving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.4,
                          color: Colors.white,
                        ),
                      )
                    : const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.save_rounded,
                              size: 17, color: Colors.white),
                          SizedBox(width: 7),
                          Text(
                            'Save Attendance',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
