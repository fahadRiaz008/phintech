import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phintech/teachers_app/utils/AppColors/app_colors.dart';
import 'package:phintech/widgets/attendance_data.dart';
import 'package:phintech/widgets/attendance_widgets.dart';
import 'package:phintech/widgets/glass_polish.dart';
import 'package:phintech/widgets/student_performance_screen.dart';

/// One class's attendance report for one day (Admin): every
/// student with their status pill. Tapping a student opens their
/// full performance screen.
///
/// [initialStudents]/[initialMarks] exist for widget tests.
class ClassAttendanceReportScreen extends StatefulWidget {
  final ClassInfo classInfo;
  final DateTime date;
  final List<StudentInfo>? initialStudents;
  final Map<String, String>? initialMarks;

  const ClassAttendanceReportScreen({
    super.key,
    required this.classInfo,
    required this.date,
    this.initialStudents,
    this.initialMarks,
  });

  @override
  State<ClassAttendanceReportScreen> createState() =>
      _ClassAttendanceReportScreenState();
}

class _ClassAttendanceReportScreenState
    extends State<ClassAttendanceReportScreen> {
  List<StudentInfo> _students = const [];
  Map<String, String> _marks = const {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    if (widget.initialStudents != null) {
      _students = widget.initialStudents!;
      _marks = widget.initialMarks ?? const {};
      _loading = false;
    } else {
      _load();
    }
  }

  Future<void> _load() async {
    try {
      final students =
          await AttendanceData.classStudents(widget.classInfo);
      final marks = await AttendanceData.marksForClassDate(
        widget.classInfo.id,
        widget.date,
      );
      if (!mounted) return;
      setState(() {
        _students = students;
        _marks = marks;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
      Get.snackbar(
        'Attendance',
        'Could not load this class report. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  int _count(String status) =>
      _marks.values.where((s) => s == status).length;

  @override
  Widget build(BuildContext context) {
    return AttendanceScaffold(
      title: '${widget.classInfo.name} Attendance',
      subtitle: '${prettyDate(widget.date)} ✦',
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(
                color: AppColors.attendance,
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
              children: [
                GlassSummaryBand(
                  title: widget.classInfo.name,
                  subtitle: prettyDate(widget.date),
                  icon: Icons.fact_check_rounded,
                  gradientColors: const [
                    AppColors.attendance,
                    AppColors.primary,
                  ],
                  stats: [
                    GlassStat(
                      icon: Icons.check_circle_rounded,
                      label: 'Present',
                      value: _count(kStatusPresent),
                    ),
                    GlassStat(
                      icon: Icons.cancel_rounded,
                      label: 'Absent',
                      value: _count(kStatusAbsent),
                    ),
                    GlassStat(
                      icon: Icons.schedule_rounded,
                      label: 'Leave',
                      value: _count(kStatusLeave),
                    ),
                    GlassStat(
                      icon: Icons.groups_rounded,
                      label: 'Students',
                      value: _students.length,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (_students.isEmpty)
                  const SectionCard(
                    child: GlassEmptyState(
                      icon: Icons.school_rounded,
                      title: 'No students in this class yet',
                      subtitle:
                          'Students admitted into this class will '
                          'appear here.',
                      color: AppColors.attendance,
                    ),
                  )
                else
                  for (var i = 0; i < _students.length; i++)
                    StaggeredItem(
                      index: i,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _studentRow(_students[i]),
                      ),
                    ),
              ],
            ),
    );
  }

  Widget _studentRow(StudentInfo student) {
    final status = _marks[student.id];
    return PressScale(
      onTap: () => Get.to(
        () => StudentPerformanceScreen(student: student),
      ),
      child: SectionCard(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            StudentAvatar(student: student, size: 46),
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
                  Text(
                    student.roll.isEmpty
                        ? student.className
                        : 'Roll ${student.roll} • ${student.className}',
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
            const SizedBox(width: 8),
            if (status != null)
              StatusPill(status: status)
            else
              const StatusPill(status: 'Not Marked'),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.textSecondary,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}
