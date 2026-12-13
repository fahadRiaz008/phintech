import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:phintech/teachers_app/utils/AppColors/app_colors.dart';
import 'package:phintech/widgets/animated_widgets.dart';
import 'package:phintech/widgets/attendance_data.dart';
import 'package:phintech/widgets/attendance_widgets.dart';
import 'package:phintech/widgets/glass_polish.dart';

/// Full performance screen for one student: attendance % ring,
/// Present/Absent/Leave counts, attendance history and test
/// results with per-test % bars and an overall average.
///
/// Opened from the Admin attendance report, the Admin class
/// students list and the Teacher class students list.
/// [initialHistory]/[initialResults] exist for widget tests; in
/// the app the screen loads real rows from Supabase.
class StudentPerformanceScreen extends StatefulWidget {
  final StudentInfo student;
  final List<AttendanceDay>? initialHistory;
  final List<TestResult>? initialResults;

  const StudentPerformanceScreen({
    super.key,
    required this.student,
    this.initialHistory,
    this.initialResults,
  });

  @override
  State<StudentPerformanceScreen> createState() =>
      _StudentPerformanceScreenState();
}

class _StudentPerformanceScreenState
    extends State<StudentPerformanceScreen> {
  List<AttendanceDay> _history = const [];
  List<TestResult> _results = const [];
  bool _loading = true;
  bool _resultsReady = true;

  @override
  void initState() {
    super.initState();
    if (widget.initialHistory != null || widget.initialResults != null) {
      _history = widget.initialHistory ?? const [];
      _results = widget.initialResults ?? const [];
      _loading = false;
    } else {
      _load();
    }
  }

  Future<void> _load() async {
    try {
      final history =
          await AttendanceData.studentHistory(widget.student.id);
      var results = const <TestResult>[];
      var ready = true;
      try {
        results = await AttendanceData.studentResults(widget.student.id);
      } catch (_) {
        ready = await AttendanceData.resultsTableReady();
      }
      if (!mounted) return;
      setState(() {
        _history = history;
        _results = results;
        _resultsReady = ready;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  int _count(String status) =>
      _history.where((d) => d.status == status).length;

  @override
  Widget build(BuildContext context) {
    final student = widget.student;
    return AttendanceScaffold(
      title: 'Student Performance',
      subtitle: 'Attendance and test results ✦',
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(
                color: AppColors.attendance,
              ),
            )
          : RefreshIndicator(
              color: AppColors.attendance,
              onRefresh: _load,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
                children: [
                  _headerCard(student),
                  const SizedBox(height: 16),
                  _attendanceCard(),
                  const SizedBox(height: 16),
                  _resultsCard(),
                  const SizedBox(height: 16),
                  const SectionTitle(text: 'Attendance History'),
                  const SizedBox(height: 10),
                  if (_history.isEmpty)
                    const SectionCard(
                      child: GlassEmptyState(
                        icon: Icons.fact_check_rounded,
                        title: 'No attendance marked yet',
                        subtitle:
                            'Days marked by the teacher will appear here.',
                        color: AppColors.attendance,
                      ),
                    )
                  else
                    for (var i = 0; i < _history.length; i++)
                      StaggeredItem(
                        index: i,
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: _historyRow(_history[i]),
                        ),
                      ),
                ],
              ),
            ),
    );
  }

  Widget _headerCard(StudentInfo student) {
    return FadeSlideIn(
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.attendance, AppColors.primary],
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: AppColors.attendance.withOpacity(0.30),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(2.5),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.35),
              ),
              child: StudentAvatar(student: student, size: 62),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    student.name.isEmpty ? 'Student' : student.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      if (student.className.isNotEmpty)
                        _headerPill(
                            Icons.school_rounded, student.className),
                      if (student.roll.isNotEmpty)
                        _headerPill(
                            Icons.badge_rounded, 'Roll ${student.roll}'),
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

  Widget _headerPill(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.20),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.30)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: Colors.white),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _attendanceCard() {
    final present = _count(kStatusPresent);
    final absent = _count(kStatusAbsent);
    final leave = _count(kStatusLeave);
    final percent = attendancePercent(
      present: present,
      absent: absent,
      leave: leave,
    );
    return FadeSlideIn(
      delay: const Duration(milliseconds: 90),
      child: SectionCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionTitle(text: 'Attendance'),
            const SizedBox(height: 14),
            Row(
              children: [
                PercentRing(
                  percent: percent,
                  size: 112,
                  caption: 'Present',
                ),
                const SizedBox(width: 18),
                Expanded(
                  child: Column(
                    children: [
                      _countRow(kStatusPresent, present),
                      const SizedBox(height: 10),
                      _countRow(kStatusAbsent, absent),
                      const SizedBox(height: 10),
                      _countRow(kStatusLeave, leave),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          const Icon(
                            Icons.calendar_month_rounded,
                            size: 16,
                            color: AppColors.textSecondary,
                          ),
                          const SizedBox(width: 8),
                          const Expanded(
                            child: Text(
                              'Marked days',
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Text(
                            '${_history.length}',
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

  Widget _resultsCard() {
    return FadeSlideIn(
      delay: const Duration(milliseconds: 170),
      child: SectionCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionTitle(
              text: 'Test Results',
              color: AppColors.results,
            ),
            const SizedBox(height: 14),
            if (!_resultsReady)
              const Text(
                'Test results will appear here once the Phase 4 SQL '
                '(supabase/phase4_results.sql) has been run in Supabase.',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                  height: 1.45,
                ),
              )
            else if (_results.isEmpty)
              const Text(
                'No test results yet. Published results will appear here.',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                  height: 1.45,
                ),
              )
            else ...[
              Row(
                children: [
                  PercentRing(
                    percent: resultsAveragePercent(_results),
                    size: 92,
                    color: AppColors.results,
                    caption: 'Average',
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      '${_results.length} '
                      '${_results.length == 1 ? 'test' : 'tests'} recorded. '
                      'Bars show the percentage in each test.',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12.5,
                        height: 1.45,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              for (var i = 0; i < _results.length; i++) ...[
                if (i > 0) const SizedBox(height: 14),
                _resultRow(_results[i]),
              ],
            ],
          ],
        ),
      ),
    );
  }

  Widget _resultRow(TestResult result) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                '${result.subject} • ${result.testName}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 8),
            if (!result.published) ...[
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFF59E0B).withOpacity(0.13),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Text(
                  'Draft',
                  style: TextStyle(
                    color: Color(0xFFF59E0B),
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 8),
            ],
            Text(
              '${result.obtainedMarks}/${result.totalMarks} '
              '• ${result.percent.round()}%',
              style: const TextStyle(
                color: AppColors.results,
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        const SizedBox(height: 3),
        Text(
          DateFormat('d MMM yyyy').format(result.testDate),
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 11.5,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 7),
        AnimatedPercentBar(
          percent: result.percent,
          color: AppColors.results,
        ),
      ],
    );
  }

  Widget _historyRow(AttendanceDay day) {
    final color = statusColor(day.status);
    return SectionCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(statusIcon(day.status), color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  DateFormat('EEEE, d MMM yyyy').format(day.date),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (day.className.isNotEmpty)
                  Text(
                    day.className,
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
          StatusPill(status: day.status),
        ],
      ),
    );
  }
}
