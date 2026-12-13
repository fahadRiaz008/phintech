import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phintech/admin_app/views/attendance/class_attendance_report_screen.dart';
import 'package:phintech/teachers_app/utils/AppColors/app_colors.dart';
import 'package:phintech/widgets/animated_widgets.dart';
import 'package:phintech/widgets/attendance_data.dart';
import 'package:phintech/widgets/attendance_widgets.dart';
import 'package:phintech/widgets/glass_polish.dart';

/// Admin Attendance tab: the whole school's attendance for a day —
/// overall % ring, Present/Absent/Leave counts and class-wise
/// animated bars. Changing the date shows that day's history;
/// tapping a class opens its report, tapping a student there
/// opens their full performance screen.
///
/// [initialSummary] exists for widget tests; in the app the data
/// loads from Supabase.
class AdminAttendanceScreen extends StatefulWidget {
  final List<ClassDaySummary>? initialSummary;

  const AdminAttendanceScreen({super.key, this.initialSummary});

  @override
  State<AdminAttendanceScreen> createState() =>
      _AdminAttendanceScreenState();
}

class _AdminAttendanceScreenState extends State<AdminAttendanceScreen> {
  DateTime _date = DateTime.now();
  List<ClassDaySummary> _summary = const [];
  bool _loading = true;

  bool get _testMode => widget.initialSummary != null;

  @override
  void initState() {
    super.initState();
    if (_testMode) {
      _summary = widget.initialSummary!;
      _loading = false;
    } else {
      _load();
    }
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final summary = await AttendanceData.schoolSummary(_date);
      if (!mounted) return;
      setState(() {
        _summary = summary;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
      Get.snackbar(
        'Attendance',
        'Could not load the attendance report. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  int get _totalStudents =>
      _summary.fold(0, (sum, c) => sum + c.totalStudents);
  int get _present => _summary.fold(0, (sum, c) => sum + c.present);
  int get _absent => _summary.fold(0, (sum, c) => sum + c.absent);
  int get _leave => _summary.fold(0, (sum, c) => sum + c.leave);
  int get _markedClasses => _summary.where((c) => c.isMarked).length;

  @override
  Widget build(BuildContext context) {
    return AttendanceScaffold(
      title: 'Attendance',
      subtitle: 'Daily report of the whole school ✦',
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(
                color: AppColors.attendance,
              ),
            )
          : RefreshIndicator(
              color: AppColors.attendance,
              onRefresh: _testMode ? () async {} : _load,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: DateSelectorButton(
                          date: _date,
                          onChanged: (date) {
                            setState(() => _date = date);
                            if (!_testMode) _load();
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _overallCard(),
                  const SizedBox(height: 18),
                  const SectionTitle(text: 'Class-wise Attendance'),
                  const SizedBox(height: 10),
                  if (_summary.isEmpty)
                    const SectionCard(
                      child: GlassEmptyState(
                        icon: Icons.meeting_room_rounded,
                        title: 'No classes yet',
                        subtitle:
                            'Classes will appear here once they are set up.',
                        color: AppColors.attendance,
                      ),
                    )
                  else
                    for (var i = 0; i < _summary.length; i++)
                      StaggeredItem(
                        index: i,
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _classRow(_summary[i]),
                        ),
                      ),
                ],
              ),
            ),
    );
  }

  Widget _overallCard() {
    final percent = _totalStudents == 0
        ? 0.0
        : _present / _totalStudents * 100;
    return FadeSlideIn(
      child: SectionCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionTitle(
              text: 'Overall • ${prettyDate(_date)}',
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                PercentRing(
                  percent: percent,
                  size: 116,
                  caption: 'Present',
                ),
                const SizedBox(width: 18),
                Expanded(
                  child: Column(
                    children: [
                      _countRow(kStatusPresent, _present),
                      const SizedBox(height: 10),
                      _countRow(kStatusAbsent, _absent),
                      const SizedBox(height: 10),
                      _countRow(kStatusLeave, _leave),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          const Icon(
                            Icons.groups_rounded,
                            size: 16,
                            color: AppColors.textSecondary,
                          ),
                          const SizedBox(width: 8),
                          const Expanded(
                            child: Text(
                              'Total students',
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Text(
                            '$_totalStudents',
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              _markedClasses == 0
                  ? 'No class has marked attendance for this day yet.'
                  : '$_markedClasses of ${_summary.length} classes '
                      'have marked attendance for this day.',
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _countRow(String status, int value) {
    final color = statusColor(status);
    return Row(
      children: [
        Icon(statusIcon(status), size: 16, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            status,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        CountUpText(
          value: value,
          style: TextStyle(
            color: color,
            fontSize: 15,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }

  Widget _classRow(ClassDaySummary summary) {
    final cls = summary.classInfo;
    return PressScale(
      onTap: () => Get.to(
        () => ClassAttendanceReportScreen(
          classInfo: cls,
          date: _date,
        ),
      ),
      child: SectionCard(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        AppColors.attendance,
                        AppColors.primary,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(13),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.attendance.withOpacity(0.28),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.meeting_room_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        cls.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        summary.isMarked
                            ? '${summary.present} present • '
                                '${summary.absent} absent • '
                                '${summary.leave} leave '
                                'of ${summary.totalStudents}'
                            : summary.totalStudents == 0
                                ? 'No students admitted yet'
                                : 'Not marked yet • '
                                    '${summary.totalStudents} students',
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
                Text(
                  summary.isMarked
                      ? '${summary.presentPercent.round()}%'
                      : '—',
                  style: const TextStyle(
                    color: AppColors.attendance,
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.textSecondary,
                  size: 20,
                ),
              ],
            ),
            const SizedBox(height: 11),
            AnimatedPercentBar(percent: summary.presentPercent),
          ],
        ),
      ),
    );
  }
}
