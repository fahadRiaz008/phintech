import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:phintech/teachers_app/controllers/class_students_controller/class_students_controller.dart';
import 'package:phintech/teachers_app/utils/AppColors/app_colors.dart';
import 'package:phintech/widgets/attendance_data.dart';
import 'package:phintech/widgets/glass_polish.dart';
import 'package:phintech/widgets/student_performance_screen.dart';

class ClassStudentsScreen extends StatelessWidget {
  final String className;

  ClassStudentsScreen({super.key, required this.className});

  late final ClassStudentsController controller = Get.put(
    ClassStudentsController(className),
  );

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    final currentDate = DateTime.now();
    final formattedDate = DateFormat('EEEE, dd MMMM yyyy').format(currentDate);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: _CentredContent(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              compact ? 14 : 18,
              compact ? 12 : 16,
              compact ? 14 : 18,
              compact ? 13 : 18,
            ),
            child: Column(
              children: [
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: compact ? 12 : 14,
                    vertical: compact ? 10 : 12,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(compact ? 18 : 24),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withOpacity(0.07),
                        blurRadius: compact ? 13 : 20,
                        offset: Offset(0, compact ? 5 : 8),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => Get.back(),
                        child: Container(
                          height: compact ? 40 : 44,
                          width: compact ? 40 : 44,
                          decoration: BoxDecoration(
                            color: AppColors.background,
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: Icon(
                            Icons.arrow_back_rounded,
                            color: AppColors.textPrimary,
                            size: compact ? 19 : 22,
                          ),
                        ),
                      ),
                      SizedBox(width: compact ? 10 : 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Students',
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              className,
                              style: TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: compact ? 18 : 20,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        height: compact ? 40 : 44,
                        width: compact ? 40 : 44,
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.10),
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Icon(
                          Icons.groups_rounded,
                          color: AppColors.primary,
                          size: compact ? 20 : 23,
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: compact ? 12 : 16),

                Obx(
                  () => GlassSummaryBand(
                    title: 'Attendance • $formattedDate',
                    subtitle: 'Tap the status button to mark attendance',
                    icon: Icons.calendar_month_rounded,
                    gradientColors: const [
                      AppColors.primary,
                      Color(0xFF12808C),
                    ],
                    stats: [
                      GlassStat(
                        icon: Icons.groups_rounded,
                        label: 'Students',
                        value: controller.students.length,
                      ),
                      GlassStat(
                        icon: Icons.check_circle_rounded,
                        label: 'Present',
                        value: controller.attendance.values
                            .where((v) => v == 'Present')
                            .length,
                      ),
                      GlassStat(
                        icon: Icons.cancel_rounded,
                        label: 'Absent',
                        value: controller.attendance.values
                            .where((v) => v == 'Absent')
                            .length,
                      ),
                    ],
                  ),
                ),

                SizedBox(height: compact ? 12 : 18),

                Row(
                  children: [
                    Text(
                      'Class Students',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: compact ? 17.5 : 19,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: compact ? 9 : 10,
                        vertical: compact ? 5 : 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Obx(
                        () => Text(
                          '${controller.students.length} Students',
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                SizedBox(height: compact ? 11 : 14),

                Expanded(
                  child: Obx(() {
                    if (controller.isLoading.value &&
                        controller.students.isEmpty) {
                      return const _LoadingState(color: AppColors.primary);
                    }
                    if (controller.loadError.value.isNotEmpty &&
                        controller.students.isEmpty) {
                      return _LoadErrorState(
                        message: controller.loadError.value,
                        color: AppColors.primary,
                        onRetry: controller.refresh,
                      );
                    }
                    if (controller.students.isEmpty) {
                      return const GlassEmptyState(
                        icon: Icons.groups_rounded,
                        title: 'No students in this class yet',
                        subtitle:
                            'Students admitted by the admin will appear here.',
                      );
                    }
                    return _ResponsiveCardList(
                      itemCount: controller.students.length,
                      cardExtent: 80,
                      spacing: compact ? 8 : 10,
                      bottomPadding: 8,
                      itemBuilder: (context, index) {
                        final student = controller.students[index];
                        final name = student['name'] ?? '';
                        final studentId = student['id'] ?? '';
                        final roll = student['roll'] ?? '';
                        final avatarUrl = student['avatarUrl'] ?? '';

                        return StaggeredItem(
                          index: index,
                          child: Container(
                            height: compact ? 68 : 80,
                            padding: EdgeInsets.symmetric(
                              horizontal: compact ? 11 : 13,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(
                                compact ? 16 : 20,
                              ),
                              border: Border.all(color: AppColors.border),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.025),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                Container(
                                  height: compact ? 42 : 50,
                                  width: compact ? 42 : 50,
                                  decoration: BoxDecoration(
                                    gradient: AppColors.welcomeGradient,
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: avatarUrl.isEmpty
                                      ? Center(
                                          child: Text(
                                            name.isEmpty
                                                ? '?'
                                                : name
                                                      .substring(0, 1)
                                                      .toUpperCase(),
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: compact ? 17.5 : 19,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                        )
                                      : ClipRRect(
                                          borderRadius: BorderRadius.circular(
                                            16,
                                          ),
                                          child: Image.network(
                                            avatarUrl,
                                            fit: BoxFit.cover,
                                            errorBuilder: (_, __, ___) =>
                                                Center(
                                                  child: Text(
                                                    name.isEmpty
                                                        ? '?'
                                                        : name
                                                              .substring(0, 1)
                                                              .toUpperCase(),
                                                    style: TextStyle(
                                                      color: Colors.white,
                                                      fontSize: compact
                                                          ? 17.5
                                                          : 19,
                                                      fontWeight:
                                                          FontWeight.w800,
                                                    ),
                                                  ),
                                                ),
                                          ),
                                        ),
                                ),

                                SizedBox(width: compact ? 10 : 12),

                                Expanded(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: AppColors.textPrimary,
                                          fontSize: compact ? 13.5 : 14,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        roll.isEmpty ? 'Student' : 'Roll $roll',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: AppColors.textSecondary,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                const SizedBox(width: 8),

                                // Full performance: attendance % + history
                                // and published test results.
                                GestureDetector(
                                  onTap: () => Get.to(
                                    () => StudentPerformanceScreen(
                                      student: StudentInfo(
                                        id: studentId,
                                        name: name,
                                        roll: roll,
                                        classId: student['classId'] ?? '',
                                        className: className,
                                        avatarUrl: avatarUrl,
                                      ),
                                    ),
                                  ),
                                  child: Container(
                                    height: compact ? 40 : 44,
                                    width: compact ? 40 : 44,
                                    decoration: BoxDecoration(
                                      color: AppColors.attendance.withOpacity(
                                        0.10,
                                      ),
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(
                                        color: AppColors.attendance.withOpacity(
                                          0.18,
                                        ),
                                      ),
                                    ),
                                    child: Icon(
                                      Icons.insights_rounded,
                                      color: AppColors.attendance,
                                      size: compact ? 19 : 21,
                                    ),
                                  ),
                                ),

                                const SizedBox(width: 8),

                                Obx(() {
                                  final status = controller.getAttendance(
                                    studentId,
                                  );

                                  Color statusColor;
                                  IconData icon;

                                  if (status == 'Present') {
                                    statusColor = Colors.green;
                                    icon = Icons.check_rounded;
                                  } else if (status == 'Absent') {
                                    statusColor = Colors.redAccent;
                                    icon = Icons.close_rounded;
                                  } else if (status == 'Leave') {
                                    statusColor = const Color(0xFF8B5CF6);
                                    icon = Icons.event_busy_rounded;
                                  } else {
                                    statusColor = AppColors.primary;
                                    icon = Icons.add_task_rounded;
                                  }

                                  return GestureDetector(
                                    onTap: () {
                                      controller.markAttendance(studentId);
                                    },
                                    child: AnimatedContainer(
                                      duration: const Duration(
                                        milliseconds: 200,
                                      ),
                                      height: compact ? 40 : 44,
                                      width: compact ? 40 : 44,
                                      decoration: BoxDecoration(
                                        color: statusColor.withOpacity(0.10),
                                        borderRadius: BorderRadius.circular(14),
                                        border: Border.all(
                                          color: statusColor.withOpacity(0.15),
                                        ),
                                      ),
                                      child: Icon(
                                        icon,
                                        color: statusColor,
                                        size: compact ? 19 : 21,
                                      ),
                                    ),
                                  );
                                }),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  }),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Centres content on wide (web) screens, capped at 1280.
class _CentredContent extends StatelessWidget {
  final Widget child;
  const _CentredContent({required this.child});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1280),
        child: SizedBox(width: double.infinity, child: child),
      ),
    );
  }
}

/// 1 column on mobile, 2 from 760 content width, 3 from 1120.
class _ResponsiveCardList extends StatelessWidget {
  final int itemCount;
  final double cardExtent;
  final double spacing;
  final double bottomPadding;
  final Widget Function(BuildContext, int) itemBuilder;

  const _ResponsiveCardList({
    required this.itemCount,
    required this.cardExtent,
    required this.spacing,
    this.bottomPadding = 10,
    required this.itemBuilder,
  });

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final columns = width >= 1120 ? 3 : (width >= 760 ? 2 : 1);
        if (columns == 1) {
          return ListView.builder(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.only(bottom: bottomPadding),
            itemCount: itemCount,
            itemBuilder: (context, index) => Padding(
              padding: EdgeInsets.only(bottom: spacing),
              child: itemBuilder(context, index),
            ),
          );
        }
        return GridView.builder(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.only(bottom: bottomPadding),
          itemCount: itemCount,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: compact ? 10 : 14,
            mainAxisSpacing: spacing,
            mainAxisExtent: cardExtent,
          ),
          itemBuilder: itemBuilder,
        );
      },
    );
  }
}

class _LoadingState extends StatelessWidget {
  final Color color;
  const _LoadingState({required this.color});

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(color: color),
          SizedBox(height: compact ? 11 : 14),
          Text(
            'Loading...',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: compact ? 12 : 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _LoadErrorState extends StatelessWidget {
  final String message;
  final Color color;
  final VoidCallback onRetry;
  const _LoadErrorState({
    required this.message,
    required this.color,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            GlassEmptyState(
              icon: Icons.cloud_off_rounded,
              title: 'Something went wrong',
              subtitle: message,
              color: color,
            ),
            const SizedBox(height: 6),
            FilledButton.icon(
              onPressed: onRetry,
              style: FilledButton.styleFrom(backgroundColor: color),
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }
}
