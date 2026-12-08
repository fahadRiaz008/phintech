import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phintech/teachers_app/utils/AppColors/app_colors.dart';
import 'package:phintech/widgets/web_layout.dart';

import '../../controllers/admin_controller.dart';

class AssignClassesScreen extends StatefulWidget {
  const AssignClassesScreen({super.key});

  @override
  State<AssignClassesScreen> createState() => _AssignClassesScreenState();
}

class _AssignClassesScreenState extends State<AssignClassesScreen> {
  Map<String, dynamic>? _selectedTeacher;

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
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        title: const Text(
          'Assign Classes',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width >= kWebBreakpoint
                ? double.infinity
                : 980,
          ),
          child: Obx(() {
        if (controller.teachers.isEmpty) {
          return const Center(
            child: Text(
              'No teachers yet. Add a teacher first.',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          );
        }

        // Keep the selection valid if the teacher list changes.
        if (_selectedTeacher == null ||
            !controller.teachers.contains(_selectedTeacher)) {
          _selectedTeacher = controller.teachers.first;
        }
        final teacher = _selectedTeacher!;
        final assigned =
            (teacher['assignedClasses'] as List?)?.cast<String>() ??
                <String>[];

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Select Teacher',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<Map<String, dynamic>>(
                    value: teacher,
                    isExpanded: true,
                    items: controller.teachers
                        .map(
                          (t) => DropdownMenuItem<Map<String, dynamic>>(
                            value: t,
                            child: Text(
                              '${t['name']?.toString() ?? ''} — ${t['subject']?.toString() ?? ''}',
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _selectedTeacher = value);
                      }
                    },
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Tap a class to assign or remove it',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: controller.classes.map((className) {
                  final isAssigned = assigned.contains(className);
                  return ChoiceChip(
                    label: Text(className),
                    selected: isAssigned,
                    showCheckmark: true,
                    labelStyle: TextStyle(
                      color: isAssigned
                          ? AppColors.white
                          : AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                    selectedColor: AppColors.primary,
                    backgroundColor: AppColors.white,
                    side: BorderSide(
                      color: isAssigned
                          ? AppColors.primary
                          : AppColors.border,
                    ),
                    onSelected: (selected) {
                      if (selected) {
                        controller.assignClassToTeacher(teacher, className);
                      } else {
                        controller.removeClassFromTeacher(teacher, className);
                      }
                      setState(() {});
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.border),
                ),
                child: Text(
                  assigned.isEmpty
                      ? 'No classes assigned to this teacher yet.'
                      : 'Assigned: ${assigned.join(', ')}',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
        );
      }),
        ),
      ),
    );
  }
}
