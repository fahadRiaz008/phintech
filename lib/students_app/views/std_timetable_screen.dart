import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phintech/students_app/Controllers/std_timetable_controller.dart';
import 'package:phintech/teachers_app/utils/AppColors/app_colors.dart';
import 'package:phintech/widgets/glass_polish.dart';
import 'package:phintech/widgets/teaching_data.dart';

/// Student timetable for their own class (live from Supabase via
/// [StdTimetableController]). Wide screens get the day schedule
/// beside a week-at-a-glance panel; phones stack the same pieces.
class StdTimetableScreen extends StatelessWidget {
  const StdTimetableScreen({super.key});

  static const _gradient = [Color(0xFFF08A3C), AppColors.timetable];
  static const _deepOrange = Color(0xFFD97A2B);

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(StdTimetableController());
    final width = MediaQuery.of(context).size.width;
    final horizontal = width >= 1024 ? 28.0 : (width < 400 ? 16.0 : 20.0);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1280),
            child: Padding(
              padding: EdgeInsets.fromLTRB(horizontal, 14, horizontal, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Obx(() {
                    final cls = controller.className.value;
                    return ModernInnerHeader(
                      title: 'My Timetable',
                      subtitle: cls.isEmpty
                          ? 'Your daily class schedule'
                          : 'Your daily schedule for $cls',
                      icon: Icons.schedule_rounded,
                      gradientColors: _gradient,
                      onBack: () => Get.back(),
                    );
                  }),
                  const SizedBox(height: 16),
                  if (width >= 1024)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: SizedBox(
                        width: 640,
                        child: _daySelector(controller),
                      ),
                    )
                  else
                    _daySelector(controller),
                  const SizedBox(height: 16),
                  Expanded(child: Obx(() => _body(controller, width))),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Day selector — selected day is a gradient pill.
  Widget _daySelector(StdTimetableController controller) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.timetable.withOpacity(0.08),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: List.generate(5, (index) {
          final dayIndex = index + 1;
          return Expanded(
            child: Obx(
              () => DayChip(
                label: controller
                    .dayName(dayIndex)
                    .substring(0, 3)
                    .toUpperCase(),
                selected: controller.selectedDay.value == dayIndex,
                isToday: DateTime.now().weekday == dayIndex,
                color: AppColors.timetable,
                onTap: () => controller.selectDay(dayIndex),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _body(StdTimetableController controller, double viewportWidth) {
    if (controller.isLoading.value) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: AppColors.timetable),
            SizedBox(height: 14),
            Text(
              'Loading your timetable…',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
    }

    if (controller.errorMessage.value.isNotEmpty &&
        controller.timetable.isEmpty) {
      return _scrollableState(
        controller,
        _errorState(controller.errorMessage.value, controller.refresh),
      );
    }

    if (controller.totalPeriods == 0) {
      return _scrollableState(
        controller,
        controller.hasClass.value
            ? const GlassEmptyState(
                icon: Icons.event_busy_rounded,
                title: 'No timetable yet',
                subtitle:
                    'Your class timetable will appear here once your '
                    'teacher adds it.',
                color: AppColors.timetable,
              )
            : const GlassEmptyState(
                icon: Icons.groups_rounded,
                title: 'No class assigned yet',
                subtitle:
                    'Once the school admin admits you into a class, '
                    'your timetable will appear here.',
                color: AppColors.timetable,
              ),
      );
    }

    final day = controller.selectedDay.value;
    final schedule = controller.getScheduleForDay(day);
    final daySubjects = schedule.map((p) => p['subject'] ?? '').toSet().length;
    final wide = viewportWidth >= 1024;

    return RefreshIndicator(
      color: AppColors.timetable,
      onRefresh: controller.refresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        padding: const EdgeInsets.only(bottom: 10),
        children: [
          GlassSummaryBand(
            title: 'Timetable Overview',
            subtitle: 'Your week, period by period',
            icon: Icons.calendar_view_week_rounded,
            gradientColors: _gradient,
            stats: [
              GlassStat(
                icon: Icons.schedule_rounded,
                label: '${controller.dayName(day).substring(0, 3)} periods',
                value: schedule.length,
              ),
              GlassStat(
                icon: Icons.book_rounded,
                label: 'Subjects',
                value: daySubjects,
              ),
              GlassStat(
                icon: Icons.calendar_month_rounded,
                label: 'Week total',
                value: controller.totalPeriods,
              ),
            ],
          ),
          const SizedBox(height: 18),
          if (wide)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 3,
                  child: _daySchedule(controller, day, schedule),
                ),
                const SizedBox(width: 16),
                SizedBox(width: 340, child: _weekOverview(controller, day)),
              ],
            )
          else ...[
            _daySchedule(controller, day, schedule),
            const SizedBox(height: 18),
            _weekOverview(controller, day),
          ],
        ],
      ),
    );
  }

  Widget _daySchedule(
    StdTimetableController controller,
    int day,
    List<Map<String, String>> schedule,
  ) {
    final highlight = _highlightIndex(day, schedule);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    controller.dayName(day),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    'Your periods for the day',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.timetable.withOpacity(0.12),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                schedule.length == 1
                    ? '1 Period'
                    : '${schedule.length} Periods',
                style: const TextStyle(
                  color: _deepOrange,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        if (schedule.isEmpty)
          SoftCard(
            tint: AppColors.timetable,
            child: GlassEmptyState(
              icon: Icons.event_busy_rounded,
              title: 'No classes on ${controller.dayName(day)}',
              subtitle: 'This day is free — enjoy!',
              color: AppColors.timetable,
            ),
          )
        else
          for (var index = 0; index < schedule.length; index++)
            StaggeredItem(
              index: index,
              child: TimelineTile(
                time: _railTime(schedule[index]),
                periodLabel: 'P${schedule[index]['period'] ?? ''}',
                subject: schedule[index]['subject'] ?? '',
                meta: _meta(schedule[index]),
                isLast: index == schedule.length - 1,
                highlighted: index == highlight,
              ),
            ),
      ],
    );
  }

  /// Week-at-a-glance panel: every day, its subjects and period
  /// count. Tapping a day selects it.
  Widget _weekOverview(StdTimetableController controller, int selectedDay) {
    final today = DateTime.now().weekday;
    return SoftCard(
      tint: AppColors.timetable,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Week at a glance',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.2,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: AppColors.timetable.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${controller.totalPeriods} periods',
                  style: const TextStyle(
                    color: _deepOrange,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (var day = 1; day <= 5; day++) ...[
            _weekDayRow(controller, day, selectedDay, today),
            const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }

  Widget _weekDayRow(
    StdTimetableController controller,
    int day,
    int selectedDay,
    int today,
  ) {
    final schedule = controller.getScheduleForDay(day);
    final selected = day == selectedDay;
    final subjects = schedule
        .map((p) => p['subject'] ?? '')
        .where((s) => s.isNotEmpty)
        .join(' • ');
    return PressScale(
      onTap: () => controller.selectDay(day),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          gradient: selected
              ? LinearGradient(
                  colors: [
                    AppColors.timetable.withOpacity(0.18),
                    AppColors.timetable.withOpacity(0.07),
                  ],
                )
              : null,
          color: selected ? null : AppColors.background,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected
                ? AppColors.timetable.withOpacity(0.40)
                : AppColors.border,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          controller.dayName(day),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: selected
                                ? _deepOrange
                                : AppColors.textPrimary,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      if (day == today) ...[
                        const SizedBox(width: 7),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.timetable,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            'TODAY',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 8.5,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.6,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    schedule.isEmpty ? 'Free day' : subjects,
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
            const SizedBox(width: 10),
            Text(
              schedule.isEmpty
                  ? '—'
                  : schedule.length == 1
                  ? '1 period'
                  : '${schedule.length} periods',
              style: TextStyle(
                color: selected ? _deepOrange : AppColors.textSecondary,
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Empty/error content that still pull-to-refreshes.
  Widget _scrollableState(StdTimetableController controller, Widget child) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final top = constraints.maxHeight > 380
            ? (constraints.maxHeight - 340) / 2
            : 24.0;
        return RefreshIndicator(
          color: AppColors.timetable,
          onRefresh: controller.refresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            children: [
              SizedBox(height: top),
              child,
            ],
          ),
        );
      },
    );
  }

  Widget _errorState(String message, Future<void> Function() onRetry) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GlassEmptyState(
          icon: Icons.cloud_off_rounded,
          title: 'Something went wrong',
          subtitle: message,
          color: AppColors.notification,
        ),
        const SizedBox(height: 4),
        ElevatedButton.icon(
          onPressed: onRetry,
          icon: const Icon(Icons.refresh_rounded, size: 17),
          label: const Text('Try again'),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.timetable,
            foregroundColor: Colors.white,
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            textStyle: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }

  /// Start/end on two short lines so the timeline rail never clips.
  String _railTime(Map<String, String> period) {
    final start = prettyTime(period['startTime']);
    final end = prettyTime(period['endTime']);
    if (start.isEmpty && end.isEmpty) return period['time'] ?? '';
    if (end.isEmpty) return start;
    if (start.isEmpty) return end;
    return '$start\n$end';
  }

  String _meta(Map<String, String> period) {
    final cls = (period['class'] ?? '').trim();
    final room = (period['room'] ?? '').trim();
    final parts = [if (cls.isNotEmpty) cls, if (room.isNotEmpty) 'Room $room'];
    return parts.isEmpty ? 'Classroom' : parts.join(' • ');
  }

  /// Period to highlight: on today, the current/next one; on other
  /// days, the first. -1 when today's periods are all over.
  int _highlightIndex(int day, List<Map<String, String>> schedule) {
    if (schedule.isEmpty) return -1;
    final now = DateTime.now();
    if (day != now.weekday) return 0;
    final nowMinutes = now.hour * 60 + now.minute;
    for (var i = 0; i < schedule.length; i++) {
      final end = (schedule[i]['endTime'] ?? '').split(':');
      if (end.length < 2) continue;
      final endMinutes =
          (int.tryParse(end[0]) ?? 0) * 60 + (int.tryParse(end[1]) ?? 0);
      if (endMinutes > nowMinutes) return i;
    }
    return -1;
  }
}
