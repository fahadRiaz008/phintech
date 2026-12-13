import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:phintech/teachers_app/utils/AppColors/app_colors.dart';
import 'package:phintech/widgets/attendance_data.dart';
import 'package:phintech/widgets/glass_polish.dart';
import 'package:phintech/widgets/student_performance_screen.dart';
import 'package:phintech/widgets/web_layout.dart';

import '../../controllers/admin_controller.dart';

// Read-only class-wise student viewer for the Admin: pick a class,
// see its admitted students sorted by roll number, and tap any
// student to see their full record. (Adding/editing students lives
// in Admissions.)
class ClassStudentsScreen extends StatefulWidget {
  const ClassStudentsScreen({super.key});

  @override
  State<ClassStudentsScreen> createState() => _ClassStudentsScreenState();
}

class _ClassStudentsScreenState extends State<ClassStudentsScreen> {
  String? _selectedClass;

  AdminController get _controller => Get.isRegistered<AdminController>()
      ? Get.find<AdminController>()
      : Get.put(AdminController());

  @override
  void initState() {
    super.initState();
    // Fresh data (incl. profile photos) every time this screen opens.
    Future.microtask(() => _controller.refreshLists());
  }

  int _rollNum(Map<String, String> s) {
    final digits = (s['roll'] ?? '').replaceAll(RegExp(r'[^0-9]'), '');
    return int.tryParse(digits) ?? 999999;
  }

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
              'Students',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w700,
                fontSize: 19,
              ),
            ),
            Text(
              'Students of the class, in roll number order ✦',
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
        final classes = controller.classes.toList();

        if (classes.isEmpty) {
          return const GlassEmptyState(
            icon: Icons.meeting_room_rounded,
            title: 'No classes yet',
            subtitle: 'Classes will appear here once they are set up.',
            color: AppColors.calendar,
          );
        }

        // 'All' (the first chip) shows every student in the school.
        final selected = (_selectedClass != null &&
                (_selectedClass == 'All' ||
                    classes.contains(_selectedClass)))
            ? _selectedClass!
            : 'All';

        final students = (selected == 'All'
                ? controller.students.toList()
                : controller.students
                    .where((s) => s['className'] == selected)
                    .toList())
          ..sort((a, b) {
            if (selected == 'All') {
              final byClass =
                  (a['className'] ?? '').compareTo(b['className'] ?? '');
              if (byClass != 0) return byClass;
            }
            final byRoll = _rollNum(a).compareTo(_rollNum(b));
            return byRoll != 0
                ? byRoll
                : (a['name'] ?? '').compareTo(b['name'] ?? '');
          });

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: GlassSummaryBand(
                title: 'Students',
                subtitle: 'Students of the class, in roll number order',
                icon: Icons.groups_rounded,
                gradientColors: const [
                  AppColors.calendar,
                  AppColors.primary,
                ],
                stats: [
                  GlassStat(
                    icon: Icons.groups_rounded,
                    label: 'Total Students',
                    value: controller.students.length,
                  ),
                  GlassStat(
                    icon: Icons.meeting_room_rounded,
                    label: 'Classes',
                    value: classes.length,
                  ),
                  GlassStat(
                    icon: Icons.filter_list_rounded,
                    label: selected == 'All' ? 'Showing All' : selected,
                    value: students.length,
                  ),
                ],
              ),
            ),
            // Class selector chips
            SizedBox(
              height: 48,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
                itemCount: classes.length + 1,
                itemBuilder: (context, index) {
                  final cls = index == 0 ? 'All' : classes[index - 1];
                  final isSelected = cls == selected;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(cls),
                      selected: isSelected,
                      onSelected: (_) =>
                          setState(() => _selectedClass = cls),
                      labelStyle: TextStyle(
                        color: isSelected
                            ? AppColors.white
                            : AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                      backgroundColor: AppColors.white,
                      selectedColor: AppColors.primary,
                      side: BorderSide(
                        color: isSelected
                            ? AppColors.primary
                            : AppColors.border,
                      ),
                      showCheckmark: false,
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 2),
              child: Text(
                '${selected == 'All' ? 'All Classes' : selected}  •  ${students.length} student${students.length == 1 ? '' : 's'}',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Expanded(
              child: students.isEmpty
                  ? GlassEmptyState(
                      icon: Icons.school_rounded,
                      title: selected == 'All'
                          ? 'No student has been admitted yet'
                          : 'No student in this class yet',
                      subtitle:
                          'Admitted students will appear here in roll '
                          'number order.',
                      color: AppColors.calendar,
                    )
                  : RefreshIndicator(
                      onRefresh: controller.refreshLists,
                      child: ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                        itemCount: students.length,
                        itemBuilder: (context, index) {
                          final student = students[index];
                          return StaggeredItem(
                            index: index,
                            child: _studentCard(student),
                          );
                        },
                      ),
                    ),
            ),
          ],
        );
      }),
        ),
      ),
    );
  }

  Widget _studentCard(Map<String, String> student) {
    final name = student['name'] ?? '';
    final avatarUrl = student['avatarUrl'] ?? '';
    final fatherName = student['fatherName'] ?? '';
    final guardianPhone = student['guardianPhone'] ?? '';
    final roll = student['roll'] ?? '';
    final admissionNo = student['admissionNo'] ?? '';
    final className = student['className'] ?? '';
    final showClass = _selectedClass == null || _selectedClass == 'All';

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.homework.withOpacity(0.14)),
        boxShadow: [
          BoxShadow(
            color: AppColors.homework.withOpacity(0.10),
            blurRadius: 18,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => _showStudentDetails(student),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Gradient header band, photo overlaps it
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      height: 62,
                      width: double.infinity,
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [AppColors.homework, AppColors.calendar],
                        ),
                      ),
                      child: Stack(
                        children: [
                            Positioned(
                              top: -22, right: 52,
                              child: Container(height: 74, width: 74, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withOpacity(0.10))),
                            ),
                            Positioned(
                              bottom: -30, right: -12,
                              child: Container(height: 62, width: 62, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withOpacity(0.08))),
                            ),
                            Positioned(
                              top: 15,
                              right: 54,
                              child: Container(
                                constraints: const BoxConstraints(maxWidth: 128),
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.22),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.tag_rounded, size: 12, color: Colors.white),
                                    const SizedBox(width: 4),
                                    Flexible(
                                      child: Text(
                                        roll.isNotEmpty ? 'Roll $roll' : 'Student',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          Positioned(
                            top: 14,
                            right: 12,
                            child: Container(
                              height: 34,
                              width: 34,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white.withOpacity(0.22),
                              ),
                              child: const Icon(
                                Icons.chevron_right_rounded,
                                color: Colors.white,
                                size: 19,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Positioned(
                      left: 18,
                      bottom: -26,
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.white),
                        child: CircleAvatar(
                          radius: 27,
                          backgroundColor: AppColors.primary.withOpacity(0.10),
                          backgroundImage: avatarUrl.isNotEmpty ? NetworkImage(avatarUrl) : null,
                          child: avatarUrl.isNotEmpty
                              ? null
                              : Text(
                                  name.isNotEmpty ? name[0].toUpperCase() : '?',
                                  style: TextStyle(color: AppColors.homework, fontSize: 19, fontWeight: FontWeight.w800),
                                ),
                        ),
                      ),
                    )
                  ],
                ),
                const SizedBox(height: 10),
                // Name sits beside the photo
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 0, 16, 0),
                  child: Row(
                    children: [
                      const SizedBox(width: 66),
                      Expanded(
                        child: Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 10, 16, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (admissionNo.isNotEmpty ||
                          (showClass && className.isNotEmpty))
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          children: [
                            if (showClass && className.isNotEmpty)
                              _miniChip(className, AppColors.homework),
                            if (admissionNo.isNotEmpty)
                              _miniChip(
                                  'Adm $admissionNo', AppColors.calendar),
                          ],
                        ),
                      if (fatherName.isNotEmpty ||
                          guardianPhone.isNotEmpty) ...[
                        if (admissionNo.isNotEmpty ||
                            (showClass && className.isNotEmpty))
                          const SizedBox(height: 12),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 10),
                          decoration: BoxDecoration(
                            color: AppColors.homework.withOpacity(0.05),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (fatherName.isNotEmpty)
                                _infoRow(Icons.person_rounded,
                                    'Father: $fatherName'),
                              if (guardianPhone.isNotEmpty)
                                _infoRow(
                                    Icons.phone_rounded, guardianPhone),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _miniChip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 2),
      child: Row(
        children: [
          Icon(icon, size: 13, color: AppColors.textSecondary),
          const SizedBox(width: 5),
          Expanded(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showStudentDetails(Map<String, String> student) {
    String v(String key) {
      final value = student[key] ?? '';
      return value.isEmpty ? '—' : value;
    }

    final dobRaw = student['dob'] ?? '';
    final dob = dobRaw.isEmpty
        ? '—'
        : (DateTime.tryParse(dobRaw) != null
            ? DateFormat('dd MMM yyyy').format(DateTime.parse(dobRaw))
            : dobRaw);
    final avatarUrl = student['avatarUrl'] ?? '';
    final name = student['name'] ?? 'Student';

    Get.dialog(
      AlertDialog(
        backgroundColor: AppColors.white,
        title: Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: AppColors.homework.withOpacity(0.12),
              backgroundImage:
                  avatarUrl.isNotEmpty ? NetworkImage(avatarUrl) : null,
              child: avatarUrl.isNotEmpty
                  ? null
                  : Text(
                      name.isNotEmpty ? name[0].toUpperCase() : '?',
                      style: const TextStyle(
                        color: AppColors.homework,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 17),
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _detailRow('Class', v('className')),
              _detailRow('Roll No', v('roll')),
              _detailRow('Admission No', v('admissionNo')),
              _detailRow('Email', v('email')),
              _detailRow('Father / Guardian', v('fatherName')),
              _detailRow('Guardian Phone', v('guardianPhone')),
              _detailRow('Gender', v('gender')),
              _detailRow('Date of Birth', dob),
              _detailRow('Address', v('address')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Close')),
          FilledButton.icon(
            onPressed: () {
              Get.back();
              Get.to(
                () => StudentPerformanceScreen(
                  student: StudentInfo(
                    id: student['id'] ?? '',
                    name: name,
                    roll: student['roll'] ?? '',
                    className: student['className'] ?? '',
                    avatarUrl: avatarUrl,
                  ),
                ),
              );
            },
            icon: const Icon(Icons.insights_rounded, size: 17),
            label: const Text('Performance'),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.attendance,
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
