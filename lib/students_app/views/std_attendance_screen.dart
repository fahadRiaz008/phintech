import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:phintech/teachers_app/utils/AppColors/app_colors.dart';
import 'package:phintech/widgets/animated_widgets.dart';
import 'package:phintech/widgets/attendance_data.dart';
import 'package:phintech/widgets/attendance_widgets.dart';
import 'package:phintech/widgets/glass_polish.dart';

/// Student's own attendance: % ring, Present/Absent/Leave counts
/// and the full day-by-day history (newest first).
///
/// [initialHistory] exists for widget tests; in the app the rows
/// load from Supabase (RLS: a student reads only their own).
class StdAttendanceScreen extends StatefulWidget {
  final List<AttendanceDay>? initialHistory;

  const StdAttendanceScreen({super.key, this.initialHistory});

  @override
  State<StdAttendanceScreen> createState() => _StdAttendanceScreenState();
}

class _StdAttendanceScreenState extends State<StdAttendanceScreen> {
  List<AttendanceDay> _history = const [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    if (widget.initialHistory != null) {
      _history = widget.initialHistory!;
      _loading = false;
    } else {
      _load();
    }
  }

  Future<void> _load() async {
    try {
      final userId = AttendanceData.currentUserId;
      if (userId == null) {
        setState(() => _loading = false);
        return;
      }
      final history = await AttendanceData.studentHistory(userId);
      if (!mounted) return;
      setState(() {
        _history = history;
        _loading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  int _count(String status) =>
      _history.where((d) => d.status == status).length;

  @override
  Widget build(BuildContext context) {
    final present = _count(kStatusPresent);
    final absent = _count(kStatusAbsent);
    final leave = _count(kStatusLeave);
    final percent = attendancePercent(
      present: present,
      absent: absent,
      leave: leave,
    );

    return AttendanceScaffold(
      title: 'My Attendance',
      subtitle: 'Your presence, day by day ✦',
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(
                color: AppColors.attendance,
              ),
            )
          : RefreshIndicator(
              color: AppColors.attendance,
              onRefresh: widget.initialHistory != null
                  ? () async {}
                  : _load,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
                children: [
                  FadeSlideIn(
                    child: SectionCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SectionTitle(text: 'Attendance Summary'),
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
                                              color:
                                                  AppColors.textSecondary,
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
                  ),
                  const SizedBox(height: 18),
                  const SectionTitle(text: 'History'),
                  const SizedBox(height: 10),
                  if (_history.isEmpty)
                    const SectionCard(
                      child: GlassEmptyState(
                        icon: Icons.fact_check_rounded,
                        title: 'No attendance marked yet',
                        subtitle:
                            'When your teacher marks attendance, '
                            'each day will appear here.',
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
            child: Text(
              DateFormat('EEEE, d MMM yyyy').format(day.date),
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
          StatusPill(status: day.status),
        ],
      ),
    );
  }
}
