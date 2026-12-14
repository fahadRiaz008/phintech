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
      // Dark picker surface in dark mode; light keeps the
      // app theme exactly as before.
      builder: (context, child) {
        if (!AppColors.dark) return child!;
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.dark(
              primary: AppColors.homework,
              surface: AppColors.white,
              onSurface: AppColors.textPrimary,
            ),
            dialogTheme: DialogThemeData(
              backgroundColor: AppColors.white,
              surfaceTintColor: Colors.transparent,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        selectedDate = picked;
      });
    }
  }

  Future<void> _saveHomework() async {
    final compact = MediaQuery.sizeOf(context).width < 600;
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
      margin: EdgeInsets.all(compact ? 13 : 16),
      borderRadius: 14,
    );
  }

  InputDecoration _inputDecoration({
    required String hint,
    required IconData icon,
  }) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon, color: AppColors.homework),
      filled: true,
      fillColor: AppColors.dark ? AppColors.inputFill : AppColors.white,
      hintStyle: TextStyle(
        color: AppColors.textSecondary,
        fontSize: compact ? 12 : 13,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: AppColors.homework, width: 1.5),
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
    final compact = MediaQuery.sizeOf(context).width < 600;
    final isEditing = widget.homework != null;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: _CentredContent(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              compact ? 14 : 20,
              compact ? 11 : 14,
              compact ? 14 : 20,
              compact ? 12 : 16,
            ),
            child: Column(
              children: [
                Container(
                  // minHeight, not fixed: a long class name wraps
                  // to two lines instead of overflowing the band.
                  constraints: BoxConstraints(minHeight: compact ? 60 : 72),
                  padding: EdgeInsets.symmetric(vertical: compact ? 8 : 10),
                  decoration: BoxDecoration(
                    gradient: AppColors.welcomeGradient,
                    borderRadius: BorderRadius.circular(compact ? 18 : 22),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withOpacity(
                          compact ? 0.14 : 0.22,
                        ),
                        blurRadius: compact ? 12 : 18,
                        offset: Offset(0, compact ? 5 : 8),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      const SizedBox(width: 8),

                      IconButton(
                        onPressed: () => Get.back(),
                        icon: Icon(
                          Icons.arrow_back_ios_new_rounded,
                          color: Colors.white,
                          size: compact ? 18 : 20,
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
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: compact ? 18.5 : 21,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              widget.className,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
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
                        height: compact ? 40 : 44,
                        width: compact ? 40 : 44,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.18),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(
                          Icons.edit_note_rounded,
                          color: Colors.white,
                          size: compact ? 20 : 24,
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: compact ? 14 : 22),

                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        FadeSlideIn(
                          child: Text(
                            'Homework Details',
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: compact ? 19 : 22,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),

                        const SizedBox(height: 4),

                        Text(
                          'Enter the details for this homework',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: compact ? 12 : 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),

                        SizedBox(height: compact ? 12 : 20),

                        Text(
                          'Subject',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: compact ? 12 : 13,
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
                                padding: EdgeInsets.symmetric(
                                  horizontal: compact ? 11 : 13,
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
                                  borderRadius: BorderRadius.circular(
                                    compact ? 16 : 20,
                                  ),
                                  border: Border.all(
                                    color: color.withOpacity(
                                      selected ? 0.4 : 0.20,
                                    ),
                                  ),
                                  boxShadow: selected
                                      ? [
                                          BoxShadow(
                                            color: color.withOpacity(
                                              compact ? 0.21 : 0.32,
                                            ),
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
                                        fontSize: compact ? 12 : 12.5,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                        SizedBox(height: compact ? 12 : 18),

                        Text(
                          'Homework Title',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: compact ? 12 : 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),

                        const SizedBox(height: 8),

                        TextField(
                          controller: titleController,
                          style: TextStyle(color: AppColors.textPrimary),
                          decoration: _inputDecoration(
                            hint: 'Enter homework title',
                            icon: Icons.title_rounded,
                          ),
                        ),

                        SizedBox(height: compact ? 12 : 18),

                        Text(
                          'Description',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: compact ? 12 : 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),

                        const SizedBox(height: 8),

                        TextField(
                          controller: descriptionController,
                          style: TextStyle(color: AppColors.textPrimary),
                          maxLines: 5,
                          decoration: _inputDecoration(
                            hint: 'Enter homework instructions',
                            icon: Icons.description_rounded,
                          ),
                        ),

                        SizedBox(height: compact ? 12 : 18),

                        Text(
                          'Due Date',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: compact ? 12 : 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),

                        const SizedBox(height: 8),

                        GestureDetector(
                          onTap: _selectDate,
                          child: Container(
                            height: 58,
                            width: double.infinity,
                            padding: EdgeInsets.symmetric(
                              horizontal: compact ? 14 : 16,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.dark
                                  ? AppColors.inputFill
                                  : AppColors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.calendar_month_rounded,
                                  color: AppColors.homework,
                                ),
                                SizedBox(width: compact ? 10 : 12),
                                Text(
                                  selectedDate == null
                                      ? 'Select due date'
                                      : _formatDate(selectedDate!),
                                  style: TextStyle(
                                    color: selectedDate == null
                                        ? AppColors.textSecondary
                                        : AppColors.textPrimary,
                                    fontSize: compact ? 12 : 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const Spacer(),
                                Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  color: AppColors.textSecondary,
                                ),
                              ],
                            ),
                          ),
                        ),

                        SizedBox(height: compact ? 18 : 28),

                        PressScale(
                          onTap: _isSaving ? null : _saveHomework,
                          child: Container(
                            width: double.infinity,
                            height: compact ? 50 : 56,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [AppColors.homework, Color(0xFF0F766E)],
                              ),
                              borderRadius: BorderRadius.circular(18),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.homework.withOpacity(
                                    compact ? 0.23 : 0.35,
                                  ),
                                  blurRadius: compact ? 10 : 16,
                                  offset: Offset(0, compact ? 4 : 7),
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
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: compact ? 14 : 15,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        SizedBox(height: compact ? 12 : 20),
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
