import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phintech/teachers_app/utils/AppColors/app_colors.dart';
import 'package:phintech/widgets/glass_polish.dart' show bandShade;

import '../../controllers/admin_controller.dart';

class ManageClassesScreen extends StatelessWidget {
  const ManageClassesScreen({super.key});

  AdminController get _controller => Get.isRegistered<AdminController>()
      ? Get.find<AdminController>()
      : Get.put(AdminController());

  @override
  Widget build(BuildContext context) {
    final controller = _controller;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        iconTheme: IconThemeData(color: AppColors.textPrimary),
        title: Text(
          'Classes',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: bandShade(AppColors.primary),
        foregroundColor: Colors.white,
        onPressed: () => _showAddClassForm(controller),
        child: const Icon(Icons.add),
      ),
      body: Obx(() {
        if (controller.classes.isEmpty) {
          return Center(
            child: Text(
              'No classes yet',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          );
        }
        return GridView.builder(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
          // Max-extent delegate: 2 columns on phones, more on web,
          // and a fixed tile height so a long class name can never
          // push the counts out of the card.
          gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 240,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            // Grow with the system font size so larger text
            // never overflows the tile.
            mainAxisExtent:
                188 *
                (MediaQuery.textScalerOf(context).scale(10) / 10).clamp(
                  1.0,
                  1.6,
                ),
          ),
          itemCount: controller.classes.length,
          itemBuilder: (context, index) {
            final className = controller.classes[index];
            final studentCount = controller.studentsInClass(className);
            final teacherCount = controller.teachersForClass(className).length;

            return Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(9),
                        decoration: BoxDecoration(
                          color: AppColors.timetable.withOpacity(0.14),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.class_rounded,
                          color: AppColors.timetable,
                          size: 20,
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        icon: Icon(
                          Icons.delete_rounded,
                          color: AppColors.notification,
                          size: 20,
                        ),
                        onPressed: () => _confirmDelete(controller, className),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    className,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '$studentCount Students',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                  Text(
                    '$teacherCount Teachers',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            );
          },
        );
      }),
    );
  }

  void _showAddClassForm(AdminController controller) {
    final nameCtrl = TextEditingController();

    Get.dialog(
      AlertDialog(
        backgroundColor: AppColors.surfaceRaised,
        title: const Text('Add Class'),
        content: TextField(
          controller: nameCtrl,
          decoration: const InputDecoration(
            labelText: 'Class name',
            hintText: 'e.g. Class 11',
          ),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: bandShade(AppColors.primary),
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              if (nameCtrl.text.trim().isEmpty) {
                Get.snackbar(
                  'Required',
                  'Please enter a class name',
                  snackPosition: SnackPosition.BOTTOM,
                );
                return;
              }
              controller.addClass(nameCtrl.text.trim());
              Get.back();
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(AdminController controller, String className) {
    Get.defaultDialog(
      backgroundColor: AppColors.surfaceRaised,
      title: 'Delete Class',
      middleText: 'Are you sure you want to delete $className?',
      textCancel: 'Cancel',
      textConfirm: 'Delete',
      confirmTextColor: Colors.white,
      buttonColor: bandShade(AppColors.notification),
      onConfirm: () {
        controller.deleteClass(className);
        Get.back();
      },
    );
  }
}
