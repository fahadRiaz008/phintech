import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phintech/teachers_app/utils/AppColors/app_colors.dart';
import 'package:phintech/widgets/animated_widgets.dart';
import 'package:phintech/widgets/attendance_data.dart';
import 'package:phintech/widgets/attendance_widgets.dart';
import 'package:phintech/widgets/glass_polish.dart';
import 'package:phintech/widgets/student_performance_screen.dart';
import 'package:phintech/widgets/web_layout.dart';

/// One class's attendance report for one day (Admin): gradient
/// header, present-% ring with Present/Absent/Leave KPI tiles and
/// a status distribution bar, then every student as a
/// colour-coded card with an elevated status pill. Tapping a
/// student opens their full performance screen. On web the
/// student cards flow into a multi-column grid.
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
      final students = await AttendanceData.classStudents(widget.classInfo);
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

  int _count(String status) => _marks.values.where((s) => s == status).length;

  int get _unmarked => _students.length - _marks.length < 0
      ? 0
      : _students.length - _marks.length;

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width >= kWebBreakpoint
                  ? 1280
                  : 980,
            ),
            child: _loading
                ? Center(
                    child: CircularProgressIndicator(
                      color: AppColors.attendance,
                    ),
                  )
                : LayoutBuilder(
                    builder: (context, constraints) {
                      final width = constraints.maxWidth;
                      final columns = width >= 1180
                          ? 3
                          : width >= 760
                          ? 2
                          : 1;
                      return ListView(
                        padding: EdgeInsets.fromLTRB(
                          compact ? 14 : 16,
                          compact ? 11 : 14,
                          compact ? 14 : 16,
                          28,
                        ),
                        children: [
                          ModernInnerHeader(
                            title: '${widget.classInfo.name} Attendance',
                            subtitle: prettyDate(widget.date),
                            icon: Icons.fact_check_rounded,
                            gradientColors: [
                              AppColors.attendance,
                              AppColors.primary,
                            ],
                            onBack: () => Get.back(),
                          ),
                          SizedBox(height: compact ? 12 : 16),
                          _summaryCard(width),
                          SizedBox(height: compact ? 14 : 22),
                          _sectionHeader(),
                          SizedBox(height: compact ? 9 : 12),
                          if (_students.isEmpty)
                            SoftCard(
                              tint: AppColors.attendance,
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
                            _studentGrid(width, columns),
                        ],
                      );
                    },
                  ),
          ),
        ),
      ),
    );
  }

  /// Ring + status KPI tiles + animated distribution bar.
  Widget _summaryCard(double width) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    final total = _students.length;
    final present = _count(kStatusPresent);
    final percent = total == 0 ? 0.0 : present / total * 100;
    double share(int v) => total == 0 ? 0 : v / total * 100;

    return FadeSlideIn(
      delay: const Duration(milliseconds: 100),
      child: SoftCard(
        tint: AppColors.attendance,
        padding: EdgeInsets.fromLTRB(
          compact ? 14 : 18,
          compact ? 12 : 16,
          compact ? 14 : 18,
          compact ? 12 : 16,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: SectionTitle(
                    text:
                        '${widget.classInfo.name} • ${prettyDate(widget.date)}',
                  ),
                ),
                Flexible(
                  child: _elevatedPill(
                    '$total students',
                    AppColors.primary,
                    icon: Icons.groups_rounded,
                  ),
                ),
              ],
            ),
            SizedBox(height: compact ? 12 : 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                PercentRing(
                  percent: percent,
                  size: width >= 760 ? 132 : 108,
                  caption: 'Present',
                ),
                SizedBox(width: compact ? 12 : 16),
                Expanded(
                  child: Column(
                    children: [
                      _StatusKpiTile(
                        status: kStatusPresent,
                        value: present,
                        percent: share(present),
                      ),
                      const SizedBox(height: 9),
                      _StatusKpiTile(
                        status: kStatusAbsent,
                        value: _count(kStatusAbsent),
                        percent: share(_count(kStatusAbsent)),
                      ),
                      const SizedBox(height: 9),
                      _StatusKpiTile(
                        status: kStatusLeave,
                        value: _count(kStatusLeave),
                        percent: share(_count(kStatusLeave)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: compact ? 12 : 16),
            _distributionBar(),
          ],
        ),
      ),
    );
  }

  /// Stacked Present/Absent/Leave/Unmarked bar with legend.
  Widget _distributionBar() {
    final compact = MediaQuery.sizeOf(context).width < 600;
    final segments = <(String, int, Color)>[
      (kStatusPresent, _count(kStatusPresent), statusColor(kStatusPresent)),
      (kStatusAbsent, _count(kStatusAbsent), statusColor(kStatusAbsent)),
      (kStatusLeave, _count(kStatusLeave), statusColor(kStatusLeave)),
      ('Unmarked', _unmarked, AppColors.border),
    ];
    final total = _students.length;
    return Container(
      padding: EdgeInsets.fromLTRB(
        compact ? 12 : 14,
        compact ? 10 : 12,
        compact ? 12 : 14,
        compact ? 10 : 12,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.attendance.withOpacity(0.08),
            AppColors.primary.withOpacity(0.04),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.attendance.withOpacity(0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: SizedBox(
              height: 12,
              child: total == 0
                  ? Container(color: AppColors.border.withOpacity(0.6))
                  : TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: 1),
                      duration: const Duration(milliseconds: 900),
                      curve: Curves.easeOutCubic,
                      builder: (context, t, _) {
                        return Row(
                          children: [
                            for (final (_, count, color) in segments)
                              if (count > 0)
                                Expanded(
                                  flex: (count * 1000 * t).round().clamp(
                                    1,
                                    1 << 30,
                                  ),
                                  child: Container(
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          Color.lerp(
                                            color,
                                            Colors.white,
                                            0.22,
                                          )!,
                                          color,
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                            if (t < 1)
                              Expanded(
                                flex: ((1 - t) * 1000).round().clamp(
                                  1,
                                  1 << 30,
                                ),
                                child: Container(
                                  color: AppColors.border.withOpacity(0.5),
                                ),
                              ),
                          ],
                        );
                      },
                    ),
            ),
          ),
          SizedBox(height: compact ? 8 : 10),
          Wrap(
            spacing: compact ? 10 : 14,
            runSpacing: 6,
            children: [
              for (final (label, count, color) in segments)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      height: 9,
                      width: 9,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: color.withOpacity(compact ? 0.26 : 0.4),
                            blurRadius: 5,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        '$label $count',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _sectionHeader() {
    final compact = MediaQuery.sizeOf(context).width < 600;
    return Row(
      children: [
        Container(
          width: 4,
          height: 20,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                AppColors.attendanceDeep,
                AppColors.attendance,
                AppColors.primary,
              ],
            ),
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Text(
            'Students',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: compact ? 15 : 16,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.2,
            ),
          ),
        ),
        if (_unmarked > 0) ...[
          Flexible(
            child: _elevatedPill(
              '$_unmarked unmarked',
              AppColors.leave,
              icon: Icons.schedule_rounded,
            ),
          ),
          const SizedBox(width: 8),
        ],
        Flexible(
          child: _elevatedPill(
            '${_students.length} total',
            AppColors.attendance,
            icon: Icons.groups_rounded,
          ),
        ),
      ],
    );
  }

  Widget _studentGrid(double width, int columns) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    final gap = compact ? 10.0 : 14.0;
    final inner = width - 32;
    final cardWidth = columns == 1
        ? inner
        : (inner - gap * (columns - 1)) / columns;
    return Wrap(
      spacing: gap,
      runSpacing: 0,
      children: [
        for (var i = 0; i < _students.length; i++)
          SizedBox(
            width: cardWidth,
            child: StaggeredItem(
              index: i,
              child: Padding(
                padding: EdgeInsets.only(bottom: compact ? 9 : 12),
                child: _studentRow(_students[i]),
              ),
            ),
          ),
      ],
    );
  }

  Widget _studentRow(StudentInfo student) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    final status = _marks[student.id];
    final color = status == null
        ? AppColors.textSecondary
        : statusColor(status);
    return PressScale(
      onTap: () => Get.to(() => StudentPerformanceScreen(student: student)),
      child: SoftCard(
        tint: color,
        padding: EdgeInsets.fromLTRB(
          compact ? 12 : 14,
          compact ? 10 : 12,
          12,
          compact ? 10 : 12,
        ),
        child: Row(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                StudentAvatar(student: student, size: 48, color: color),
                Positioned(
                  right: -1,
                  bottom: -1,
                  child: Container(
                    height: 14,
                    width: 14,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.white, width: 2.2),
                      boxShadow: [
                        BoxShadow(
                          color: color.withOpacity(compact ? 0.29 : 0.45),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(width: compact ? 10 : 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    student.name.isEmpty ? 'Student' : student.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: compact ? 13.5 : 14.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      Icon(
                        Icons.badge_rounded,
                        size: 13,
                        color: color.withOpacity(0.85),
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          student.roll.isEmpty
                              ? student.className
                              : 'Roll ${student.roll} • ${student.className}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (compact) ...[
                    const SizedBox(height: 7),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: _elevatedStatusPill(status),
                    ),
                  ],
                ],
              ),
            ),
            if (!compact) ...[
              const SizedBox(width: 8),
              _elevatedStatusPill(status),
            ],
            const SizedBox(width: 4),
            Container(
              height: 30,
              width: 30,
              decoration: BoxDecoration(
                color: color.withOpacity(0.09),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: color.withOpacity(0.14)),
              ),
              child: Icon(Icons.chevron_right_rounded, color: color, size: 18),
            ),
          ],
        ),
      ),
    );
  }

  /// Elevated gradient status pill (Present/Absent/Leave, or a
  /// muted Not Marked).
  Widget _elevatedStatusPill(String? status) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    final label = status ?? 'Not Marked';
    final color = status == null
        ? AppColors.textSecondary
        : statusColor(status);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 9 : 10,
        vertical: compact ? 4 : 5,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color.withOpacity(0.17), color.withOpacity(0.08)],
        ),
        borderRadius: BorderRadius.circular(compact ? 16 : 20),
        border: Border.all(color: color.withOpacity(0.26)),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(compact ? 0.1 : 0.16),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            status == null ? Icons.help_outline_rounded : statusIcon(status),
            size: 13,
            color: color,
          ),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              label,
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
    );
  }

  Widget _elevatedPill(String label, Color color, {IconData? icon}) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 9,
        vertical: compact ? 3 : 4,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color.withOpacity(0.15), color.withOpacity(0.07)],
        ),
        borderRadius: BorderRadius.circular(compact ? 16 : 20),
        border: Border.all(color: color.withOpacity(0.24)),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(compact ? 0.09 : 0.14),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: color),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: color,
                fontSize: 10.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Present/Absent/Leave KPI tile: status icon tile, count-up and
/// an animated share-of-class mini bar.
class _StatusKpiTile extends StatelessWidget {
  final String status;
  final int value;
  final double percent;

  const _StatusKpiTile({
    required this.status,
    required this.value,
    required this.percent,
  });

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    final color = statusColor(status);
    return Container(
      padding: EdgeInsets.fromLTRB(12, compact ? 8 : 10, 12, compact ? 8 : 10),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [color.withOpacity(0.10), color.withOpacity(0.04)],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.18)),
      ),
      child: Row(
        children: [
          Container(
            height: 34,
            width: 34,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [bandShade(color), bandShade(color).withOpacity(0.7)],
              ),
              borderRadius: BorderRadius.circular(11),
              boxShadow: [
                BoxShadow(
                  color: color.withOpacity(compact ? 0.2 : 0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Icon(statusIcon(status), color: Colors.white, size: 17),
          ),
          SizedBox(width: compact ? 8 : 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        status,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: CountUpText(
                          value: value,
                          style: TextStyle(
                            color: color,
                            fontSize: compact ? 15 : 16,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                AnimatedPercentBar(percent: percent, color: color, height: 5),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
