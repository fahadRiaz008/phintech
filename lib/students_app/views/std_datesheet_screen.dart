import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phintech/students_app/Controllers/std_datesheet_controller.dart';
import 'package:phintech/teachers_app/utils/AppColors/app_colors.dart';
import 'package:phintech/widgets/glass_polish.dart';

class StdDateSheetScreen extends StatelessWidget {
  const StdDateSheetScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(StdDateSheetController());

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ModernInnerHeader(
                title: 'Examination Date Sheet',
                subtitle: 'Your exam schedule at a glance',
                icon: Icons.event_note_rounded,
                gradientColors: const [
                  Color(0xFFD94F82),
                  AppColors.datesheet,
                ],
                onBack: () => Get.back(),
              ),
              const SizedBox(height: 16),
              // Class filter as a soft modern dropdown card.
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.border),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.datesheet.withOpacity(0.07),
                      blurRadius: 12,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      height: 38,
                      width: 38,
                      decoration: BoxDecoration(
                        color: AppColors.datesheet.withOpacity(0.10),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.groups_rounded,
                        color: AppColors.datesheet,
                        size: 19,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      'Class',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    Obx(
                      () => DropdownButton<String>(
                        value: controller.selectedClass.value,
                        underline: const SizedBox(),
                        borderRadius: BorderRadius.circular(14),
                        icon: const Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: AppColors.datesheet,
                        ),
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                        items: controller.classes.map((cls) {
                          return DropdownMenuItem(
                              value: cls, child: Text(cls));
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) controller.changeClass(val);
                        },
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: Obx(() {
                  final list = controller.filteredDateSheet;

                  if (list.isEmpty) {
                    return const GlassEmptyState(
                      icon: Icons.event_busy_rounded,
                      title: 'No exams found',
                      subtitle:
                          'There is no date sheet for this class yet.',
                      color: AppColors.datesheet,
                    );
                  }

                  return ListView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.only(bottom: 10),
                    children: [
                      GlassSummaryBand(
                        title: 'Exam Overview',
                        subtitle: 'Prepare well, shine bright',
                        icon: Icons.assignment_rounded,
                        gradientColors: const [
                          Color(0xFFD94F82),
                          AppColors.datesheet,
                        ],
                        stats: [
                          GlassStat(
                            icon: Icons.event_note_rounded,
                            label: 'Exams',
                            value: list.length,
                          ),
                          GlassStat(
                            icon: Icons.book_rounded,
                            label: 'Subjects',
                            value: list
                                .map((e) => e['subject'] ?? '')
                                .toSet()
                                .length,
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      for (var index = 0; index < list.length; index++)
                        StaggeredItem(
                          index: index,
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _examCard(list[index]),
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

  Widget _examCard(Map<String, String> exam) {
    final subject = exam['subject'] ?? '';
    final color = SubjectColors.of(subject);
    final dateParts = (exam['date'] ?? '').split(' ');
    return SoftCard(
      tint: color,
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Date block in subject colour
          Container(
            width: 58,
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [color, color.withOpacity(0.68)],
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: color.withOpacity(0.32),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                Text(
                  dateParts.isNotEmpty ? dateParts[0] : '',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 19,
                    height: 1.1,
                  ),
                ),
                Text(
                  dateParts.length > 1 ? dateParts[1].toUpperCase() : '',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.9),
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(child: SubjectPill(subject: subject)),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        exam['class'] ?? '',
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 9),
                _metaRow(
                  Icons.calendar_today_rounded,
                  '${exam['day'] ?? ''} • ${exam['time'] ?? ''}',
                ),
                const SizedBox(height: 4),
                _metaRow(
                  Icons.meeting_room_outlined,
                  '${exam['room'] ?? ''} (${exam['type'] ?? ''})',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _metaRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, color: AppColors.textSecondary, size: 13),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}
