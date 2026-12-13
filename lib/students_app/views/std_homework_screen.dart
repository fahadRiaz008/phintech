import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phintech/students_app/Controllers/std_homework_controller.dart';
import 'package:phintech/teachers_app/utils/AppColors/app_colors.dart';
import 'package:phintech/widgets/glass_polish.dart';

class StdHomeworkScreen extends StatelessWidget {
  final String studentClass;
  const StdHomeworkScreen({Key? key, this.studentClass = 'Class 5'})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(StdHomeworkController());

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ModernInnerHeader(
                title: 'Homework & Tasks',
                subtitle: 'Your assigned homework for $studentClass',
                icon: Icons.menu_book_rounded,
                gradientColors: const [
                  AppColors.homework,
                  Color(0xFF00C2A8),
                ],
                onBack: () => Get.back(),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: Obx(() {
                  final list = controller.getHomeworkForClass(studentClass);

                  if (list.isEmpty) {
                    return const GlassEmptyState(
                      icon: Icons.menu_book_rounded,
                      title: 'No homework assigned',
                      subtitle:
                          'Enjoy your free time — new homework will appear here.',
                      color: AppColors.homework,
                    );
                  }

                  final subjects =
                      list.map((h) => h['subject'] ?? '').toSet().length;

                  return ListView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.only(bottom: 10),
                    children: [
                      GlassSummaryBand(
                        title: 'Homework Overview',
                        subtitle: 'Stay on top of every task',
                        icon: Icons.assignment_turned_in_rounded,
                        gradientColors: const [
                          AppColors.homework,
                          Color(0xFF00C2A8),
                        ],
                        stats: [
                          GlassStat(
                            icon: Icons.assignment_rounded,
                            label: 'Tasks',
                            value: list.length,
                          ),
                          GlassStat(
                            icon: Icons.book_rounded,
                            label: 'Subjects',
                            value: subjects,
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      for (var index = 0; index < list.length; index++)
                        StaggeredItem(
                          index: index,
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _homeworkCard(list[index]),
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

  Widget _homeworkCard(Map<String, dynamic> hw) {
    final subject = (hw['subject'] ?? '').toString();
    final color = SubjectColors.of(subject);
    return SoftCard(
      tint: color,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SubjectPill(subject: subject),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.notification.withOpacity(0.10),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppColors.notification.withOpacity(0.20),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.schedule_rounded,
                      color: AppColors.notification,
                      size: 12,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      'Due ${hw['dueDate'] ?? ''}',
                      style: const TextStyle(
                        color: AppColors.notification,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            (hw['title'] ?? '').toString(),
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w800,
              fontSize: 16,
              letterSpacing: -0.2,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            (hw['description'] ?? '').toString(),
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}
