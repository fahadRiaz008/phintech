import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:phintech/teachers_app/utils/AppColors/app_colors.dart';
import 'package:phintech/widgets/glass_polish.dart';
import 'package:phintech/widgets/web_layout.dart';

import '../../controllers/admin_controller.dart';

class ManageTeachersScreen extends StatelessWidget {
  const ManageTeachersScreen({super.key});

  AdminController get _controller => Get.isRegistered<AdminController>()
      ? Get.find<AdminController>()
      : Get.put(AdminController());

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    // Fresh data (incl. profile photos) every time this screen opens.
    Future.microtask(() => controller.refreshLists());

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
              'Teachers',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w700,
                fontSize: 19,
              ),
            ),
            Text(
              'Our teachers — the pride of our school ✦',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 11.5,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
        onPressed: () => _showTeacherForm(context, controller),
        child: const Icon(Icons.add),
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
            icon: Icons.person_rounded,
            title: 'No teachers yet',
            subtitle: 'Tap the + button to add your first teacher.',
          );
        }
        return RefreshIndicator(
          onRefresh: controller.refreshLists,
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
            itemCount: controller.teachers.length + 1,
            itemBuilder: (context, index) {
              if (index == 0) {
                final assignedCount = controller.teachers.fold<int>(
                  0,
                  (sum, t) =>
                      sum +
                      (((t['assignedClasses'] as List?)?.length) ?? 0),
                );
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: GlassSummaryBand(
                    title: 'Teaching Staff',
                    subtitle: 'Our teachers — the pride of our school',
                    icon: Icons.person_rounded,
                    gradientColors: const [
                      AppColors.primary,
                      Color(0xFF777AF5),
                    ],
                    stats: [
                      GlassStat(
                        icon: Icons.people_rounded,
                        label: 'Teachers',
                        value: controller.teachers.length,
                      ),
                      GlassStat(
                        icon: Icons.meeting_room_rounded,
                        label: 'Class Assignments',
                        value: assignedCount,
                      ),
                      GlassStat(
                        icon: Icons.school_rounded,
                        label: 'Classes',
                        value: controller.classes.length,
                      ),
                    ],
                  ),
                );
              }
              final teacher = controller.teachers[index - 1];
              final assigned =
                  (teacher['assignedClasses'] as List?)?.cast<String>() ??
                      <String>[];
              final name = teacher['name']?.toString() ?? '';
              final avatarUrl = teacher['avatarUrl']?.toString() ?? '';
              final phone = teacher['phone']?.toString() ?? '';
              final qualification =
                  teacher['qualification']?.toString() ?? '';
              final subject = teacher['subject']?.toString() ?? '';
              final experience =
                  teacher['experience']?.toString() ?? '';
              final email = teacher['email']?.toString() ?? '';

              return StaggeredItem(
                index: index,
                child: Container(
                margin: const EdgeInsets.only(bottom: 16),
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
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () => _showTeacherDetails(teacher),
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
                                  gradient: AppColors.welcomeGradient,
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
                                right: 96,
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
                                      const Icon(Icons.menu_book_rounded, size: 12, color: Colors.white),
                                      const SizedBox(width: 4),
                                      Flexible(
                                        child: Text(
                                          subject.isNotEmpty ? subject : 'Teacher',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              Positioned(
                                top: 14,
                                right: 12,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    GestureDetector(
                                      onTap: () => _showTeacherForm(context, controller, existing: teacher),
                                      child: Container(
                                        height: 34, width: 34,
                                        decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withOpacity(0.22)),
                                        child: const Icon(Icons.edit_rounded, color: Colors.white, size: 17),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    GestureDetector(
                                      onTap: () => _confirmDelete(controller, teacher),
                                      child: Container(
                                        height: 34, width: 34,
                                        decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withOpacity(0.22)),
                                        child: const Icon(Icons.delete_rounded, color: Colors.white, size: 17),
                                      ),
                                    ),
                                  ],
                                ),
                              )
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
                                            style: TextStyle(color: AppColors.primary, fontSize: 19, fontWeight: FontWeight.w800),
                                          ),
                                  ),
                                ),
                              )
                            ],
                          ),
                          const SizedBox(height: 10),
                          // Name and email sit beside the photo
                          Padding(
                            padding: const EdgeInsets.fromLTRB(18, 0, 16, 0),
                            child: Row(
                              children: [
                                const SizedBox(width: 66),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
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
                                      const SizedBox(height: 2),
                                      if (email.isNotEmpty)
                                        _infoRow(Icons.mail_rounded, email),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Padding(
                            padding:
                                const EdgeInsets.fromLTRB(18, 10, 16, 16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (qualification.isNotEmpty ||
                                    experience.isNotEmpty)
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 4,
                                    children: [
                                      if (qualification.isNotEmpty)
                                        _miniChip(qualification,
                                            AppColors.calendar),
                                      if (experience.isNotEmpty)
                                        _miniChip('$experience yrs experience',
                                            AppColors.timetable),
                                    ],
                                  ),
                                if (phone.isNotEmpty ||
                                    assigned.isNotEmpty) ...[
                                  if (qualification.isNotEmpty ||
                                      experience.isNotEmpty)
                                    const SizedBox(height: 12),
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 10),
                                    decoration: BoxDecoration(
                                      color: AppColors.primary
                                          .withOpacity(0.05),
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        if (phone.isNotEmpty)
                                          _infoRow(
                                              Icons.phone_rounded, phone),
                                        if (assigned.isNotEmpty) ...[
                                          if (phone.isNotEmpty)
                                            const SizedBox(height: 7),
                                          Wrap(
                                            spacing: 6,
                                            runSpacing: 6,
                                            children: assigned
                                                .map((c) => _miniChip(
                                                    c, AppColors.primary))
                                                .toList(),
                                          ),
                                        ],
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
              ),
              );
            },
          ),
        );
      }),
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

  Widget _roundIconButton(IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 34,
        width: 34,
        decoration: BoxDecoration(
          color: color.withOpacity(0.10),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 17, color: color),
      ),
    );
  }

  void _showTeacherDetails(Map<String, dynamic> teacher) {
    String v(String key) {
      final value = teacher[key]?.toString() ?? '';
      return value.isEmpty ? '—' : value;
    }

    final experience = v('experience');
    final joiningRaw = teacher['joiningDate']?.toString() ?? '';
    final joining = joiningRaw.isEmpty
        ? '—'
        : (DateTime.tryParse(joiningRaw) != null
            ? DateFormat('dd MMM yyyy').format(DateTime.parse(joiningRaw))
            : joiningRaw);

    Get.dialog(
      AlertDialog(
        backgroundColor: AppColors.white,
        title: Text(teacher['name']?.toString() ?? 'Teacher'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _detailRow('Email', v('email')),
              _detailRow('Subject', v('subject')),
              _detailRow('Phone', v('phone')),
              _detailRow('Qualification', v('qualification')),
              _detailRow(
                'Experience',
                experience == '—' ? '—' : '$experience years',
              ),
              _detailRow('Gender', v('gender')),
              _detailRow('Joining Date', joining),
              _detailRow('Address', v('address')),
              _detailRow(
                'Assigned Classes',
                ((teacher['assignedClasses'] as List?)?.join(', ') ?? '')
                    .toString()
                    .isEmpty
                    ? '—'
                    : (teacher['assignedClasses'] as List).join(', '),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Close')),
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

  void _showTeacherForm(
    BuildContext context,
    AdminController controller, {
    Map<String, dynamic>? existing,
  }) {
    String val(String key) => existing?[key]?.toString() ?? '';

    final nameCtrl = TextEditingController(text: val('name'));
    final emailCtrl = TextEditingController(text: val('email'));
    final passwordCtrl = TextEditingController();
    final subjectCtrl = TextEditingController(text: val('subject'));
    final phoneCtrl = TextEditingController(text: val('phone'));
    final qualificationCtrl = TextEditingController(text: val('qualification'));
    final experienceCtrl = TextEditingController(text: val('experience'));
    final addressCtrl = TextEditingController(text: val('address'));
    String gender = val('gender');
    if (!['', 'Male', 'Female', 'Other'].contains(gender)) gender = '';
    String joiningDate = val('joiningDate');

    Get.dialog(
      AlertDialog(
        backgroundColor: AppColors.white,
        title: Text(existing == null ? 'Add Teacher' : 'Edit Teacher'),
        content: SingleChildScrollView(
          child: StatefulBuilder(
            builder: (context, setDialogState) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(labelText: 'Full Name'),
                  ),
                  TextField(
                    controller: emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(labelText: 'Email'),
                  ),
                  if (existing == null)
                    TextField(
                      controller: passwordCtrl,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'Password (the teacher will log in with this)',
                      ),
                    ),
                  TextField(
                    controller: subjectCtrl,
                    decoration: const InputDecoration(labelText: 'Subject'),
                  ),
                  TextField(
                    controller: phoneCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(labelText: 'Phone'),
                  ),
                  TextField(
                    controller: qualificationCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Qualification (e.g. M.Sc, B.Ed)',
                    ),
                  ),
                  TextField(
                    controller: experienceCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Experience (years)',
                    ),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: gender.isEmpty ? null : gender,
                    decoration: const InputDecoration(labelText: 'Gender'),
                    items: const [
                      DropdownMenuItem(value: 'Male', child: Text('Male')),
                      DropdownMenuItem(value: 'Female', child: Text('Female')),
                      DropdownMenuItem(value: 'Other', child: Text('Other')),
                    ],
                    onChanged: (value) {
                      setDialogState(() => gender = value ?? '');
                    },
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    readOnly: true,
                    controller: TextEditingController(
                      text: joiningDate.isEmpty
                          ? ''
                          : (DateTime.tryParse(joiningDate) != null
                              ? DateFormat('dd MMM yyyy')
                                  .format(DateTime.parse(joiningDate))
                              : joiningDate),
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Joining Date',
                      suffixIcon: Icon(Icons.calendar_month_rounded),
                    ),
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate:
                            DateTime.tryParse(joiningDate) ?? DateTime.now(),
                        firstDate: DateTime(1990),
                        lastDate: DateTime(2100),
                      );
                      if (picked != null) {
                        setDialogState(() =>
                            joiningDate = DateFormat('yyyy-MM-dd')
                                .format(picked));
                      }
                    },
                  ),
                  TextField(
                    controller: addressCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(labelText: 'Address'),
                  ),
                ],
              );
            },
          ),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.white,
            ),
            onPressed: () {
              if (nameCtrl.text.trim().isEmpty ||
                  emailCtrl.text.trim().isEmpty) {
                Get.snackbar(
                  'Required',
                  'Please enter name and email',
                  snackPosition: SnackPosition.BOTTOM,
                );
                return;
              }
              if (existing == null && passwordCtrl.text.length < 6) {
                Get.snackbar(
                  'Required',
                  'Password must be at least 6 characters',
                  snackPosition: SnackPosition.BOTTOM,
                );
                return;
              }
              final data = <String, dynamic>{
                'name': nameCtrl.text.trim(),
                'email': emailCtrl.text.trim(),
                'password': passwordCtrl.text,
                'subject': subjectCtrl.text.trim(),
                'phone': phoneCtrl.text.trim(),
                'qualification': qualificationCtrl.text.trim(),
                'experience': experienceCtrl.text.trim(),
                'gender': gender,
                'address': addressCtrl.text.trim(),
                'joiningDate': joiningDate,
                'assignedClasses': existing != null
                    ? (existing['assignedClasses'] as List?)?.cast<String>() ??
                        <String>[]
                    : <String>[],
              };
              if (existing == null) {
                controller.addTeacher(data);
              } else {
                controller.updateTeacher(existing, data);
              }
              Get.back();
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(
    AdminController controller,
    Map<String, dynamic> teacher,
  ) {
    Get.defaultDialog(
      title: 'Delete Teacher',
      middleText:
          'Are you sure you want to delete ${teacher['name']?.toString() ?? 'this teacher'}?',
      textCancel: 'Cancel',
      textConfirm: 'Delete',
      confirmTextColor: AppColors.white,
      buttonColor: AppColors.notification,
      onConfirm: () {
        controller.deleteTeacher(teacher);
        Get.back();
      },
    );
  }
}
