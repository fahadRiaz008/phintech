import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phintech/teachers_app/controllers/timetable_controller/timetable_controller.dart';
import 'package:phintech/teachers_app/utils/AppColors/app_colors.dart';
import 'package:phintech/widgets/glass_polish.dart';
import 'package:phintech/widgets/teaching_data.dart';
import 'package:phintech/widgets/teaching_forms.dart';

class TimetableScreen extends StatelessWidget {
  TimetableScreen({super.key});

  final TimetableController controller = Get.put(TimetableController());

  final List<String> shortDays = ['MON', 'TUE', 'WED', 'THU', 'FRI'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addPeriod(context),
        backgroundColor: AppColors.timetable,
        foregroundColor: AppColors.white,
        elevation: 6,
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'Add Period',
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
                    wide ? 28 : 20,
                    12,
                    wide ? 28 : 20,
                    12,
                  ),
                  child: Column(
                    children: [
                      _buildHeader(),
                      Obx(
                        () => controller.isLoading.value
                            ? const Padding(
                                padding: EdgeInsets.only(top: 10),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.all(
                                    Radius.circular(8),
                                  ),
                                  child: LinearProgressIndicator(
                                    minHeight: 3,
                                    color: AppColors.timetable,
                                    backgroundColor: AppColors.border,
                                  ),
                                ),
                              )
                            : const SizedBox(height: 12),
                      ),
                      Expanded(
                        child: RefreshIndicator(
                          color: AppColors.timetable,
                          onRefresh: controller.refresh,
                          child: Obx(
                            () => SingleChildScrollView(
                              physics: const AlwaysScrollableScrollPhysics(
                                parent: BouncingScrollPhysics(),
                              ),
                              child: _buildBody(
                                context,
                                wide: wide,
                                twoColumn: twoColumn,
                              ),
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

  Widget _buildBody(
    BuildContext context, {
    required bool wide,
    required bool twoColumn,
  }) {
    final day = controller.selectedDay.value;
    final schedule = controller.getScheduleForDay(day);

    final mainColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GlassSummaryBand(
          title: 'Teaching Schedule',
          subtitle:
              '${controller.dayName(day)} at a glance'
              '${controller.selectedClass.value == 'All Classes' ? '' : ' • ${controller.selectedClass.value}'}',
          icon: Icons.schedule_rounded,
          gradientColors: const [Color(0xFFF08A3C), AppColors.timetable],
          stats: [
            GlassStat(
              icon: Icons.view_timeline_rounded,
              label: 'Periods',
              value: schedule.length,
            ),
            GlassStat(
              icon: Icons.book_rounded,
              label: 'Subjects',
              value: schedule.map((e) => e['subject'] ?? '').toSet().length,
            ),
            GlassStat(
              icon: Icons.calendar_view_week_rounded,
              label: 'Week Total',
              value: controller.weekPeriodCount,
            ),
          ],
        ),
        const SizedBox(height: 14),
        _buildClassFilter(),
        const SizedBox(height: 12),
        _buildDaySelector(),
        const SizedBox(height: 14),
        _buildScheduleHeader(),
        const SizedBox(height: 9),
        _buildSchedule(context),
      ],
    );

    if (!twoColumn) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 92),
        child: mainColumn,
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 92),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: 5, child: mainColumn),
          const SizedBox(width: 18),
          SizedBox(width: 320, child: _buildWeekOverview()),
        ],
      ),
    );
  }

  // -------------------------------------------------------------------
  // CRUD actions
  // -------------------------------------------------------------------

  Future<void> _addPeriod(BuildContext context) async {
    if (controller.assignedClasses.isEmpty && !controller.isLoading.value) {
      Get.snackbar(
        'Timetable',
        'No classes are assigned to you yet. Ask the school admin to '
            'assign a class first.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    String? initialClassId;
    for (final cls in controller.assignedClasses) {
      if (cls.name == controller.selectedClass.value) {
        initialClassId = cls.id;
      }
    }
    final entry = await showTimetableEntryDialog(
      context,
      classes: controller.assignedClasses,
      initialDay: controller.selectedDay.value,
      initialClassId: initialClassId,
    );
    if (entry != null) {
      await controller.saveEntry(entry);
      controller.selectDay(entry.dayOfWeek);
    }
  }

  Future<void> _editPeriod(
    BuildContext context,
    Map<String, String> item,
  ) async {
    final entry = await showTimetableEntryDialog(
      context,
      classes: controller.assignedClasses,
      initial: TimetableEntry(
        id: item['id'] ?? '',
        classId: item['classId'] ?? '',
        className: item['class'] ?? '',
        dayOfWeek:
            int.tryParse(item['day'] ?? '') ?? controller.selectedDay.value,
        periodNo: int.tryParse(item['period'] ?? '') ?? 1,
        startTime: item['startTime'] ?? '',
        endTime: item['endTime'] ?? '',
        subject: item['subject'] ?? '',
        room: item['room'] ?? '',
      ),
    );
    if (entry != null) {
      await controller.saveEntry(entry);
      controller.selectDay(entry.dayOfWeek);
    }
  }

  Future<void> _deletePeriod(
    BuildContext context,
    Map<String, String> item,
  ) async {
    final confirmed = await showTeachingConfirmDialog(
      context,
      title: 'Delete Period?',
      message:
          '${item['subject'] ?? 'This period'} • ${item['class'] ?? ''} '
          'on ${controller.dayName(controller.selectedDay.value)} will be '
          'removed from the timetable.',
    );
    if (confirmed) {
      await controller.deleteEntry(item['id'] ?? '');
    }
  }

  // -------------------------------------------------------------------
  // Pieces
  // -------------------------------------------------------------------

  Widget _buildHeader() {
    return Container(
      height: 64,
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: AppColors.welcomeGradient,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.20),
            blurRadius: 15,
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
            icon: const Icon(
              Icons.arrow_back_ios_new_rounded,
              color: AppColors.white,
              size: 18,
            ),
          ),
          const Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Timetable',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Your daily teaching schedule',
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
          _headerButton(
            icon: Icons.refresh_rounded,
            tooltip: 'Refresh',
            onTap: controller.refresh,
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
            child: const Icon(
              Icons.schedule_rounded,
              color: AppColors.white,
              size: 23,
            ),
          ),
        ],
      ),
    );
  }

  Widget _headerButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    return Tooltip(
      message: tooltip,
      child: PressScale(
        onTap: onTap,
        child: Container(
          height: 42,
          width: 42,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.14),
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: Colors.white.withOpacity(0.20)),
          ),
          child: Icon(icon, color: AppColors.white, size: 20),
        ),
      ),
    );
  }

  Widget _buildClassFilter() {
    final names = controller.classNames;
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: names.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final name = names[index];
          final selected = controller.selectedClass.value == name;
          return PressScale(
            onTap: () => controller.changeClass(name),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 240),
              curve: Curves.easeOutCubic,
              padding: const EdgeInsets.symmetric(horizontal: 15),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                gradient: selected
                    ? const LinearGradient(
                        colors: [Color(0xFFF08A3C), AppColors.timetable],
                      )
                    : null,
                color: selected ? null : AppColors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: selected
                      ? AppColors.timetable.withOpacity(0.4)
                      : AppColors.border,
                ),
                boxShadow: selected
                    ? [
                        BoxShadow(
                          color: AppColors.timetable.withOpacity(0.32),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ]
                    : null,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.groups_rounded,
                    size: 15,
                    color: selected ? AppColors.white : AppColors.textSecondary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    name,
                    style: TextStyle(
                      color: selected
                          ? AppColors.white
                          : AppColors.textSecondary,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildDaySelector() {
    return Container(
      width: double.infinity,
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
        children: List.generate(shortDays.length, (index) {
          final day = index + 1;
          return Expanded(
            child: DayChip(
              label: shortDays[index],
              selected: controller.selectedDay.value == day,
              isToday: controller.isToday(day),
              color: AppColors.timetable,
              onTap: () => controller.selectDay(day),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildScheduleHeader() {
    final day = controller.selectedDay.value;

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                controller.dayName(day),
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              const Text(
                'Your teaching periods',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.timetable.withOpacity(0.10),
            borderRadius: BorderRadius.circular(9),
          ),
          child: Text(
            '${controller.getScheduleForDay(day).length} Periods',
            style: const TextStyle(
              color: AppColors.timetable,
              fontSize: 9,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSchedule(BuildContext context) {
    final schedule = controller.getScheduleForDay(controller.selectedDay.value);

    if (controller.isLoading.value && schedule.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 44),
        child: Center(
          child: CircularProgressIndicator(color: AppColors.timetable),
        ),
      );
    }

    if (schedule.isEmpty) {
      final noClasses = controller.assignedClasses.isEmpty;
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 18),
        child: GlassEmptyState(
          icon: Icons.event_busy_rounded,
          title: noClasses ? 'No classes assigned yet' : 'No classes scheduled',
          subtitle: noClasses
              ? 'Ask the school admin to assign a class, then add '
                    'your periods here.'
              : 'This day is free. Tap Add Period to schedule a class.',
          color: AppColors.timetable,
        ),
      );
    }

    return Column(
      children: List.generate(schedule.length, (index) {
        final item = schedule[index];
        final metaParts = [
          'P${item['period'] ?? ''}',
          if ((item['class'] ?? '').isNotEmpty) item['class']!,
          if ((item['room'] ?? '').isNotEmpty) item['room']!,
        ];
        return StaggeredItem(
          index: index,
          child: TimelineTile(
            time: item['time'] ?? '',
            periodLabel: 'P${item['period'] ?? ''}',
            subject: item['subject'] ?? '',
            meta: metaParts.join(' • '),
            isLast: index == schedule.length - 1,
            highlighted: index == 0,
            trailing: TeachingCardMenu(
              color: SubjectColors.of(item['subject']),
              onEdit: () => _editPeriod(context, item),
              onDelete: () => _deletePeriod(context, item),
            ),
          ),
        );
      }),
    );
  }

  /// Wide-web side panel: per-day period counts for the week.
  Widget _buildWeekOverview() {
    final counts = [
      for (var day = 1; day <= 5; day++) controller.periodCountForDay(day),
    ];
    final maxCount = counts.fold(0, (a, b) => a > b ? a : b);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.timetable.withOpacity(0.08),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 38,
                width: 38,
                decoration: BoxDecoration(
                  color: AppColors.timetable.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.calendar_view_week_rounded,
                  color: AppColors.timetable,
                  size: 19,
                ),
              ),
              const SizedBox(width: 11),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Week Overview',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Periods per school day',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          for (var day = 1; day <= 5; day++) ...[
            _weekDayRow(day, counts[day - 1], maxCount),
            if (day < 5) const SizedBox(height: 10),
          ],
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.timetable.withOpacity(0.14),
                  AppColors.timetable.withOpacity(0.06),
                ],
              ),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: AppColors.timetable.withOpacity(0.20)),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.view_timeline_rounded,
                  color: AppColors.timetable,
                  size: 18,
                ),
                const SizedBox(width: 9),
                const Expanded(
                  child: Text(
                    'Total this week',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                CountUpText(
                  value: controller.weekPeriodCount,
                  style: const TextStyle(
                    color: AppColors.timetable,
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _weekDayRow(int day, int count, int maxCount) {
    final selected = controller.selectedDay.value == day;
    final fraction = maxCount == 0 ? 0.0 : count / maxCount;
    return PressScale(
      onTap: () => controller.selectDay(day),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.timetable.withOpacity(0.09)
              : AppColors.background,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: selected
                ? AppColors.timetable.withOpacity(0.35)
                : AppColors.border,
          ),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 74,
              child: Row(
                children: [
                  Flexible(
                    child: Text(
                      controller.dayName(day),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: selected
                            ? AppColors.timetable
                            : AppColors.textPrimary,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  if (controller.isToday(day)) ...[
                    const SizedBox(width: 5),
                    Container(
                      height: 6,
                      width: 6,
                      decoration: const BoxDecoration(
                        color: AppColors.timetable,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: fraction,
                  minHeight: 7,
                  color: AppColors.timetable,
                  backgroundColor: AppColors.border,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.timetable.withOpacity(0.10),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '$count',
                style: const TextStyle(
                  color: AppColors.timetable,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
