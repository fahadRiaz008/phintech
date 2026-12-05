import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phintech/students_app/Controllers/std_homework_controller.dart';
import 'package:phintech/teachers_app/utils/AppColors/app_colors.dart';


class StdHomeworkScreen extends StatelessWidget {
  final String studentClass;
  const StdHomeworkScreen({Key? key, this.studentClass = 'Class 5'}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(StdHomeworkController());

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Homework & Tasks', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: AppColors.primary,
        elevation: 0,
      ),
      body: Obx(() {
        final list = controller.getHomeworkForClass(studentClass);

        if (list.isEmpty) {
          return const Center(child: Text('No homework assigned for this class!'));
        }

        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: list.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final hw = list[index];
            return Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEDEFFF),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          hw['subject'] ?? '',
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Text(
                        'Due: ${hw['dueDate']}',
                        style: const TextStyle(fontSize: 12, color: Colors.redAccent, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    hw['title'] ?? '',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    hw['description'] ?? '',
                    style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
                  ),
                ],
              ),
            );
          },
        );
      }),
    );
  }
}