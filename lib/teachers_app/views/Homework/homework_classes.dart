import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phintech/teachers_app/controllers/homework_controller/homework_controller.dart';
import 'package:phintech/teachers_app/utils/AppColors/app_colors.dart';
import 'package:phintech/widgets/glass_polish.dart';
import 'package:phintech/teachers_app/views/Homework/homework_list.dart';

class HomeworkClasses extends StatelessWidget {
  HomeworkClasses({super.key});

  final HomeworkController controller = Get.put(HomeworkController());

  final List<Color> cardColors = [
    AppColors.homework,
    AppColors.primary,
    AppColors.calendar,
    AppColors.timetable,
    AppColors.datesheet,
    AppColors.primaryDark,
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 72,
                decoration: BoxDecoration(
                  gradient: AppColors.welcomeGradient,
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withOpacity(0.22),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    const SizedBox(width: 8),

                    IconButton(
                      onPressed: () => Get.back(),
                      icon: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),

                    const SizedBox(width: 4),

                    const Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Homework',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 21,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Manage homework by class',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),

                    Container(
                      margin: const EdgeInsets.only(right: 14),
                      height: 44,
                      width: 44,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.18),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.menu_book_rounded,
                        color: Colors.white,
                        size: 23,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              Obx(
                () => GlassSummaryBand(
                  title: 'Homework by Class',
                  subtitle: 'Assign and track class homework',
                  icon: Icons.menu_book_rounded,
                  gradientColors: const [
                    AppColors.homework,
                    Color(0xFF00C2A8),
                  ],
                  stats: [
                    GlassStat(
                      icon: Icons.meeting_room_rounded,
                      label: 'Classes',
                      value: controller.homeworkClasses.length,
                    ),
                    GlassStat(
                      icon: Icons.assignment_rounded,
                      label: 'Homework',
                      value: controller.homeworkClasses.fold<int>(
                        0,
                        (sum, c) =>
                            sum + controller.getHomeworkForClass(c).length,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              Row(
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Select a Class',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Choose a class to manage homework',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),

                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.homework.withOpacity(0.10),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Obx(
                      () => Text(
                        '${controller.homeworkClasses.length} Classes',
                        style: const TextStyle(
                          color: AppColors.homework,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 18),

              Expanded(
                child: Obx(
                  () => controller.homeworkClasses.isEmpty
                      ? const GlassEmptyState(
                          icon: Icons.menu_book_rounded,
                          title: 'No classes assigned yet',
                          subtitle:
                              'Ask the admin to assign classes to you.',
                          color: AppColors.homework,
                        )
                      : ListView.builder(
                  physics: const BouncingScrollPhysics(),
                  itemCount: controller.homeworkClasses.length,
                  itemBuilder: (context, index) {
                    final className = controller.homeworkClasses[index];

                    final color = cardColors[index % cardColors.length];

                    return StaggeredItem(
                      index: index,
                      child: Container(
                      height: 76,
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(21),
                        border: Border.all(color: AppColors.border),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.035),
                            blurRadius: 14,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(21),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () {
                              Get.to(() => HomeworkList(className: className));
                            },
                            splashColor: color.withOpacity(0.08),
                            highlightColor: color.withOpacity(0.04),
                            child: Row(
                              children: [
                                Container(width: 4, color: color),

                                const SizedBox(width: 13),

                                Container(
                                  height: 52,
                                  width: 52,
                                  decoration: BoxDecoration(
                                    color: color.withOpacity(0.10),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Icon(
                                    Icons.menu_book_rounded,
                                    color: color,
                                    size: 25,
                                  ),
                                ),

                                const SizedBox(width: 13),

                                Expanded(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        className,
                                        style: const TextStyle(
                                          color: AppColors.textPrimary,
                                          fontSize: 16,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),

                                      const SizedBox(height: 5),

                                      Row(
                                        children: [
                                          Container(
                                            width: 6,
                                            height: 6,
                                            decoration: BoxDecoration(
                                              color: color,
                                              shape: BoxShape.circle,
                                            ),
                                          ),

                                          const SizedBox(width: 6),

                                          const Text(
                                            'View class homework',
                                            style: TextStyle(
                                              color: AppColors.textSecondary,
                                              fontSize: 11,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),

                                Container(
                                  margin: const EdgeInsets.only(right: 14),
                                  height: 38,
                                  width: 38,
                                  decoration: BoxDecoration(
                                    color: AppColors.background,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Icon(
                                    Icons.arrow_forward_ios_rounded,
                                    color: AppColors.textSecondary,
                                    size: 15,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      ),
                    );
                  },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
