import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:phintech/teachers_app/utils/AppColors/app_colors.dart';
import 'package:phintech/widgets/glass_polish.dart';
import 'package:phintech/widgets/web_layout.dart';

import '../../controllers/admin_controller.dart';

class SchoolOverviewScreen extends StatelessWidget {
  const SchoolOverviewScreen({super.key});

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
          'Events & Exams',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width >= kWebBreakpoint
                ? double.infinity
                : 980,
          ),
          child: Obx(
        () => ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            GlassSummaryBand(
              title: 'Events & Exams',
              subtitle: 'Everything coming up at school',
              icon: Icons.event_rounded,
              gradientColors: const [
                AppColors.calendar,
                AppColors.datesheet,
              ],
              stats: [
                GlassStat(
                  icon: Icons.event_rounded,
                  label: 'Events',
                  value: controller.events.length,
                ),
                GlassStat(
                  icon: Icons.description_rounded,
                  label: 'Exams',
                  value: controller.exams.length,
                ),
                GlassStat(
                  icon: Icons.upcoming_rounded,
                  label: 'Total Upcoming',
                  value: controller.events.length + controller.exams.length,
                ),
              ],
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(child: _sectionLabel('Upcoming Events')),
                _addButton(
                  'Add Event',
                  Icons.event_rounded,
                  AppColors.calendar,
                  () => _showEventForm(context, controller),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (controller.events.isEmpty)
              const GlassEmptyState(
                icon: Icons.event_rounded,
                title: 'No events scheduled',
                subtitle: 'Tap Add Event to schedule the first one.',
                color: AppColors.calendar,
              ),
            for (var i = 0; i < controller.events.length; i++)
              StaggeredItem(
                index: i,
                child: _eventCard(context, controller, controller.events[i]),
              ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(child: _sectionLabel('Exams / Date Sheet')),
                _addButton(
                  'Add Exam',
                  Icons.description_rounded,
                  AppColors.datesheet,
                  () => _showExamForm(context, controller),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (controller.exams.isEmpty)
              const GlassEmptyState(
                icon: Icons.description_rounded,
                title: 'No exams scheduled',
                subtitle: 'Tap Add Exam to publish a date sheet.',
                color: AppColors.datesheet,
              ),
            for (var i = 0; i < controller.exams.length; i++)
              StaggeredItem(
                index: i,
                child: _examCard(context, controller, controller.exams[i]),
              ),
          ],
        ),
      ),
        ),
      ),
    );
  }

  Widget _addButton(
    String label,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return PressScale(
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: AppColors.white,
          visualDensity: VisualDensity.compact,
          elevation: 2,
          shadowColor: color.withOpacity(0.35),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        onPressed: onTap,
        icon: Icon(icon, size: 16),
        label: Text(label, style: const TextStyle(fontSize: 12)),
      ),
    );
  }

  Widget _sectionLabel(String text) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 18,
          decoration: BoxDecoration(
            gradient: AppColors.welcomeGradient,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          text,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _eventCard(
    BuildContext context,
    AdminController controller,
    Map<String, String> event,
  ) {
    final className = event['className'] ?? '';
    return Container(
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
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.calendar.withOpacity(0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.event_rounded,
              color: AppColors.calendar,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  event['title'] ?? '',
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${event['date'] ?? ''}  •  ${event['time'] ?? ''}',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
                Text(
                  event['location'] ?? '',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
                Text(
                  className.isEmpty ? 'Whole School' : className,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Chip(
            label: Text(
              event['type'] ?? '',
              style: const TextStyle(fontSize: 11, color: AppColors.calendar),
            ),
            backgroundColor: AppColors.calendar.withOpacity(0.08),
            side: BorderSide.none,
            visualDensity: VisualDensity.compact,
          ),
          IconButton(
            icon: const Icon(Icons.edit_rounded,
                color: AppColors.primary, size: 20),
            visualDensity: VisualDensity.compact,
            onPressed: () =>
                _showEventForm(context, controller, existing: event),
          ),
          IconButton(
            icon: const Icon(Icons.delete_rounded,
                color: AppColors.notification, size: 20),
            visualDensity: VisualDensity.compact,
            onPressed: () => _confirmDelete(
              'Delete Event',
              event['title'] ?? '',
              () => controller.deleteEvent(event),
            ),
          ),
        ],
      ),
    );
  }

  Widget _examCard(
    BuildContext context,
    AdminController controller,
    Map<String, String> exam,
  ) {
    return Container(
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
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.datesheet.withOpacity(0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.description_rounded,
              color: AppColors.datesheet,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  exam['subject'] ?? '',
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${exam['date'] ?? ''} (${exam['day'] ?? ''})  •  ${exam['class'] ?? ''}',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
                Text(
                  '${exam['time'] ?? ''}  •  ${exam['room'] ?? ''}',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          Chip(
            label: Text(
              exam['type'] ?? '',
              style: const TextStyle(fontSize: 11, color: AppColors.datesheet),
            ),
            backgroundColor: AppColors.datesheet.withOpacity(0.08),
            side: BorderSide.none,
            visualDensity: VisualDensity.compact,
          ),
          IconButton(
            icon: const Icon(Icons.edit_rounded,
                color: AppColors.primary, size: 20),
            visualDensity: VisualDensity.compact,
            onPressed: () =>
                _showExamForm(context, controller, existing: exam),
          ),
          IconButton(
            icon: const Icon(Icons.delete_rounded,
                color: AppColors.notification, size: 20),
            visualDensity: VisualDensity.compact,
            onPressed: () => _confirmDelete(
              'Delete Exam',
              exam['subject'] ?? '',
              () => controller.deleteExam(exam),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(String title, String name, VoidCallback onDelete) {
    Get.defaultDialog(
      title: title,
      middleText: 'Are you sure you want to delete $name?',
      textCancel: 'Cancel',
      textConfirm: 'Delete',
      confirmTextColor: AppColors.white,
      buttonColor: AppColors.notification,
      onConfirm: () {
        onDelete();
        Get.back();
      },
    );
  }

  // ---------------------------------------------------------------------------
  // Forms
  // ---------------------------------------------------------------------------
  static String _fmtDate(String raw) {
    final d = DateTime.tryParse(raw);
    return d == null ? raw : DateFormat('dd MMM yyyy').format(d);
  }

  static String _fmtTime(String raw) {
    final parts = raw.split(':');
    if (parts.length < 2) return raw;
    final dt = DateTime(2000, 1, 1, int.tryParse(parts[0]) ?? 0,
        int.tryParse(parts[1]) ?? 0);
    return DateFormat('hh:mm a').format(dt);
  }

  static String _timeRaw(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}:00';

  Widget _dateField(
    BuildContext context,
    String label,
    String raw,
    void Function(String) onPicked,
    StateSetter setDialogState,
  ) {
    return TextField(
      readOnly: true,
      controller: TextEditingController(text: raw.isEmpty ? '' : _fmtDate(raw)),
      decoration: InputDecoration(
        labelText: label,
        suffixIcon: const Icon(Icons.calendar_month_rounded),
      ),
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: DateTime.tryParse(raw) ?? DateTime.now(),
          firstDate: DateTime(2020),
          lastDate: DateTime(2100),
        );
        if (picked != null) {
          setDialogState(
              () => onPicked(DateFormat('yyyy-MM-dd').format(picked)));
        }
      },
    );
  }

  Widget _timeField(
    BuildContext context,
    String label,
    String raw,
    void Function(String) onPicked,
    StateSetter setDialogState,
  ) {
    return TextField(
      readOnly: true,
      controller: TextEditingController(text: raw.isEmpty ? '' : _fmtTime(raw)),
      decoration: InputDecoration(
        labelText: label,
        suffixIcon: const Icon(Icons.access_time_rounded),
      ),
      onTap: () async {
        final parts = raw.split(':');
        final initial = parts.length >= 2
            ? TimeOfDay(
                hour: int.tryParse(parts[0]) ?? 9,
                minute: int.tryParse(parts[1]) ?? 0,
              )
            : const TimeOfDay(hour: 9, minute: 0);
        final picked =
            await showTimePicker(context: context, initialTime: initial);
        if (picked != null) {
          setDialogState(() => onPicked(_timeRaw(picked)));
        }
      },
    );
  }

  void _showEventForm(
    BuildContext context,
    AdminController controller, {
    Map<String, String>? existing,
  }) {
    final titleCtrl =
        TextEditingController(text: existing?['title'] ?? '');
    final locationCtrl =
        TextEditingController(text: existing?['location'] ?? '');
    String dateRaw = existing?['dateRaw'] ??
        DateFormat('yyyy-MM-dd').format(DateTime.now());
    String startRaw = existing?['startRaw'] ?? '';
    String endRaw = existing?['endRaw'] ?? '';
    String type = existing?['type'] ?? 'Meeting';
    if (!['Meeting', 'Holiday', 'Exam', 'Other'].contains(type)) {
      type = 'Other';
    }
    String className = existing?['className'] ?? '';

    Get.dialog(
      AlertDialog(
        backgroundColor: AppColors.white,
        title: Text(existing == null ? 'Add Event' : 'Edit Event'),
        content: SingleChildScrollView(
          child: StatefulBuilder(
            builder: (dialogContext, setDialogState) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: titleCtrl,
                    decoration: const InputDecoration(labelText: 'Title'),
                  ),
                  _dateField(dialogContext, 'Date', dateRaw, (v) => dateRaw = v,
                      setDialogState),
                  Row(
                    children: [
                      Expanded(
                        child: _timeField(dialogContext, 'Start (optional)',
                            startRaw, (v) => startRaw = v, setDialogState),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _timeField(dialogContext, 'End (optional)',
                            endRaw, (v) => endRaw = v, setDialogState),
                      ),
                    ],
                  ),
                  TextField(
                    controller: locationCtrl,
                    decoration: const InputDecoration(labelText: 'Location'),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: type,
                    decoration: const InputDecoration(labelText: 'Type'),
                    items: const [
                      DropdownMenuItem(
                          value: 'Meeting', child: Text('Meeting')),
                      DropdownMenuItem(
                          value: 'Holiday', child: Text('Holiday')),
                      DropdownMenuItem(value: 'Exam', child: Text('Exam')),
                      DropdownMenuItem(value: 'Other', child: Text('Other')),
                    ],
                    onChanged: (value) {
                      if (value != null) setDialogState(() => type = value);
                    },
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: className,
                    decoration: const InputDecoration(
                      labelText: 'Class (empty = whole school)',
                    ),
                    items: [
                      const DropdownMenuItem<String>(
                        value: '',
                        child: Text('Whole School'),
                      ),
                      ...controller.classes.map(
                        (c) => DropdownMenuItem<String>(
                          value: c,
                          child: Text(c),
                        ),
                      ),
                    ],
                    onChanged: (value) {
                      setDialogState(() => className = value ?? '');
                    },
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
              if (titleCtrl.text.trim().isEmpty) {
                Get.snackbar(
                  'Required',
                  'Please enter the event title',
                  snackPosition: SnackPosition.BOTTOM,
                );
                return;
              }
              final data = <String, String>{
                'title': titleCtrl.text.trim(),
                'dateRaw': dateRaw,
                'startRaw': startRaw,
                'endRaw': endRaw,
                'location': locationCtrl.text.trim(),
                'type': type,
                'className': className,
              };
              if (existing == null) {
                controller.addEvent(data);
              } else {
                controller.updateEvent(existing, data);
              }
              Get.back();
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showExamForm(
    BuildContext context,
    AdminController controller, {
    Map<String, String>? existing,
  }) {
    final subjectCtrl =
        TextEditingController(text: existing?['subject'] ?? '');
    final roomCtrl = TextEditingController(text: existing?['room'] ?? '');
    String dateRaw = existing?['dateRaw'] ??
        DateFormat('yyyy-MM-dd').format(DateTime.now());
    String startRaw = existing?['startRaw'] ?? '09:00:00';
    String endRaw = existing?['endRaw'] ?? '11:00:00';
    String type = existing?['type'] ?? 'Written';
    if (!['Written', 'Practical'].contains(type)) type = 'Written';
    String className = existing?['className'] ??
        (controller.classes.isNotEmpty ? controller.classes.first : '');
    if (!controller.classes.contains(className) &&
        controller.classes.isNotEmpty) {
      className = controller.classes.first;
    }

    Get.dialog(
      AlertDialog(
        backgroundColor: AppColors.white,
        title: Text(existing == null ? 'Add Exam' : 'Edit Exam'),
        content: SingleChildScrollView(
          child: StatefulBuilder(
            builder: (dialogContext, setDialogState) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: subjectCtrl,
                    decoration: const InputDecoration(labelText: 'Subject'),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: className.isEmpty ? null : className,
                    decoration: const InputDecoration(labelText: 'Class'),
                    items: controller.classes
                        .map(
                          (c) => DropdownMenuItem<String>(
                            value: c,
                            child: Text(c),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setDialogState(() => className = value);
                      }
                    },
                  ),
                  _dateField(dialogContext, 'Exam Date', dateRaw,
                      (v) => dateRaw = v, setDialogState),
                  Row(
                    children: [
                      Expanded(
                        child: _timeField(dialogContext, 'Start Time',
                            startRaw, (v) => startRaw = v, setDialogState),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _timeField(dialogContext, 'End Time', endRaw,
                            (v) => endRaw = v, setDialogState),
                      ),
                    ],
                  ),
                  TextField(
                    controller: roomCtrl,
                    decoration: const InputDecoration(labelText: 'Room'),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: type,
                    decoration: const InputDecoration(labelText: 'Type'),
                    items: const [
                      DropdownMenuItem(
                          value: 'Written', child: Text('Written')),
                      DropdownMenuItem(
                          value: 'Practical', child: Text('Practical')),
                    ],
                    onChanged: (value) {
                      if (value != null) setDialogState(() => type = value);
                    },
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
              if (subjectCtrl.text.trim().isEmpty || className.isEmpty) {
                Get.snackbar(
                  'Required',
                  'Please enter subject and class',
                  snackPosition: SnackPosition.BOTTOM,
                );
                return;
              }
              final data = <String, String>{
                'subject': subjectCtrl.text.trim(),
                'className': className,
                'dateRaw': dateRaw,
                'startRaw': startRaw,
                'endRaw': endRaw,
                'room': roomCtrl.text.trim(),
                'type': type,
              };
              if (existing == null) {
                controller.addExam(data);
              } else {
                controller.updateExam(existing, data);
              }
              Get.back();
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}
