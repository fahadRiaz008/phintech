import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phintech/students_app/Controllers/std_timetable_controller.dart';
import 'package:phintech/teachers_app/utils/AppColors/app_colors.dart';
import 'package:phintech/widgets/glass_polish.dart';

class StdTimetableScreen extends StatelessWidget {
  const StdTimetableScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(StdTimetableController());

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ModernInnerHeader(
                title: 'My Timetable',
                subtitle: 'Your daily class schedule',
                icon: Icons.schedule_rounded,
                gradientColors: const [
                  Color(0xFFF08A3C),
                  AppColors.timetable,
                ],
                onBack: () => Get.back(),
              ),
              const SizedBox(height: 16),
              // Day selector — selected day is a gradient pill.
              Container(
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
                          selected:
                              controller.selectedDay.value == dayIndex,
                          isToday: DateTime.now().weekday == dayIndex,
                          color: AppColors.timetable,
                          onTap: () => controller.selectDay(dayIndex),
                        ),
                      ),
                    );
                  }),
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: Obx(() {
                  final day = controller.selectedDay.value;
                  final schedule = controller.getScheduleForDay(day);

                  if (schedule.isEmpty) {
                    return const GlassEmptyState(
                      icon: Icons.event_busy_rounded,
                      title: 'No classes scheduled',
                      subtitle: 'This day is free — enjoy!',
                      color: AppColors.timetable,
                    );
                  }

                  return ListView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.only(bottom: 10),
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  controller.dayName(day),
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
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: AppColors.timetable.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              '${schedule.length} Periods',
                              style: const TextStyle(
                                color: Color(0xFFD97A2B),
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      for (var index = 0; index < schedule.length; index++)
                        StaggeredItem(
                          index: index,
                          child: TimelineTile(
                            time: schedule[index]['time'] ?? '',
                            periodLabel:
                                'P${schedule[index]['period'] ?? ''}',
                            subject: schedule[index]['subject'] ?? '',
                            meta:
                                '${schedule[index]['class'] ?? ''} • ${schedule[index]['room'] ?? ''}',
                            isLast: index == schedule.length - 1,
                            highlighted: index == 0,
                          ),
                        ),
                    ],
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
