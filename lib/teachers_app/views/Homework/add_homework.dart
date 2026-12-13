import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phintech/teachers_app/controllers/homework_controller/homework_controller.dart';
import 'package:phintech/teachers_app/utils/AppColors/app_colors.dart';
import 'package:phintech/widgets/animated_widgets.dart';
import 'package:phintech/widgets/glass_polish.dart';
import 'package:phintech/widgets/teaching_data.dart';

class AddHomework extends StatefulWidget {
  final String className;
  final Map<String, dynamic>? homework;

  const AddHomework({super.key, required this.className, this.homework});

  @override
  State<AddHomework> createState() => _AddHomeworkState();
}

class _AddHomeworkState extends State<AddHomework> {
  final HomeworkController controller = Get.find<HomeworkController>();

  final TextEditingController titleController = TextEditingController();

  final TextEditingController descriptionController = TextEditingController();

  final List<String> subjects = kSubjects;

  String? selectedSubject;
  DateTime? selectedDate;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();

    if (widget.homework != null) {
      selectedSubject = widget.homework!['subject'];
      titleController.text = widget.homework!['title'] ?? '';
      descriptionController.text = widget.homework!['description'] ?? '';

      final rawDate = widget.homework!['dueRaw']?.toString() ?? '';
      selectedDate = DateTime.tryParse(rawDate);
      if (selectedDate == null) {
        final date = widget.homework!['dueDate'];
        if (date != null && date.toString().isNotEmpty) {
          selectedDate = DateTime.tryParse(
            _convertDateForParsing(date.toString()),
          );
        }
      }
    }
  }

  String _convertDateForParsing(String date) {
    final parts = date.split(' ');

    if (parts.length != 3) {
      return '';
    }

    const months = {
      'Jan': 1,
      'Feb': 2,
      'Mar': 3,
      'Apr': 4,
      'May': 5,
      'Jun': 6,
      'Jul': 7,
      'Aug': 8,
      'Sep': 9,
      'Oct': 10,
      'Nov': 11,
      'Dec': 12,
    };

    final month = months[parts[1]];

    if (month == null) {
      return '';
    }

    return '${parts[2]}-${month.toString().padLeft(2, '0')}-${parts[0].padLeft(2, '0')}';
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    return '${date.day.toString().padLeft(2, '0')} '
        '${months[date.month - 1]} '
        '${date.year}';
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );

    if (picked != null) {
      setState(() {
        selectedDate = picked;
      });
    }
  }

  Future<void> _saveHomework() async {
    if (_isSaving) return;
    if (selectedSubject == null) {
      Get.snackbar(
        'Required',
        'Please select a subject.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.homework,
        colorText: Colors.white,
      );
      return;
    }

    if (titleController.text.trim().isEmpty) {
      Get.snackbar(
        'Required',
        'Please enter homework title.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.homework,
        colorText: Colors.white,
      );
      return;
    }

    if (descriptionController.text.trim().isEmpty) {
      Get.snackbar(
        'Required',
        'Please enter homework description.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.homework,
        colorText: Colors.white,
      );
      return;
    }

    if (selectedDate == null) {
      Get.snackbar(
        'Required',
        'Please select due date.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.homework,
        colorText: Colors.white,
      );
      return;
    }

    final homework = {
      'classId': widget.homework?['classId'] ?? '',
      'className': widget.className,
      'subject': selectedSubject!,
      'title': titleController.text.trim(),
      'description': descriptionController.text.trim(),
      'dueDate': _formatDate(selectedDate!),
      'dueRaw':
          '${selectedDate!.year.toString().padLeft(4, '0')}-'
          '${selectedDate!.month.toString().padLeft(2, '0')}-'
          '${selectedDate!.day.toString().padLeft(2, '0')}',
    };

    setState(() => _isSaving = true);
    final saved = widget.homework == null
        ? await controller.addHomework(homework)
        : await controller.updateHomework(widget.homework!, homework);
    if (!mounted) return;
    setState(() => _isSaving = false);
    // On failure the controller already showed why; stay here so
    // nothing typed is lost.
    if (!saved) return;

    Get.back();

    Get.snackbar(
      widget.homework == null ? 'Homework Added' : 'Homework Updated',
      widget.homework == null
          ? 'Homework has been added successfully.'
          : 'Homework has been updated successfully.',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppColors.homework,
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
      borderRadius: 14,
    );
  }

  InputDecoration _inputDecoration({
    required String hint,
    required IconData icon,
  }) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon, color: AppColors.homework),
      filled: true,
      fillColor: AppColors.white,
      hintStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.homework, width: 1.5),
      ),
    );
  }

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.homework != null;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: _CentredContent(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
            child: Column(
              children: [
                Container(
                  height: 72,
                  decoration: BoxDecoration(
                    gradient: AppColors.welcomeGradient,
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withOpacity(0.22),
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      const SizedBox(width: 8),

                      IconButton(
                        onPressed: () => Get.back(),
                        icon: const Icon(
                          Icons.arrow_back_ios_new_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),

                      const SizedBox(width: 4),

                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isEditing ? 'Edit Homework' : 'Add Homework',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 21,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              widget.className,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),

                      Container(
                        margin: const EdgeInsets.only(right: 14),
                        height: 44,
                        width: 44,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.18),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.edit_note_rounded,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 22),

                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const FadeSlideIn(
                          child: Text(
                            'Homework Details',
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),

                        const SizedBox(height: 4),

                        const Text(
                          'Enter the details for this homework',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),

                        const SizedBox(height: 20),

                        const Text(
                          'Subject',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),

                        const SizedBox(height: 8),

                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: subjects.map((subject) {
                            final color = SubjectColors.of(subject);
                            final selected = selectedSubject == subject;
                            return PressScale(
                              onTap: () {
                                setState(() {
                                  selectedSubject = subject;
                                });
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 240),
                                curve: Curves.easeOutCubic,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 13,
                                  vertical: 9,
                                ),
                                decoration: BoxDecoration(
                                  gradient: selected
                                      ? LinearGradient(
                                          colors: [
                                            color,
                                            color.withOpacity(0.72),
                                          ],
                                        )
                                      : null,
                                  color: selected
                                      ? null
                                      : color.withOpacity(0.08),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: color.withOpacity(
                                      selected ? 0.4 : 0.20,
                                    ),
                                  ),
                                  boxShadow: selected
                                      ? [
                                          BoxShadow(
                                            color: color.withOpacity(0.32),
                                            blurRadius: 10,
                                            offset: const Offset(0, 4),
                                          ),
                                        ]
                                      : null,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      SubjectColors.iconOf(subject),
                                      color: selected ? Colors.white : color,
                                      size: 14,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      subject,
                                      style: TextStyle(
                                        color: selected ? Colors.white : color,
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 18),

                        const Text(
                          'Homework Title',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),

                        const SizedBox(height: 8),

                        TextField(
                          controller: titleController,
                          decoration: _inputDecoration(
                            hint: 'Enter homework title',
                            icon: Icons.title_rounded,
                          ),
                        ),

                        const SizedBox(height: 18),

                        const Text(
                          'Description',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),

                        const SizedBox(height: 8),

                        TextField(
                          controller: descriptionController,
                          maxLines: 5,
                          decoration: _inputDecoration(
                            hint: 'Enter homework instructions',
                            icon: Icons.description_rounded,
                          ),
                        ),

                        const SizedBox(height: 18),

                        const Text(
                          'Due Date',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),

                        const SizedBox(height: 8),

                        GestureDetector(
                          onTap: _selectDate,
                          child: Container(
                            height: 58,
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            decoration: BoxDecoration(
                              color: AppColors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.calendar_month_rounded,
                                  color: AppColors.homework,
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  selectedDate == null
                                      ? 'Select due date'
                                      : _formatDate(selectedDate!),
                                  style: TextStyle(
                                    color: selectedDate == null
                                        ? AppColors.textSecondary
                                        : AppColors.textPrimary,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const Spacer(),
                                const Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  color: AppColors.textSecondary,
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 28),

                        PressScale(
                          onTap: _isSaving ? null : _saveHomework,
                          child: Container(
                            width: double.infinity,
                            height: 56,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [AppColors.homework, Color(0xFF00C2A8)],
                              ),
                              borderRadius: BorderRadius.circular(18),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.homework.withOpacity(0.35),
                                  blurRadius: 16,
                                  offset: const Offset(0, 7),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                if (_isSaving)
                                  const SizedBox(
                                    height: 19,
                                    width: 19,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2.2,
                                    ),
                                  )
                                else
                                  const Icon(
                                    Icons.publish_rounded,
                                    color: Colors.white,
                                    size: 19,
                                  ),
                                const SizedBox(width: 8),
                                Text(
                                  _isSaving
                                      ? 'Saving...'
                                      : isEditing
                                      ? 'Update Homework'
                                      : 'Publish Homework',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 20),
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
}

/// Centres content on wide (web) screens, capped at 960 for a readable form.
class _CentredContent extends StatelessWidget {
  final Widget child;
  const _CentredContent({required this.child});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 960),
        child: SizedBox(width: double.infinity, child: child),
      ),
    );
  }
}
