import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phintech/teachers_app/controllers/timetable_controller/timetable_controller.dart';
import 'package:phintech/teachers_app/utils/AppColors/app_colors.dart';
import 'package:phintech/widgets/glass_polish.dart';

class TimetableScreen extends StatelessWidget {
  TimetableScreen({super.key});

  final TimetableController controller = Get.put(TimetableController());

  final List<String> shortDays = ['MON', 'TUE', 'WED', 'THU', 'FRI'];

  final List<Color> cardColors = [
    AppColors.primary,
    AppColors.homework,
    AppColors.calendar,
    AppColors.timetable,
    AppColors.datesheet,
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          child: Column(
            children: [
              _buildHeader(),

              const SizedBox(height: 12),

              Expanded(
                child: Obx(
                  () => SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        GlassSummaryBand(
                          title: 'Teaching Schedule',
                          subtitle:
                              '${controller.dayName(controller.selectedDay.value)} at a glance',
                          icon: Icons.schedule_rounded,
                          gradientColors: const [
                            Color(0xFFF08A3C),
                            AppColors.timetable,
                          ],
                          stats: [
                            GlassStat(
                              icon: Icons.view_timeline_rounded,
                              label: 'Periods',
                              value: controller
                                  .getScheduleForDay(
                                      controller.selectedDay.value)
                                  .length,
                            ),
                            GlassStat(
                              icon: Icons.book_rounded,
                              label: 'Subjects',
                              value: controller
                                  .getScheduleForDay(
                                      controller.selectedDay.value)
                                  .map((e) => e['subject'] ?? '')
                                  .toSet()
                                  .length,
                            ),
                          ],
                        ),

                        const SizedBox(height: 14),

                        _buildDaySelector(),

                        const SizedBox(height: 14),

                        _buildScheduleHeader(),

                        const SizedBox(height: 9),

                        _buildSchedule(),

                        const SizedBox(height: 8),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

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
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Your daily teaching schedule',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),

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

  Widget _buildSchedule() {
    final schedule = controller.getScheduleForDay(controller.selectedDay.value);

    if (schedule.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 18),
        child: GlassEmptyState(
          icon: Icons.event_busy_rounded,
          title: 'No classes scheduled',
          subtitle: 'This day is free — enjoy!',
          color: AppColors.timetable,
        ),
      );
    }

    return Column(
      children: List.generate(schedule.length, (index) {
        final item = schedule[index];
        return StaggeredItem(
          index: index,
          child: TimelineTile(
            time: item['time'] ?? '',
            periodLabel: 'P${item['period'] ?? ''}',
            subject: item['subject'] ?? '',
            meta: '${item['class'] ?? ''} • ${item['room'] ?? ''}',
            isLast: index == schedule.length - 1,
            highlighted: index == 0,
          ),
        );
      }),
    );
  }
}
