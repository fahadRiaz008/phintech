import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:phintech/teachers_app/controllers/class_students_controller/class_students_controller.dart';
import 'package:phintech/teachers_app/utils/AppColors/app_colors.dart';
import 'package:phintech/widgets/attendance_data.dart';
import 'package:phintech/widgets/glass_polish.dart';
import 'package:phintech/widgets/people_list.dart';
import 'package:phintech/widgets/student_performance_screen.dart';

class ClassStudentsScreen extends StatefulWidget {
  final String className;

  ClassStudentsScreen({super.key, required this.className});

  @override
  State<ClassStudentsScreen> createState() => _ClassStudentsScreenState();
}

class _ClassStudentsScreenState extends State<ClassStudentsScreen> {
  late final ClassStudentsController controller = Get.put(
    ClassStudentsController(widget.className),
  );
  final _searchController = TextEditingController();
  String _query = '';

  String get className => widget.className;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool _matches(Map<String, String> st) => peopleSearchMatches(_query, [
    st['name'],
    st['roll'],
    st['email'],
    st['admissionNo'],
    className,
  ]);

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
                    color: AppColors.white,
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
                            color: AppColors.dark
                                ? AppColors.surfaceMuted
                                : AppColors.background,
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
                            Text(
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
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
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

                // Only the header above stays fixed: summary,
                // Mark All Present, search and the list all
                // scroll together as one.
                Expanded(
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.only(bottom: compact ? 4 : 6),
                    child: Column(
                      children: [
                        Obx(
                          () => GlassSummaryBand(
                            title: 'Attendance • $formattedDate',
                            subtitle:
                                'Tap the status button to mark attendance',
                            icon: Icons.calendar_month_rounded,
                            gradientColors: [
                              AppColors.primary,
                              Color(0xFF0B6E7A),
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

                        SizedBox(height: compact ? 11 : 14),

                        // One tap marks the whole class Present for today;
                        // individual students stay editable with the
                        // status toggle on each tile.
                        Obx(
                          () => SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: controller.students.isEmpty
                                  ? null
                                  : controller.markAllPresent,
                              icon: const Icon(
                                Icons.done_all_rounded,
                                size: 18,
                              ),
                              label: const Text('Mark All Present'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF15803D),
                                foregroundColor: Colors.white,
                                elevation: 0,
                                padding: EdgeInsets.symmetric(
                                  vertical: compact ? 12 : 14,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                textStyle: TextStyle(
                                  fontSize: compact ? 13.5 : 14.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                        ),

                        Obx(
                          () => Padding(
                            padding: EdgeInsets.only(top: compact ? 7 : 9),
                            child: Text(
                              controller.savedMessage.value.isEmpty
                                  ? 'Attendance auto-saves as you tap — no Save '
                                        'button needed.'
                                  : controller.savedMessage.value,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: compact ? 11.5 : 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),

                        SizedBox(height: compact ? 12 : 18),

                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Class Students',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: compact ? 17.5 : 19,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Container(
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
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: AppColors.primary,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),

                        SizedBox(height: compact ? 11 : 14),

                        Obx(
                          () => PeopleSearchField(
                            controller: _searchController,
                            hintText: 'Search students...',
                            query: _query,
                            onChanged: (v) => setState(() => _query = v),
                            resultText:
                                'Showing ${controller.students.where(_matches).length} '
                                'of ${controller.students.length} students',
                          ),
                        ),

                        SizedBox(height: compact ? 11 : 14),

                        Obx(() {
                          if (controller.isLoading.value &&
                              controller.students.isEmpty) {
                            return SizedBox(
                              height: 280,
                              child: _LoadingState(color: AppColors.primary),
                            );
                          }
                          if (controller.loadError.value.isNotEmpty &&
                              controller.students.isEmpty) {
                            return SizedBox(
                              height: 320,
                              child: _LoadErrorState(
                                message: controller.loadError.value,
                                color: AppColors.primary,
                                onRetry: controller.refresh,
                              ),
                            );
                          }
                          if (controller.students.isEmpty) {
                            return const SizedBox(
                              height: 300,
                              child: GlassEmptyState(
                                icon: Icons.groups_rounded,
                                title: 'No students in this class yet',
                                subtitle:
                                    'Students admitted by the admin will appear here.',
                              ),
                            );
                          }
                          final visible = controller.students
                              .where(_matches)
                              .toList();
                          if (visible.isEmpty) {
                            return const SizedBox(
                              height: 300,
                              child: GlassEmptyState(
                                icon: Icons.search_off_rounded,
                                title: 'No students match your search',
                                subtitle:
                                    'Try a different name or roll number.',
                              ),
                            );
                          }
                          return _ResponsiveCardList(
                            itemCount: visible.length,
                            cardExtent: 80,
                            spacing: compact ? 8 : 10,
                            bottomPadding: 8,
                            itemBuilder: (context, index) {
                              final student = visible[index];
                              final name = student['name'] ?? '';
                              final studentId = student['id'] ?? '';
                              final roll = student['roll'] ?? '';
                              final avatarUrl = student['avatarUrl'] ?? '';

                              return StaggeredItem(
                                index: index,
                                child: Obx(() {
                                  final status = controller.getAttendance(
                                    studentId,
                                  );
                                  final statusLabel = status;
                                  return PersonTile(
                                    name: name,
                                    meta:
                                        '${roll.isEmpty ? 'Student' : 'Roll $roll'}'
                                        ' • $statusLabel',
                                    avatarUrl: avatarUrl,
                                    color: AppColors.primary,
                                    pillLabel: roll.isEmpty
                                        ? null
                                        : 'Roll $roll',
                                    pillIcon: Icons.tag_rounded,
                                    actions: [
                                      PersonTileAction(
                                        icon: Icons.insights_rounded,
                                        tooltip: 'Performance',
                                        color: AppColors.attendance,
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
                                      ),
                                      _attendanceAction(studentId, status),
                                    ],
                                  );
                                }),
                              );
                            },
                          );
                        }),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Compact attendance toggle: tap cycles
  /// Not marked -> Present -> Absent -> Leave.
  Widget _attendanceAction(String studentId, String status) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    Color statusColor;
    IconData icon;
    if (status == 'Present') {
      statusColor = AppColors.dark ? AppColors.fees : Colors.green;
      icon = Icons.check_rounded;
    } else if (status == 'Absent') {
      statusColor = AppColors.dark ? AppColors.notification : Colors.redAccent;
      icon = Icons.close_rounded;
    } else if (status == 'Leave') {
      statusColor = AppColors.leave;
      icon = Icons.event_busy_rounded;
    } else {
      statusColor = AppColors.primary;
      icon = Icons.add_task_rounded;
    }
    return Tooltip(
      message: status == 'Not Marked'
          ? 'Mark attendance'
          : 'Attendance: $status (tap to change)',
      child: GestureDetector(
        onTap: () => controller.markAttendance(studentId),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: compact ? 36 : 40,
          width: compact ? 36 : 40,
          decoration: BoxDecoration(
            color: statusColor.withOpacity(0.10),
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: statusColor.withOpacity(0.18)),
          ),
          child: Icon(icon, color: statusColor, size: compact ? 18 : 20),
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
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.only(bottom: bottomPadding),
            itemCount: itemCount,
            itemBuilder: (context, index) => Padding(
              padding: EdgeInsets.only(bottom: spacing),
              child: itemBuilder(context, index),
            ),
          );
        }
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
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
              style: FilledButton.styleFrom(
                backgroundColor: color,
                foregroundColor: Colors.white,
              ),
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }
}
