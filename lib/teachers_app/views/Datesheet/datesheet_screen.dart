import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phintech/teachers_app/controllers/datesheet_controller/datesheet_controller.dart';
import 'package:phintech/teachers_app/utils/AppColors/app_colors.dart';
import 'package:phintech/widgets/glass_polish.dart';
import 'package:phintech/widgets/teaching_data.dart';
import 'package:phintech/widgets/teaching_forms.dart';

class DateSheetScreen extends StatelessWidget {
  DateSheetScreen({super.key});

  final DateSheetController controller = Get.put(DateSheetController());

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addExam(context),
        backgroundColor: AppColors.datesheet,
        foregroundColor: Colors.white,
        elevation: 6,
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'Add Exam',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = MediaQuery.of(context).size.width >= 1024;
            final grid = wide && constraints.maxWidth >= 760;
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1280),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    wide ? 28 : (compact ? 14 : 20),
                    12,
                    wide ? 28 : (compact ? 14 : 20),
                    12,
                  ),
                  child: Column(
                    children: [
                      _buildHeader(compact),
                      Obx(
                        () => controller.isLoading.value
                            ? Padding(
                                padding: EdgeInsets.only(top: compact ? 8 : 10),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.all(
                                    Radius.circular(8),
                                  ),
                                  child: LinearProgressIndicator(
                                    minHeight: 3,
                                    color: AppColors.datesheet,
                                    backgroundColor: AppColors.border,
                                  ),
                                ),
                              )
                            : SizedBox(height: compact ? 9 : 12),
                      ),
                      if (!wide) Obx(() => _buildExamBanner()),
                      if (!wide) SizedBox(height: compact ? 9 : 12),
                      Expanded(
                        child: RefreshIndicator(
                          color: AppColors.datesheet,
                          onRefresh: controller.refresh,
                          child: Obx(
                            () => SingleChildScrollView(
                              physics: const AlwaysScrollableScrollPhysics(
                                parent: BouncingScrollPhysics(),
                              ),
                              child: Padding(
                                padding: EdgeInsets.only(
                                  bottom: wide ? 420 : 88,
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (wide) ...[
                                      _buildExamBanner(),
                                      SizedBox(height: compact ? 9 : 12),
                                    ],
                                    _buildSectionHeader(compact),
                                    const SizedBox(height: 9),
                                    _buildClassFilter(),
                                    SizedBox(height: compact ? 8 : 10),
                                    _buildDateSheet(context, grid: grid),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // -------------------------------------------------------------------
  // CRUD actions
  // -------------------------------------------------------------------

  Future<void> _addExam(BuildContext context) async {
    if (controller.assignedClasses.isEmpty && !controller.isLoading.value) {
      Get.snackbar(
        'Date Sheet',
        'No classes are assigned to you yet. Ask the school admin to '
            'assign a class first.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    final exam = await showExamDialog(
      context,
      classes: controller.assignedClasses,
      initialClassId: controller.selectedClassInfo?.id,
    );
    if (exam != null) {
      await controller.saveExam(exam);
    }
  }

  Future<void> _editExam(BuildContext context, Map<String, String> item) async {
    final exam = await showExamDialog(
      context,
      classes: controller.assignedClasses,
      initial: ExamItem(
        id: item['id'] ?? '',
        classId: item['classId'] ?? '',
        className: item['class'] ?? '',
        subject: item['subject'] ?? '',
        examDate: DateTime.tryParse(item['dateRaw'] ?? '') ?? DateTime.now(),
        startTime: item['startTime'] ?? '',
        endTime: item['endTime'] ?? '',
        room: item['room'] ?? '',
        examType: item['type'] ?? 'Written',
      ),
    );
    if (exam != null) {
      await controller.saveExam(exam);
    }
  }

  Future<void> _deleteExam(
    BuildContext context,
    Map<String, String> item,
  ) async {
    final confirmed = await showTeachingConfirmDialog(
      context,
      title: 'Delete Exam?',
      message:
          '${item['subject'] ?? 'This exam'} • ${item['class'] ?? ''} '
          'on ${item['date'] ?? ''} will be removed from the date sheet.',
    );
    if (confirmed) {
      await controller.deleteExam(item['id'] ?? '');
    }
  }

  // -------------------------------------------------------------------
  // Pieces
  // -------------------------------------------------------------------

  Widget _buildHeader(bool compact) {
    return Container(
      height: compact ? 54 : 64,
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: AppColors.welcomeGradient,
        borderRadius: BorderRadius.circular(compact ? 16 : 20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(compact ? 0.13 : 0.2),
            blurRadius: compact ? 10 : 15,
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
            icon: Icon(
              Icons.arrow_back_ios_new_rounded,
              color: Colors.white,
              size: 18,
            ),
          ),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Date Sheet',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: compact ? 16.5 : 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Examination schedule',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          Tooltip(
            message: 'Refresh',
            child: PressScale(
              onTap: controller.refresh,
              child: Container(
                height: 42,
                width: 42,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.14),
                  borderRadius: BorderRadius.circular(13),
                  border: Border.all(color: Colors.white.withOpacity(0.20)),
                ),
                child: Icon(
                  Icons.refresh_rounded,
                  color: Colors.white,
                  size: compact ? 18 : 20,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            height: 42,
            width: 42,
            margin: const EdgeInsets.only(right: 12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.14),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(
              Icons.event_note_rounded,
              color: Colors.white,
              size: compact ? 20 : 23,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExamBanner() {
    final exams = controller.filteredDateSheet;
    return GlassSummaryBand(
      title: 'Examination Schedule',
      subtitle: controller.selectedClass.value == 'All Classes'
          ? 'Exams for your assigned classes'
          : 'Exams for ${controller.selectedClass.value}',
      icon: Icons.assignment_rounded,
      gradientColors: [Color(0xFF881337), AppColors.datesheet],
      stats: [
        GlassStat(
          icon: Icons.event_note_rounded,
          label: 'Exams',
          value: exams.length,
        ),
        GlassStat(
          icon: Icons.book_rounded,
          label: 'Subjects',
          value: exams.map((e) => e['subject'] ?? '').toSet().length,
        ),
        GlassStat(
          icon: Icons.groups_rounded,
          label: 'Classes',
          value: controller.assignedClasses.length,
        ),
      ],
    );
  }

  Widget _buildSectionHeader(bool compact) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Examination Schedule',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: compact ? 15 : 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(height: 2),
              Text(
                'Your assigned examination schedule',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 9.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 8 : 9,
            vertical: compact ? 5 : 6,
          ),
          decoration: BoxDecoration(
            color: AppColors.datesheet.withOpacity(0.10),
            borderRadius: BorderRadius.circular(9),
          ),
          child: Text(
            '${controller.filteredDateSheet.length} Exams',
            style: TextStyle(
              color: AppColors.datesheet,
              fontSize: 9,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildClassFilter() {
    final names = controller.classes;
    // Keep the dropdown value valid while classes load.
    final value = names.contains(controller.selectedClass.value)
        ? controller.selectedClass.value
        : 'All Classes';
    return Container(
      height: 43,
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          dropdownColor: AppColors.surfaceRaised,
          value: value,
          isExpanded: true,
          icon: Icon(
            Icons.keyboard_arrow_down_rounded,
            color: AppColors.textSecondary,
          ),
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
          items: names.map((className) {
            return DropdownMenuItem<String>(
              value: className,
              child: Row(
                children: [
                  Icon(
                    Icons.groups_rounded,
                    color: AppColors.datesheet,
                    size: 17,
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      className,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
          onChanged: (value) {
            if (value != null) {
              controller.changeClass(value);
            }
          },
        ),
      ),
    );
  }

  Widget _buildDateSheet(BuildContext context, {required bool grid}) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    final exams = controller.filteredDateSheet;

    if (controller.isLoading.value && exams.isEmpty) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 44),
        child: Center(
          child: CircularProgressIndicator(color: AppColors.datesheet),
        ),
      );
    }

    if (exams.isEmpty) {
      final noClasses = controller.assignedClasses.isEmpty;
      return Padding(
        padding: EdgeInsets.symmetric(vertical: compact ? 13 : 18),
        child: GlassEmptyState(
          icon: Icons.event_busy_rounded,
          title: noClasses
              ? 'No classes assigned yet'
              : 'No examination schedule',
          subtitle: noClasses
              ? 'Ask the school admin to assign a class, then add '
                    'exams here.'
              : 'Exams for this class will appear here. Tap Add Exam '
                    'to schedule one.',
          color: AppColors.datesheet,
        ),
      );
    }

    if (!grid) {
      return Column(
        children: [
          for (var i = 0; i < exams.length; i++)
            StaggeredItem(
              index: i,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 9),
                child: _examCard(context, exams[i]),
              ),
            ),
        ],
      );
    }

    // Wide web: two-column card grid.
    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = (constraints.maxWidth - 14) / 2;
        return Wrap(
          spacing: compact ? 10 : 14,
          runSpacing: compact ? 10 : 14,
          children: [
            for (var i = 0; i < exams.length; i++)
              SizedBox(
                width: cardWidth,
                child: StaggeredItem(
                  index: i,
                  child: _examCard(context, exams[i]),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _examCard(BuildContext context, Map<String, String> exam) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    final color = SubjectColors.of(exam['subject']);
    final dateParts = (exam['date'] ?? '').split(' ');
    final dayNumber = dateParts.isNotEmpty ? dateParts[0] : '';
    final monthShort = dateParts.length > 1 ? dateParts[1] : '';

    return Container(
      width: double.infinity,
      height: compact ? 88 : 104,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow.withOpacity(0.025),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(19),
        child: Row(
          children: [
            Container(width: 4, height: double.infinity, color: color),
            SizedBox(width: compact ? 8 : 10),
            Container(
              height: compact ? 44 : 56,
              width: compact ? 42 : 52,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [color, color.withOpacity(0.68)],
                ),
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(
                    color: color.withOpacity(compact ? 0.2 : 0.3),
                    blurRadius: 9,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    dayNumber,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: compact ? 15.5 : 17,
                      fontWeight: compact ? FontWeight.w700 : FontWeight.w800,
                    ),
                  ),
                  Text(
                    monthShort.toUpperCase(),
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.9),
                      fontSize: 7,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: compact ? 8 : 10),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: SubjectPill(subject: exam['subject'] ?? ''),
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      Icon(
                        Icons.groups_rounded,
                        color: AppColors.textSecondary,
                        size: 12,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          exam['class'] ?? '',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 9,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      if ((exam['room'] ?? '').isNotEmpty) ...[
                        const SizedBox(width: 8),
                        Icon(
                          Icons.meeting_room_outlined,
                          color: AppColors.textSecondary,
                          size: 12,
                        ),
                        const SizedBox(width: 3),
                        Flexible(
                          child: Text(
                            exam['room'] ?? '',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 9,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      Icon(
                        Icons.access_time_rounded,
                        color: AppColors.textSecondary,
                        size: 12,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          '${exam['day'] ?? ''} • ${exam['time'] ?? ''}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 8.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            Padding(
              padding: const EdgeInsets.fromLTRB(0, 9, 9, 9),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  TeachingCardMenu(
                    color: color,
                    onEdit: () => _editExam(context, exam),
                    onDelete: () => _deleteExam(context, exam),
                  ),
                  Container(
                    constraints: const BoxConstraints(maxWidth: 96),
                    padding: EdgeInsets.symmetric(
                      horizontal: compact ? 6 : 7,
                      vertical: compact ? 4 : 5,
                    ),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      exam['type'] ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: color,
                        fontSize: 7.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
