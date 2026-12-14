import 'package:flutter/material.dart';
import 'package:get/get.dart';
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

  int _count(String status) => _history.where((d) => d.status == status).length;

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    final present = _count(kStatusPresent);
    final absent = _count(kStatusAbsent);
    final leave = _count(kStatusLeave);
    final percent = attendancePercent(
      present: present,
      absent: absent,
      leave: leave,
    );

    return _ScreenShell(
      title: 'My Attendance',
      subtitle: 'Your presence, day by day ✦',
      icon: Icons.fact_check_rounded,
      gradientColors: const [
                                AppColors.attendanceDeep,
                                AppColors.attendance,
                                AppColors.primary,
                              ],
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.attendance),
            )
          : RefreshIndicator(
              color: AppColors.attendance,
              onRefresh: widget.initialHistory != null ? () async {} : _load,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.fromLTRB(
                  compact ? 14 : 16,
                  4,
                  compact ? 14 : 16,
                  28,
                ),
                children: [
                  // Hero summary + insight: side by side on wide
                  // screens, stacked (and still rich) on mobile.
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final summary = _summaryCard(
                        present,
                        absent,
                        leave,
                        percent,
                      );
                      final insight = _insightCard(present, percent);
                      if (constraints.maxWidth < 900) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            summary,
                            SizedBox(height: compact ? 9 : 12),
                            insight,
                          ],
                        );
                      }
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(flex: 3, child: summary),
                          SizedBox(width: compact ? 11 : 14),
                          Expanded(flex: 2, child: insight),
                        ],
                      );
                    },
                  ),
                  SizedBox(height: compact ? 12 : 20),
                  Row(
                    children: [
                      const Expanded(child: SectionTitle(text: 'History')),
                      if (_history.isNotEmpty)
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
                            borderRadius: BorderRadius.circular(
                              compact ? 16 : 20,
                            ),
                            border: Border.all(
                              color: AppColors.attendance.withOpacity(0.22),
                            ),
                          ),
                          child: Text(
                            '${_history.length} '
                            '${_history.length == 1 ? 'day' : 'days'}',
                            style: const TextStyle(
                              color: AppColors.attendance,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                    ],
                  ),
                  SizedBox(height: compact ? 9 : 12),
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
                    LayoutBuilder(
                      builder: (context, constraints) {
                        // Timeline on mobile; card grid on wide.
                        if (constraints.maxWidth < 900) {
                          return Column(
                            children: [
                              for (var i = 0; i < _history.length; i++)
                                StaggeredItem(
                                  index: i,
                                  child: _timelineRow(
                                    _history[i],
                                    isLast: i == _history.length - 1,
                                  ),
                                ),
                            ],
                          );
                        }
                        final cols = constraints.maxWidth >= 1080 ? 3 : 2;
                        final gap = compact ? 9.0 : 12.0;
                        final width =
                            (constraints.maxWidth - gap * (cols - 1)) / cols;
                        return Wrap(
                          spacing: gap,
                          runSpacing: gap,
                          children: [
                            for (var i = 0; i < _history.length; i++)
                              SizedBox(
                                width: width,
                                child: StaggeredItem(
                                  index: i,
                                  child: _historyCard(_history[i]),
                                ),
                              ),
                          ],
                        );
                      },
                    ),
                ],
              ),
            ),
    );
  }

  Widget _summaryCard(int present, int absent, int leave, double percent) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    return FadeSlideIn(
      child: SoftCard(
        tint: AppColors.attendance,
        padding: EdgeInsets.fromLTRB(
          compact ? 14 : 16,
          compact ? 12 : 16,
          compact ? 14 : 16,
          compact ? 12 : 16,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionTitle(text: 'Attendance Summary'),
            SizedBox(height: compact ? 12 : 16),
            LayoutBuilder(
              builder: (context, constraints) {
                final ring = Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        AppColors.attendance.withOpacity(0.10),
                        AppColors.primary.withOpacity(0.04),
                      ],
                    ),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.attendance.withOpacity(0.14),
                    ),
                  ),
                  child: PercentRing(
                    percent: percent,
                    size: compact ? 96 : 118,
                    caption: 'Present',
                  ),
                );
                final tiles = Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _kpiTile(
                            icon: statusIcon(kStatusPresent),
                            label: 'Present',
                            value: present,
                            color: statusColor(kStatusPresent),
                          ),
                        ),
                        SizedBox(width: compact ? 8 : 10),
                        Expanded(
                          child: _kpiTile(
                            icon: statusIcon(kStatusAbsent),
                            label: 'Absent',
                            value: absent,
                            color: statusColor(kStatusAbsent),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: compact ? 8 : 10),
                    Row(
                      children: [
                        Expanded(
                          child: _kpiTile(
                            icon: statusIcon(kStatusLeave),
                            label: 'Leave',
                            value: leave,
                            color: statusColor(kStatusLeave),
                          ),
                        ),
                        SizedBox(width: compact ? 8 : 10),
                        Expanded(
                          child: _kpiTile(
                            icon: Icons.calendar_month_rounded,
                            label: 'Marked days',
                            value: _history.length,
                            color: AppColors.attendance,
                          ),
                        ),
                      ],
                    ),
                  ],
                );
                if (constraints.maxWidth < 300) {
                  return Column(
                    children: [
                      Center(child: ring),
                      SizedBox(height: compact ? 11 : 14),
                      tiles,
                    ],
                  );
                }
                return Row(
                  children: [
                    ring,
                    SizedBox(width: compact ? 11 : 14),
                    Expanded(child: tiles),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _kpiTile({
    required IconData icon,
    required String label,
    required int value,
    required Color color,
  }) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    return Container(
      padding: EdgeInsets.fromLTRB(12, compact ? 9 : 11, 12, compact ? 9 : 11),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [color.withOpacity(0.13), color.withOpacity(0.05)],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.18)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(icon, size: 15, color: color),
              const SizedBox(width: 5),
              Expanded(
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
          const SizedBox(height: 4),
          CountUpText(
            value: value,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: compact ? 17.5 : 19,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.4,
            ),
          ),
        ],
      ),
    );
  }

  /// Insight card: present streak, last marked days as status
  /// dots and an encouraging line (display only).
  Widget _insightCard(int present, double percent) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    var streak = 0;
    for (final day in _history) {
      if (day.status == kStatusPresent) {
        streak++;
      } else {
        break;
      }
    }
    final recent = _history.take(7).toList().reversed.toList();
    final message = _history.isEmpty
        ? 'Your attendance story will start here once your '
              'teacher marks the first day.'
        : percent >= 90
        ? 'Excellent — you are one of the most regular '
              'students. Keep this rhythm going!'
        : percent >= 75
        ? 'Good going! A few more present days will push '
              'you into the excellent zone.'
        : percent >= 50
        ? 'Every present day counts. Aim for a full '
              'week without an absence.'
        : 'Let us turn this around — showing up every '
              'day makes learning so much easier.';
    return FadeSlideIn(
      delay: const Duration(milliseconds: 90),
      child: Container(
        padding: EdgeInsets.fromLTRB(
          compact ? 14 : 18,
          compact ? 12 : 16,
          compact ? 14 : 18,
          compact ? 12 : 16,
        ),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
                          AppColors.attendanceDeep,
                          AppColors.attendance,
                          AppColors.primary,
                        ],
          ),
          borderRadius: BorderRadius.circular(compact ? 18 : 22),
          boxShadow: [
            BoxShadow(
              color: AppColors.attendance.withOpacity(compact ? 0.2 : 0.3),
              blurRadius: compact ? 12 : 18,
              offset: Offset(0, compact ? 5 : 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(compact ? 18 : 22),
          child: Stack(
            children: [
              Positioned(
                top: -40,
                right: -18,
                child: Container(
                  height: 110,
                  width: 110,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.10),
                  ),
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Container(
                        height: 40,
                        width: 40,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.18),
                          borderRadius: BorderRadius.circular(13),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.24),
                          ),
                        ),
                        child: Icon(
                          Icons.local_fire_department_rounded,
                          color: Colors.white,
                          size: compact ? 19 : 21,
                        ),
                      ),
                      SizedBox(width: compact ? 9 : 11),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              streak > 0
                                  ? '$streak-day present streak'
                                  : 'Start a present streak',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: compact ? 14 : 15,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.2,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _history.isEmpty
                                  ? 'No marked days yet'
                                  : 'Last ${recent.length} marked '
                                        '${recent.length == 1 ? 'day' : 'days'}',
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
                    ],
                  ),
                  if (recent.isNotEmpty) ...[
                    SizedBox(height: compact ? 11 : 14),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [for (final day in recent) _recentDot(day)],
                    ),
                  ],
                  SizedBox(height: compact ? 10 : 13),
                  Text(
                    message,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.92),
                      fontSize: compact ? 12 : 12.5,
                      height: 1.45,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _recentDot(AttendanceDay day) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    final color = statusColor(day.status);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          height: 30,
          width: 30,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(compact ? 0.09 : 0.14),
                blurRadius: 7,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Icon(statusIcon(day.status), color: color, size: 16),
        ),
        const SizedBox(height: 4),
        Text(
          DateFormat('E').format(day.date).substring(0, 1),
          style: TextStyle(
            color: Colors.white.withOpacity(0.85),
            fontSize: 10,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }

  /// Mobile timeline entry: status node on a rail + day card.
  Widget _timelineRow(AttendanceDay day, {required bool isLast}) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    final color = statusColor(day.status);
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 26,
            child: Column(
              children: [
                SizedBox(height: compact ? 12 : 16),
                Container(
                  height: 15,
                  width: 15,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [color, color.withOpacity(0.65)],
                    ),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2.5),
                    boxShadow: [
                      BoxShadow(
                        color: color.withOpacity(compact ? 0.29 : 0.45),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.symmetric(vertical: 3),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [color.withOpacity(0.35), AppColors.border],
                        ),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 10),
              child: _historyCard(day),
            ),
          ),
        ],
      ),
    );
  }

  Widget _historyCard(AttendanceDay day) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    final color = statusColor(day.status);
    return SoftCard(
      tint: color,
      padding: EdgeInsets.fromLTRB(
        compact ? 12 : 14,
        compact ? 10 : 12,
        compact ? 12 : 14,
        compact ? 10 : 12,
      ),
      child: Row(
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
                  color: color.withOpacity(compact ? 0.21 : 0.32),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  DateFormat('d').format(day.date),
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: compact ? 15 : 16,
                    fontWeight: FontWeight.w900,
                    height: 1,
                  ),
                ),
                Text(
                  DateFormat('MMM').format(day.date).toUpperCase(),
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.88),
                    fontSize: 8.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.6,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: compact ? 10 : 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  DateFormat('EEEE').format(day.date),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: compact ? 13.5 : 14,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.2,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  DateFormat('d MMM yyyy').format(day.date),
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
          StatusPill(status: day.status),
        ],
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
