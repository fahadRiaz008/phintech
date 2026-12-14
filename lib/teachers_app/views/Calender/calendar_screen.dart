import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:phintech/teachers_app/controllers/callender_controller/calendar_controller.dart';
import 'package:phintech/teachers_app/utils/AppColors/app_colors.dart';
import 'package:phintech/widgets/glass_polish.dart';
import 'package:phintech/widgets/teaching_data.dart';
import 'package:phintech/widgets/teaching_forms.dart';

class CalendarScreen extends StatelessWidget {
  CalendarScreen({super.key});

  final CalendarController controller = Get.put(CalendarController());

  final List<String> weekdays = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  String monthName(int month) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    return months[month - 1];
  }

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addEvent(context),
        backgroundColor: AppColors.calendar,
        foregroundColor: Colors.white,
        elevation: 6,
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'Add Event',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = MediaQuery.of(context).size.width >= 1024;
            final twoColumn = wide && constraints.maxWidth >= 760;
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1280),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    wide ? 28 : (compact ? 14 : 20),
                    12,
                    wide ? 28 : (compact ? 14 : 20),
                    12,
                  ),
                  child: Column(
                    children: [
                      _buildHeader(compact),
                      Obx(
                        () => controller.isLoading.value
                            ? Padding(
                                padding: EdgeInsets.only(top: compact ? 8 : 10),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.all(
                                    Radius.circular(8),
                                  ),
                                  child: LinearProgressIndicator(
                                    minHeight: 3,
                                    color: AppColors.calendar,
                                    backgroundColor: AppColors.border,
                                  ),
                                ),
                              )
                            : SizedBox(height: compact ? 8 : 10),
                      ),
                      Expanded(
                        child: RefreshIndicator(
                          color: AppColors.calendar,
                          onRefresh: controller.refresh,
                          child: Obx(
                            () => SingleChildScrollView(
                              physics: const AlwaysScrollableScrollPhysics(
                                parent: BouncingScrollPhysics(),
                              ),
                              child: _buildBody(context, twoColumn: twoColumn),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, {required bool twoColumn}) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    final summary = GlassSummaryBand(
      title: 'School Calendar',
      subtitle: 'Events, holidays & exams in one place',
      icon: Icons.calendar_month_rounded,
      gradientColors: [Color(0xFF075985), AppColors.calendar],
      stats: [
        GlassStat(
          icon: Icons.event_rounded,
          label: 'Event Days',
          value: controller.events.length,
        ),
        GlassStat(
          icon: Icons.event_note_rounded,
          label: 'Total Items',
          value: controller.totalItems,
        ),
        GlassStat(
          icon: Icons.today_rounded,
          label: 'Selected Day',
          value: controller
              .getEventsForDate(controller.selectedDate.value)
              .length,
        ),
      ],
    );

    if (!twoColumn) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 92),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            summary,
            SizedBox(height: compact ? 9 : 12),
            _buildCalendarCard(compact),
            SizedBox(height: compact ? 8 : 10),
            _buildSelectedDateHeader(compact),
            const SizedBox(height: 8),
            _buildEvents(context),
          ],
        ),
      );
    }

    // Wide web: month grid beside the selected-day events panel.
    return Padding(
      padding: const EdgeInsets.only(bottom: 92),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          summary,
          SizedBox(height: compact ? 11 : 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 3, child: _buildCalendarCard(compact)),
              SizedBox(width: compact ? 12 : 18),
              Expanded(
                flex: 2,
                child: Container(
                  padding: EdgeInsets.all(compact ? 13 : 18),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(compact ? 17 : 21),
                    border: Border.all(color: AppColors.border),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.calendar.withOpacity(0.07),
                        blurRadius: compact ? 10 : 16,
                        offset: Offset(0, compact ? 4 : 6),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSelectedDateHeader(compact),
                      SizedBox(height: compact ? 9 : 12),
                      _buildEvents(context),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // -------------------------------------------------------------------
  // CRUD actions (own events only; exams are read-only here)
  // -------------------------------------------------------------------

  Future<void> _addEvent(BuildContext context) async {
    final event = await showEventDialog(
      context,
      classes: controller.assignedClasses,
      initialDate: controller.selectedDate.value,
    );
    if (event != null) {
      final saved = await controller.saveEvent(event);
      if (saved) controller.selectDate(event.date);
    }
  }

  Future<void> _editEvent(
    BuildContext context,
    Map<String, String> item,
  ) async {
    final event = await showEventDialog(
      context,
      classes: controller.assignedClasses,
      initial: SchoolEvent(
        id: item['id'] ?? '',
        title: item['title'] ?? '',
        date:
            DateTime.tryParse(item['date'] ?? '') ??
            controller.selectedDate.value,
        startTime: item['startTime'] ?? '',
        endTime: item['endTime'] ?? '',
        location: item['location'] ?? '',
        type: item['type'] ?? 'Other',
        classId: (item['classId'] ?? '').isEmpty ? null : item['classId'],
        className: item['class'] ?? '',
        createdBy: item['createdBy'] ?? '',
      ),
    );
    if (event != null) {
      final saved = await controller.saveEvent(event);
      if (saved) controller.selectDate(event.date);
    }
  }

  Future<void> _deleteEvent(
    BuildContext context,
    Map<String, String> item,
  ) async {
    final confirmed = await showTeachingConfirmDialog(
      context,
      title: 'Delete Event?',
      message:
          '"${item['title'] ?? 'This event'}" will be removed from '
          'the school calendar.',
    );
    if (confirmed) {
      await controller.deleteEvent(item['id'] ?? '');
    }
  }

  // -------------------------------------------------------------------
  // Pieces
  // -------------------------------------------------------------------

  Widget _buildHeader(bool compact) {
    return Container(
      height: compact ? 54 : 64,
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: AppColors.welcomeGradient,
        borderRadius: BorderRadius.circular(compact ? 16 : 20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(compact ? 0.13 : 0.2),
            blurRadius: compact ? 10 : 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: () {
              Get.back();
            },
            icon: Icon(
              Icons.arrow_back_ios_new_rounded,
              color: Colors.white,
              size: 18,
            ),
          ),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Calendar',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: compact ? 16.5 : 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'School events & activities',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          Tooltip(
            message: 'Refresh',
            child: PressScale(
              onTap: controller.refresh,
              child: Container(
                height: 42,
                width: 42,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.14),
                  borderRadius: BorderRadius.circular(13),
                  border: Border.all(color: Colors.white.withOpacity(0.20)),
                ),
                child: Icon(
                  Icons.refresh_rounded,
                  color: Colors.white,
                  size: compact ? 18 : 20,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            height: 42,
            width: 42,
            margin: const EdgeInsets.only(right: 12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.14),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(
              Icons.calendar_month_rounded,
              color: Colors.white,
              size: compact ? 20 : 23,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCalendarCard(bool compact) {
    final month = controller.displayedMonth.value;
    final selected = controller.selectedDate.value;

    final firstDay = DateTime(month.year, month.month, 1);
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final startingWeekday = firstDay.weekday;
    final totalCells = ((startingWeekday - 1 + daysInMonth) / 7).ceil() * 7;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        compact ? 12 : 14,
        compact ? 10 : 12,
        compact ? 12 : 14,
        compact ? 10 : 12,
      ),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(compact ? 17 : 21),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow.withOpacity(0.03),
            blurRadius: compact ? 9 : 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                height: 38,
                width: 38,
                decoration: BoxDecoration(
                  color: AppColors.calendar.withOpacity(0.10),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(
                  Icons.calendar_today_rounded,
                  color: AppColors.calendar,
                  size: 19,
                ),
              ),
              SizedBox(width: compact ? 8 : 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      monthName(month.month),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: compact ? 15 : 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      '${month.year}',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
              _monthNavButton(
                compact,
                icon: Icons.chevron_left_rounded,
                onTap: controller.previousMonth,
              ),
              const SizedBox(width: 6),
              _monthNavButton(
                compact,
                icon: Icons.chevron_right_rounded,
                onTap: controller.nextMonth,
              ),
            ],
          ),
          SizedBox(height: compact ? 8 : 10),
          Row(
            children: weekdays.map((day) {
              return Expanded(
                child: Center(
                  child: Text(
                    day,
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 5),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: totalCells,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 3,
              crossAxisSpacing: 3,
              childAspectRatio: 1.25,
            ),
            itemBuilder: (context, index) {
              final dayNumber = index - (startingWeekday - 1) + 1;

              if (dayNumber < 1 || dayNumber > daysInMonth) {
                return const SizedBox();
              }

              final date = DateTime(month.year, month.month, dayNumber);
              final dayItems = controller.getEventsForDate(date);
              final hasEventItem = dayItems.any(
                (item) => item['kind'] == 'event',
              );
              final hasExamItem = dayItems.any(
                (item) => item['kind'] == 'exam',
              );

              final isSelected =
                  selected.year == date.year &&
                  selected.month == date.month &&
                  selected.day == date.day;

              final today = DateTime.now();
              final isToday =
                  today.year == date.year &&
                  today.month == date.month &&
                  today.day == date.day;

              return GestureDetector(
                onTap: () {
                  controller.selectDate(date);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 260),
                  curve: Curves.easeOutCubic,
                  decoration: BoxDecoration(
                    gradient: isSelected
                        ? LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [Color(0xFF075985), AppColors.calendar],
                          )
                        : null,
                    color: isSelected
                        ? null
                        : isToday
                        ? AppColors.calendar.withOpacity(0.10)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                    border: isToday && !isSelected
                        ? Border.all(
                            color: AppColors.calendar.withOpacity(0.35),
                          )
                        : null,
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: AppColors.calendar.withOpacity(
                                compact ? 0.25 : 0.38,
                              ),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ]
                        : null,
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Text(
                        '$dayNumber',
                        style: TextStyle(
                          color: isSelected
                              ? Colors.white
                              : isToday
                              ? AppColors.calendar
                              : AppColors.textPrimary,
                          fontSize: 11,
                          fontWeight: isSelected || isToday
                              ? FontWeight.w800
                              : FontWeight.w600,
                        ),
                      ),
                      if (hasEventItem || hasExamItem)
                        Positioned(
                          bottom: 3,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (hasEventItem)
                                _dayDot(
                                  isSelected
                                      ? Colors.white
                                      : AppColors.calendar,
                                ),
                              if (hasEventItem && hasExamItem)
                                const SizedBox(width: 3),
                              if (hasExamItem)
                                _dayDot(
                                  isSelected
                                      ? Colors.white70
                                      : AppColors.datesheet,
                                ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
          SizedBox(height: compact ? 8 : 10),
          Row(
            children: [
              _legendDot(AppColors.calendar, 'Event'),
              SizedBox(width: compact ? 11 : 14),
              _legendDot(AppColors.datesheet, 'Exam'),
              const Spacer(),
              GestureDetector(
                onTap: controller.goToToday,
                child: Container(
                  height: 27,
                  padding: const EdgeInsets.symmetric(horizontal: 11),
                  decoration: BoxDecoration(
                    color: AppColors.calendar.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.today_rounded,
                        color: AppColors.calendar,
                        size: 13,
                      ),
                      SizedBox(width: 5),
                      Text(
                        'Today',
                        style: TextStyle(
                          color: AppColors.calendar,
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _monthNavButton(
    bool compact, {
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return PressScale(
      onTap: onTap,
      child: Container(
        height: 32,
        width: 32,
        decoration: BoxDecoration(
          color: AppColors.dark ? AppColors.surfaceMuted : AppColors.background,
          borderRadius: BorderRadius.circular(9),
        ),
        child: Icon(
          icon,
          color: AppColors.textPrimary,
          size: compact ? 18 : 20,
        ),
      ),
    );
  }

  Widget _dayDot(Color color) {
    return Container(
      height: 4,
      width: 4,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }

  Widget _legendDot(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          height: 7,
          width: 7,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 9.5,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _buildSelectedDateHeader(bool compact) {
    final date = controller.selectedDate.value;
    final events = controller.getEventsForDate(date);

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Selected Date',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: compact ? 14 : 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${date.day} ${monthName(date.month)} ${date.year}',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 9.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 8 : 9,
            vertical: compact ? 5 : 6,
          ),
          decoration: BoxDecoration(
            color: events.isEmpty
                ? (AppColors.dark
                      ? AppColors.surfaceMuted
                      : AppColors.background)
                : AppColors.calendar.withOpacity(0.10),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            '${events.length} ${events.length == 1 ? 'Item' : 'Items'}',
            style: TextStyle(
              color: events.isEmpty
                  ? AppColors.textSecondary
                  : AppColors.calendar,
              fontSize: 9,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEvents(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    final date = controller.selectedDate.value;
    final events = controller.getEventsForDate(date);

    if (controller.isLoading.value && events.isEmpty) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 36),
        child: Center(
          child: CircularProgressIndicator(color: AppColors.calendar),
        ),
      );
    }

    if (events.isEmpty) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: compact ? 8 : 10),
        child: GlassEmptyState(
          icon: Icons.event_available_rounded,
          title: 'No events for this date',
          subtitle:
              'Your schedule is clear. Tap Add Event to plan '
              'something.',
          color: AppColors.calendar,
        ),
      );
    }

    return Column(
      children: List.generate(events.length, (index) {
        final event = events[index];
        final isExam = event['kind'] == 'exam';
        final color = isExam ? AppColors.datesheet : AppColors.calendar;
        final ownEvent = controller.isOwnEvent(event);
        final scope = (event['class'] ?? '').isNotEmpty
            ? event['class']!
            : 'Whole School';
        final location = (event['location'] ?? '').isNotEmpty
            ? '${event['location']} • $scope'
            : scope;

        return StaggeredItem(
          index: index,
          child: Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(17),
              border: Border.all(color: AppColors.border),
              boxShadow: [
                BoxShadow(
                  color: AppColors.shadow.withOpacity(0.025),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 4,
                  height: compact ? 42 : 52,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                SizedBox(width: compact ? 8 : 10),
                Container(
                  height: 38,
                  width: 38,
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.10),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(
                    isExam
                        ? Icons.assignment_rounded
                        : Icons.event_note_rounded,
                    color: color,
                    size: 19,
                  ),
                ),
                SizedBox(width: compact ? 8 : 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        event['title'] ?? '',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.access_time_rounded,
                            color: AppColors.textSecondary,
                            size: 12,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              event['time'] ?? '',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 9,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Icon(
                            Icons.location_on_outlined,
                            color: AppColors.textSecondary,
                            size: 12,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              location,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 9,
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
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    if (ownEvent) ...[
                      TeachingCardMenu(
                        color: color,
                        onEdit: () => _editEvent(context, event),
                        onDelete: () => _deleteEvent(context, event),
                      ),
                      const SizedBox(height: 6),
                    ],
                    Container(
                      constraints: const BoxConstraints(maxWidth: 96),
                      padding: EdgeInsets.symmetric(
                        horizontal: compact ? 6 : 7,
                        vertical: compact ? 3 : 4,
                      ),
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(7),
                      ),
                      child: Text(
                        event['type'] ?? '',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: color,
                          fontSize: 8,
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
      }),
    );
  }
}
