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
      final results = await Future.wait<dynamic>([
        AttendanceData.classStudents(cls),
        AttendanceData.marksForClassDate(cls.id, _date),
      ]);
      final students = results[0] as List<StudentInfo>;
      final marks = results[1] as Map<String, String>;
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

  int _count(String status) => _marks.values.where((s) => s == status).length;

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
    return _ScreenShell(
      title: 'Attendance',
      subtitle: 'Mark your class for the day ✦',
      icon: Icons.fact_check_rounded,
      gradientColors: [
        AppColors.attendanceDeep,
        AppColors.attendance,
        AppColors.primary,
      ],
      bottomBar: (!_loading && _classes.isNotEmpty) ? _saveBar() : null,
      body: _loading
          ? Center(
              child: CircularProgressIndicator(color: AppColors.attendance),
            )
          : _classes.isEmpty
          ? GlassEmptyState(
              icon: Icons.meeting_room_rounded,
              title: 'No classes assigned yet',
              subtitle:
                  'Ask the Admin to assign you a class from '
                  'Assign Classes, then attendance will open here.',
              color: AppColors.attendance,
            )
          : _content(),
    );
  }

  Widget _content() {
    final compact = MediaQuery.sizeOf(context).width < 600;
    final present = _count(kStatusPresent);
    final absent = _count(kStatusAbsent);
    final leave = _count(kStatusLeave);
    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.fromLTRB(0, 4, 0, compact ? 13 : 20),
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
        SizedBox(height: compact ? 9 : 12),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: compact ? 14 : 16),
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
              SizedBox(width: compact ? 8 : 10),
              PressScale(
                onTap: _students.isEmpty ? null : _markAllPresent,
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: compact ? 12 : 14,
                    vertical: 11,
                  ),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF15803D), Color(0xFF1F7A44)],
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.fees.withOpacity(
                          compact ? 0.21 : 0.32,
                        ),
                        blurRadius: 12,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.done_all_rounded,
                        size: 16,
                        color: Colors.white,
                      ),
                      SizedBox(width: 6),
                      Text(
                        'Mark All Present',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: compact ? 12 : 13,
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
        SizedBox(height: compact ? 11 : 14),
        // Summary band + live class snapshot: side by side on
        // wide screens, stacked on mobile.
        Padding(
          padding: EdgeInsets.symmetric(horizontal: compact ? 14 : 16),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final band = GlassSummaryBand(
                title: _selectedClass?.name ?? 'Class',
                subtitle: prettyDate(_date),
                icon: Icons.fact_check_rounded,
                gradientColors: [
                  AppColors.attendanceDeep,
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
              );
              final snapshot = _snapshotCard(present, absent, leave);
              if (constraints.maxWidth < 900) {
                return Column(
                  children: [
                    band,
                    SizedBox(height: compact ? 9 : 12),
                    snapshot,
                  ],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 3, child: band),
                  SizedBox(width: compact ? 11 : 14),
                  Expanded(flex: 2, child: snapshot),
                ],
              );
            },
          ),
        ),
        SizedBox(height: compact ? 12 : 18),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: compact ? 14 : 16),
          child: Row(
            children: [
              const Expanded(child: SectionTitle(text: 'Mark Students')),
              if (_students.isNotEmpty)
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: compact ? 9 : 10,
                    vertical: compact ? 4 : 5,
                  ),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppColors.attendance.withOpacity(0.16),
                        AppColors.primary.withOpacity(0.10),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(compact ? 16 : 20),
                    border: Border.all(
                      color: AppColors.attendance.withOpacity(0.22),
                    ),
                  ),
                  child: Text(
                    '${_marks.length} / ${_students.length} done',
                    style: TextStyle(
                      color: AppColors.attendance,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
            ],
          ),
        ),
        SizedBox(height: compact ? 9 : 12),
        if (_students.isEmpty)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: compact ? 14 : 16),
            child: SectionCard(
              child: GlassEmptyState(
                icon: Icons.school_rounded,
                title: 'No students in this class yet',
                subtitle: 'Students admitted into this class will appear here.',
                color: AppColors.attendance,
              ),
            ),
          )
        else
          Padding(
            padding: EdgeInsets.symmetric(horizontal: compact ? 14 : 16),
            child: LayoutBuilder(
              builder: (context, constraints) {
                // 1 column mobile, 2 on tablet, 3 on wide web.
                final cols = constraints.maxWidth >= 980
                    ? 3
                    : constraints.maxWidth >= 620
                    ? 2
                    : 1;
                final gap = compact ? 9.0 : 12.0;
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
                          child: _studentRow(_students[i]),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
      ],
    );
  }

  /// Live snapshot: marking-progress ring + a stacked
  /// Present/Absent/Leave distribution bar with legend.
  Widget _snapshotCard(int present, int absent, int leave) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    final total = _students.length;
    final marked = _marks.length;
    final percent = total == 0 ? 0.0 : marked / total * 100;
    return FadeSlideIn(
      delay: const Duration(milliseconds: 90),
      child: SoftCard(
        tint: AppColors.attendance,
        padding: EdgeInsets.fromLTRB(
          compact ? 14 : 16,
          compact ? 11 : 14,
          compact ? 14 : 16,
          compact ? 11 : 14,
        ),
        child: Row(
          children: [
            PercentRing(percent: percent, size: 82, caption: 'Marked'),
            SizedBox(width: compact ? 12 : 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Class Snapshot',
                    maxLines: 1,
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
                    total == 0
                        ? 'No students in this class yet'
                        : marked == total
                        ? 'Everyone is marked — ready to save'
                        : '${total - marked} still to mark',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: compact ? 9 : 11),
                  _distributionBar(present, absent, leave, total),
                  SizedBox(height: compact ? 8 : 10),
                  Wrap(
                    spacing: compact ? 8 : 10,
                    runSpacing: 5,
                    children: [
                      _legendDot(kStatusPresent, present),
                      _legendDot(kStatusAbsent, absent),
                      _legendDot(kStatusLeave, leave),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _distributionBar(int present, int absent, int leave, int total) {
    // Unmarked remainder shows as the pale track segment.
    final unmarked = (total - present - absent - leave).clamp(0, total);
    Widget segment(int value, Color color) {
      if (value <= 0) return const SizedBox.shrink();
      return Expanded(
        flex: value,
        child: Container(
          height: 10,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color.lerp(color, Colors.white, AppColors.dark ? 0.08 : 0.22)!,
                color,
              ],
            ),
            borderRadius: BorderRadius.circular(6),
          ),
        ),
      );
    }

    if (total == 0) {
      return Container(
        height: 10,
        decoration: BoxDecoration(
          color: AppColors.border,
          borderRadius: BorderRadius.circular(6),
        ),
      );
    }
    return Row(
      children: [
        segment(present, statusColor(kStatusPresent)),
        if (present > 0 && (absent > 0 || leave > 0 || unmarked > 0))
          const SizedBox(width: 3),
        segment(absent, statusColor(kStatusAbsent)),
        if (absent > 0 && (leave > 0 || unmarked > 0)) const SizedBox(width: 3),
        segment(leave, statusColor(kStatusLeave)),
        if (leave > 0 && unmarked > 0) const SizedBox(width: 3),
        segment(unmarked, AppColors.border),
      ],
    );
  }

  Widget _legendDot(String status, int value) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    final color = statusColor(status);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          height: 8,
          width: 8,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(compact ? 0.29 : 0.45),
                blurRadius: 5,
                offset: const Offset(0, 2),
              ),
            ],
          ),
        ),
        const SizedBox(width: 5),
        Text(
          '$status $value',
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _studentRow(StudentInfo student) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    final status = _marks[student.id];
    final tint = status == null ? AppColors.attendance : statusColor(status);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
      padding: EdgeInsets.fromLTRB(
        compact ? 12 : 14,
        compact ? 10 : 12,
        compact ? 12 : 14,
        compact ? 10 : 12,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.white,
            AppColors.dark
                ? Color.alphaBlend(
                    tint.withOpacity(status == null ? 0.10 : 0.16),
                    AppColors.white,
                  )
                : tint.withOpacity(status == null ? 0.03 : 0.07),
          ],
        ),
        borderRadius: BorderRadius.circular(compact ? 18 : 22),
        border: Border.all(
          color: status == null ? AppColors.border : tint.withOpacity(0.35),
          width: status == null ? 1 : 1.3,
        ),
        boxShadow: [
          BoxShadow(
            color: tint.withOpacity(status == null ? 0.06 : 0.14),
            blurRadius: compact ? 10 : 16,
            offset: Offset(0, compact ? 4 : 7),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  StudentAvatar(student: student, size: 46, color: tint),
                  if (status != null)
                    Positioned(
                      right: -2,
                      bottom: -2,
                      child: Container(
                        height: 17,
                        width: 17,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Color.lerp(tint, Colors.white, 0.2)!,
                              tint,
                            ],
                          ),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                          boxShadow: [
                            BoxShadow(
                              color: tint.withOpacity(compact ? 0.29 : 0.45),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Icon(
                          statusIcon(status),
                          size: 10,
                          color: Colors.white,
                        ),
                      ),
                    ),
                ],
              ),
              SizedBox(width: compact ? 10 : 12),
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
                        fontSize: compact ? 13.5 : 14.5,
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
                          color: tint.withOpacity(0.10),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          'Roll ${student.roll}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: tint,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (status != null)
                StatusPill(status: status)
              else
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: compact ? 8 : 9,
                    vertical: compact ? 3 : 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(compact ? 16 : 20),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Text(
                    'Not marked',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(height: compact ? 9 : 12),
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

  Widget _statusButton(StudentInfo student, String option, String? current) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    final selected = current == option;
    final color = statusColor(option);
    return PressScale(
      onTap: () => _setStatus(student, option),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        padding: EdgeInsets.symmetric(vertical: compact ? 8 : 10),
        decoration: BoxDecoration(
          gradient: selected
              ? LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color.lerp(
                      color,
                      Colors.white,
                      AppColors.dark ? 0.06 : 0.18,
                    )!,
                    color,
                  ],
                )
              : null,
          color: selected ? null : color.withOpacity(0.07),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: selected ? color : color.withOpacity(0.25)),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: color.withOpacity(compact ? 0.22 : 0.34),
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
                  fontSize: compact ? 12 : 12.5,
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
    final compact = MediaQuery.sizeOf(context).width < 600;
    final marked = _marks.length;
    final total = _students.length;
    return FadeSlideIn(
      child: Container(
        padding: EdgeInsets.fromLTRB(
          compact ? 14 : 16,
          compact ? 10 : 12,
          compact ? 14 : 16,
          compact ? 12 : 16,
        ),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(compact ? 18 : 24),
          ),
          border: Border(top: BorderSide(color: AppColors.border)),
          boxShadow: [
            BoxShadow(
              color: AppColors.attendance.withOpacity(0.10),
              blurRadius: compact ? 12 : 18,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedPercentBar(
              percent: total == 0 ? 0 : marked / total * 100,
              height: 6,
            ),
            SizedBox(height: compact ? 9 : 11),
            LayoutBuilder(
              builder: (context, constraints) => Row(
                children: [
                  if (constraints.maxWidth >= 400) ...[
                    Container(
                      height: 38,
                      width: 38,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            AppColors.attendance.withOpacity(0.16),
                            AppColors.primary.withOpacity(0.10),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(13),
                        border: Border.all(
                          color: AppColors.attendance.withOpacity(0.20),
                        ),
                      ),
                      child: Icon(
                        Icons.fact_check_rounded,
                        size: 18,
                        color: AppColors.attendance,
                      ),
                    ),
                    SizedBox(width: compact ? 9 : 11),
                  ],
                  Expanded(
                    child: Text(
                      total == 0
                          ? 'No students to mark'
                          : '$marked of $total marked'
                                '${_dirty ? ' • unsaved changes' : ''}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: compact ? 12 : 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  SizedBox(width: compact ? 10 : 12),
                  Flexible(
                    child: PressScale(
                      onTap: (_saving || marked == 0) ? null : _save,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        padding: EdgeInsets.symmetric(
                          horizontal: compact ? 14 : 16,
                          vertical: compact ? 10 : 13,
                        ),
                        decoration: BoxDecoration(
                          gradient: marked == 0
                              ? null
                              : LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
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
                                    color: AppColors.attendance.withOpacity(
                                      0.34,
                                    ),
                                    blurRadius: compact ? 9 : 14,
                                    offset: Offset(0, compact ? 4 : 6),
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
                            : Row(
                                mainAxisSize: MainAxisSize.min,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.save_rounded,
                                    size: 17,
                                    color: Colors.white,
                                  ),
                                  SizedBox(width: 7),
                                  Flexible(
                                    child: Text(
                                      'Save Attendance',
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
            ),
          ],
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
  final Widget? bottomBar;

  const _ScreenShell({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.gradientColors,
    required this.body,
    this.bottomBar,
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
                if (bottomBar != null) bottomBar!,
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
