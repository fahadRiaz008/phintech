import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phintech/teachers_app/utils/AppColors/app_colors.dart';
import 'package:phintech/widgets/glass_polish.dart';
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
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Assign Classes',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w700,
                fontSize: 19,
              ),
            ),
            Text(
              'Each teacher, their own classes ✦',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 11.5,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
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
          return const GlassEmptyState(
            icon: Icons.assignment_ind_rounded,
            title: 'No teachers yet',
            subtitle:
                'Add a teacher first, then assign classes to them here.',
            color: AppColors.timetable,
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

        return _buildAssignBody(controller, teacher, assigned);
      }),
        ),
      ),
    );
  }

  // Pretty assignment layout: a teacher selector card, then a
  // gradient-band card for the selected teacher with tappable
  // class chips and an assigned summary strip.
  Widget _buildAssignBody(
    AdminController controller,
    Map<String, dynamic> teacher,
    List<String> assigned,
  ) {
    final name = teacher['name']?.toString() ?? '';
    final subject = teacher['subject']?.toString() ?? '';
    final avatarUrl = teacher['avatarUrl']?.toString() ?? '';

    final totalAssignments = controller.teachers.fold<int>(
      0,
      (sum, t) => sum + (((t['assignedClasses'] as List?)?.length) ?? 0),
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GlassSummaryBand(
            title: 'Assign Classes',
            subtitle: 'Each teacher, their own classes',
            icon: Icons.assignment_ind_rounded,
            gradientColors: const [
              AppColors.timetable,
              AppColors.datesheet,
            ],
            stats: [
              GlassStat(
                icon: Icons.people_rounded,
                label: 'Teachers',
                value: controller.teachers.length,
              ),
              GlassStat(
                icon: Icons.assignment_turned_in_rounded,
                label: 'Assignments',
                value: totalAssignments,
              ),
              GlassStat(
                icon: Icons.meeting_room_rounded,
                label: 'Classes',
                value: controller.classes.length,
              ),
            ],
          ),
          const SizedBox(height: 14),
          // Teacher selector card
          StaggeredItem(
            index: 1,
            child: Container(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.border),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withOpacity(0.06),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  height: 44,
                  width: 44,
                  decoration: BoxDecoration(
                    gradient: AppColors.welcomeGradient,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.person_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Select Teacher',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      DropdownButtonHideUnderline(
                        child: DropdownButton<Map<String, dynamic>>(
                          value: teacher,
                          isExpanded: true,
                          isDense: true,
                          items: controller.teachers
                              .map(
                                (t) => DropdownMenuItem<Map<String, dynamic>>(
                                  value: t,
                                  child: Text(
                                    '${t['name']?.toString() ?? ''} — ${t['subject']?.toString() ?? ''}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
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
                    ],
                  ),
                ),
              ],
            ),
          ),
          ),
          const SizedBox(height: 18),

          // Assignment card with the gradient band
          StaggeredItem(
            index: 2,
            child: Container(
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: AppColors.primary.withOpacity(0.12),
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withOpacity(0.10),
                  blurRadius: 18,
                  offset: const Offset(0, 7),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        height: 62,
                        width: double.infinity,
                        decoration: const BoxDecoration(
                          gradient: AppColors.welcomeGradient,
                        ),
                        child: Stack(
                          children: [
                            Positioned(
                              top: -22,
                              right: 52,
                              child: Container(
                                height: 74,
                                width: 74,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.white.withOpacity(0.10),
                                ),
                              ),
                            ),
                            Positioned(
                              bottom: -30,
                              right: -12,
                              child: Container(
                                height: 62,
                                width: 62,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.white.withOpacity(0.08),
                                ),
                              ),
                            ),
                            Positioned(
                              top: 15,
                              right: 16,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.22),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.check_circle_rounded,
                                      size: 12,
                                      color: Colors.white,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      '${assigned.length} of ${controller.classes.length} assigned',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Overlapping photo
                      Positioned(
                        left: 18,
                        bottom: -26,
                        child: Container(
                          padding: const EdgeInsets.all(3),
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.white,
                          ),
                          child: CircleAvatar(
                            radius: 27,
                            backgroundColor:
                                AppColors.primary.withOpacity(0.10),
                            backgroundImage: avatarUrl.isNotEmpty
                                ? NetworkImage(avatarUrl)
                                : null,
                            child: avatarUrl.isNotEmpty
                                ? null
                                : Text(
                                    name.isNotEmpty
                                        ? name[0].toUpperCase()
                                        : '?',
                                    style: const TextStyle(
                                      color: AppColors.primary,
                                      fontSize: 19,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  // Name and subject sit beside the photo
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 0, 16, 0),
                    child: Row(
                      children: [
                        const SizedBox(width: 66),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              if (subject.isNotEmpty)
                                Text(
                                  subject,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 12.5,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 14, 16, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Tap a class to assign or remove it',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 14,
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
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 4),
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
                                  controller.assignClassToTeacher(
                                      teacher, className);
                                } else {
                                  controller.removeClassFromTeacher(
                                      teacher, className);
                                }
                                setState(() {});
                              },
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 16),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 10),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withOpacity(0.05),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                assigned.isEmpty
                                    ? Icons.info_rounded
                                    : Icons.check_circle_rounded,
                                size: 16,
                                color: AppColors.primary,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  assigned.isEmpty
                                      ? 'No classes assigned to this teacher yet.'
                                      : 'Assigned: ${assigned.join(', ')}',
                                  style: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 12.5,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          ),
        ],
      ),
    );
  }

}
