import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:phintech/teachers_app/utils/AppColors/app_colors.dart';

import '../../controllers/admin_controller.dart';

class ManageTeachersScreen extends StatelessWidget {
  const ManageTeachersScreen({super.key});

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
          'Teachers',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
        onPressed: () => _showTeacherForm(context, controller),
        child: const Icon(Icons.add),
      ),
      body: Obx(() {
        if (controller.teachers.isEmpty) {
          return const Center(
            child: Text(
              'No teachers yet',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
          itemCount: controller.teachers.length,
          itemBuilder: (context, index) {
            final teacher = controller.teachers[index];
            final assigned =
                (teacher['assignedClasses'] as List?)?.cast<String>() ??
                    <String>[];
            final name = teacher['name']?.toString() ?? '';
            final avatarUrl = teacher['avatarUrl']?.toString() ?? '';
            final phone = teacher['phone']?.toString() ?? '';
            final qualification =
                teacher['qualification']?.toString() ?? '';

            return GestureDetector(
              onTap: () => _showTeacherDetails(teacher),
              child: Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.border),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 24,
                          backgroundColor:
                              AppColors.primary.withOpacity(0.12),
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
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                name,
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                teacher['subject']?.toString() ?? '',
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 13,
                                ),
                              ),
                              if (qualification.isNotEmpty)
                                Text(
                                  qualification,
                                  style: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 12,
                                  ),
                                ),
                              if (phone.isNotEmpty)
                                Text(
                                  phone,
                                  style: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 12,
                                  ),
                                ),
                              Text(
                                teacher['email']?.toString() ?? '',
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.edit_rounded,
                              color: AppColors.primary),
                          onPressed: () => _showTeacherForm(
                            context,
                            controller,
                            existing: teacher,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_rounded,
                              color: AppColors.notification),
                          onPressed: () =>
                              _confirmDelete(controller, teacher),
                        ),
                      ],
                    ),
                    if (assigned.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: assigned
                            .map(
                              (c) => Chip(
                                label: Text(
                                  c,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: AppColors.primary,
                                  ),
                                ),
                                backgroundColor:
                                    AppColors.primary.withOpacity(0.08),
                                side: BorderSide.none,
                                visualDensity: VisualDensity.compact,
                              ),
                            )
                            .toList(),
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        );
      }),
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
                        labelText: 'Password (teacher isi se login kare ga)',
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
                  'Password kam az kam 6 characters ka rakhen',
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
