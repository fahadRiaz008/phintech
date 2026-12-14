import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:phintech/teachers_app/utils/AppColors/app_colors.dart';
import 'package:phintech/widgets/glass_polish.dart';

import 'attendance_data.dart';
import 'teaching_data.dart';

/// Shared add / edit dialogs for the Phase 2 teaching screens
/// (timetable period, exam, calendar event), in the same glass /
/// gradient style as the rest of the app (AppColors + glass_polish).
///
/// Every dialog only collects and validates input — it returns the
/// model (or null when cancelled) and the caller persists it through
/// TeachingData, so Teacher screens keep full control of saving,
/// snackbars and refreshing.

const List<String> kExamTypes = ['Written', 'Practical'];
const List<String> kEventTypes = ['Meeting', 'Holiday', 'Exam', 'Other'];

// ---------------------------------------------------------------------
// Public dialog APIs
// ---------------------------------------------------------------------

/// Add (initial == null) or edit one timetable period.
/// [initialDay] (1 = Monday .. 5 = Friday) and [initialClassId]
/// pre-fill the form when adding from a day / class filter.
Future<TimetableEntry?> showTimetableEntryDialog(
  BuildContext context, {
  required List<ClassInfo> classes,
  TimetableEntry? initial,
  int? initialDay,
  String? initialClassId,
  List<TeacherInfo> teachers = const [],
}) {
  return showDialog<TimetableEntry>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _TimetableEntryForm(
      classes: classes,
      initial: initial,
      initialDay: initialDay,
      initialClassId: initialClassId,
      teachers: teachers,
    ),
  );
}

/// Add (initial == null) or edit one exam (date sheet entry).
Future<ExamItem?> showExamDialog(
  BuildContext context, {
  required List<ClassInfo> classes,
  ExamItem? initial,
  String? initialClassId,
  DateTime? initialDate,
}) {
  return showDialog<ExamItem>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _ExamForm(
      classes: classes,
      initial: initial,
      initialClassId: initialClassId,
      initialDate: initialDate,
    ),
  );
}

/// Add (initial == null) or edit one calendar event. The class
/// dropdown includes "Whole School" (classId == null) when
/// [allowWholeSchool] is true.
Future<SchoolEvent?> showEventDialog(
  BuildContext context, {
  required List<ClassInfo> classes,
  SchoolEvent? initial,
  DateTime? initialDate,
  bool allowWholeSchool = true,
}) {
  return showDialog<SchoolEvent>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _EventForm(
      classes: classes,
      initial: initial,
      initialDate: initialDate,
      allowWholeSchool: allowWholeSchool,
    ),
  );
}

/// Glass confirm dialog used before every delete on the teaching
/// screens. Returns true only when the user confirms.
Future<bool> showTeachingConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'Delete',
  Color? color,
}) async {
  final effectiveColor = color ?? AppColors.notification;
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => _FormShell(
      title: title,
      subtitle: message,
      icon: Icons.delete_outline_rounded,
      gradientColors: [effectiveColor, effectiveColor.withOpacity(0.72)],
      child: Row(
        children: [
          Expanded(
            child: _CancelButton(
              onTap: () => Navigator.of(dialogContext).pop(false),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _GradientButton(
              label: confirmLabel,
              icon: Icons.delete_rounded,
              gradientColors: [
                effectiveColor,
                effectiveColor.withOpacity(0.72),
              ],
              onTap: () => Navigator.of(dialogContext).pop(true),
            ),
          ),
        ],
      ),
    ),
  );
  return result ?? false;
}

/// Small tinted edit / delete popup menu shared by the timetable,
/// date sheet and calendar cards.
class TeachingCardMenu extends StatelessWidget {
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final Color? _color;

  Color get color => _color ?? AppColors.primary;

  const TeachingCardMenu({
    super.key,
    required this.onEdit,
    required this.onDelete,
    Color? color,
  }) : _color = color;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      tooltip: 'More actions',
      padding: EdgeInsets.zero,
      position: PopupMenuPosition.under,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: AppColors.surfaceRaised,
      onSelected: (value) {
        if (value == 'edit') onEdit();
        if (value == 'delete') onDelete();
      },
      itemBuilder: (_) => [
        PopupMenuItem<String>(
          value: 'edit',
          child: Row(
            children: [
              Icon(Icons.edit_rounded, size: 17, color: color),
              const SizedBox(width: 10),
              Text(
                'Edit',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        PopupMenuItem<String>(
          value: 'delete',
          child: Row(
            children: [
              Icon(
                Icons.delete_outline_rounded,
                size: 17,
                color: AppColors.notification,
              ),
              SizedBox(width: 10),
              Text(
                'Delete',
                style: TextStyle(
                  color: AppColors.notification,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
      child: Container(
        height: 32,
        width: 32,
        decoration: BoxDecoration(
          color: color.withOpacity(0.09),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withOpacity(0.16)),
        ),
        child: Icon(Icons.more_vert_rounded, size: 18, color: color),
      ),
    );
  }
}

// ---------------------------------------------------------------------
// Shared form pieces
// ---------------------------------------------------------------------

/// Dialog shell: gradient header band (feature colour, soft circles,
/// glass icon tile) over a white rounded body. Centred, max width
/// 560, scrolls on small screens so nothing overflows at 320px.
class _FormShell extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final List<Color> gradientColors;
  final Widget child;

  const _FormShell({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.gradientColors,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(
        horizontal: size.width < 420 ? 14 : 24,
        vertical: 24,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 560, maxHeight: size.height - 48),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.surfaceRaised,
            borderRadius: BorderRadius.circular(26),
            border: AppColors.dark ? Border.all(color: AppColors.border) : null,
            boxShadow: [
              BoxShadow(
                color: gradientColors.first.withOpacity(0.28),
                blurRadius: 36,
                offset: const Offset(0, 16),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _header(),
              Flexible(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
                  child: child,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: bandGradient(gradientColors),
        ),
      ),
      child: ClipRect(
        child: Stack(
          children: [
            Positioned(top: -44, right: -16, child: _circle(118, 0.10)),
            Positioned(bottom: -54, left: 64, child: _circle(104, 0.07)),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
              child: Row(
                children: [
                  Container(
                    height: 46,
                    width: 46,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.16),
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: Colors.white.withOpacity(0.24)),
                    ),
                    child: Icon(icon, color: Colors.white, size: 23),
                  ),
                  const SizedBox(width: 13),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.2,
                          ),
                        ),
                        const SizedBox(height: 2),
                        // Up to 4 lines so a long confirm message
                        // (subject + class + day) is shown in full
                        // instead of being ellipsised away; the
                        // dialog body below scrolls if needed.
                        Text(
                          subtitle,
                          maxLines: 4,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.88),
                            fontSize: 11.5,
                            fontWeight: FontWeight.w500,
                            height: 1.35,
                          ),
                        ),
                      ],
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

  Widget _circle(double diameter, double opacity) {
    return Container(
      width: diameter,
      height: diameter,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withOpacity(opacity),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;

  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Text(
        text,
        style: TextStyle(
          color: AppColors.textPrimary,
          fontSize: 12,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.2,
        ),
      ),
    );
  }
}

InputDecoration _fieldDecoration({
  required String hint,
  required IconData icon,
  required Color color,
}) {
  OutlineInputBorder border(Color c, [double width = 1]) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(15),
    borderSide: BorderSide(color: c, width: width),
  );
  return InputDecoration(
    hintText: hint,
    hintStyle: TextStyle(
      color: AppColors.textSecondary,
      fontSize: 13,
      fontWeight: FontWeight.w500,
    ),
    prefixIcon: Icon(icon, size: 19, color: color),
    filled: true,
    fillColor: AppColors.dark ? AppColors.inputFill : AppColors.background,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    border: border(AppColors.border),
    enabledBorder: border(AppColors.border),
    focusedBorder: border(color, 1.4),
    errorBorder: border(AppColors.notification),
    focusedErrorBorder: border(AppColors.notification, 1.4),
    errorStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
  );
}

TextStyle get _fieldTextStyle => TextStyle(
  color: AppColors.textPrimary,
  fontSize: 13.5,
  fontWeight: FontWeight.w600,
);

class _GradientButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final List<Color> gradientColors;
  final VoidCallback? onTap;

  const _GradientButton({
    required this.label,
    required this.icon,
    required this.gradientColors,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return PressScale(
      onTap: onTap,
      child: Opacity(
        opacity: enabled ? 1 : 0.45,
        child: Container(
          height: 50,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: bandGradient(gradientColors),
            ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: gradientColors.first.withOpacity(0.32),
                blurRadius: 14,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: Colors.white, size: 18),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CancelButton extends StatelessWidget {
  final VoidCallback onTap;

  const _CancelButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return PressScale(
      onTap: onTap,
      child: Container(
        height: 50,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.dark ? AppColors.surfaceMuted : AppColors.background,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              'Cancel',
              maxLines: 1,
              softWrap: false,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Widget _formActions({
  required BuildContext context,
  required String saveLabel,
  required List<Color> gradientColors,
  required VoidCallback? onSave,
}) {
  return Row(
    children: [
      Expanded(child: _CancelButton(onTap: () => Navigator.of(context).pop())),
      const SizedBox(width: 12),
      Expanded(
        flex: 2,
        child: _GradientButton(
          label: saveLabel,
          icon: Icons.check_rounded,
          gradientColors: gradientColors,
          onTap: onSave,
        ),
      ),
    ],
  );
}

/// Tappable date / time field styled like the text fields.
class _PickerField extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _PickerField({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _FieldLabel(label),
        PressScale(
          onTap: onTap,
          child: Container(
            height: 50,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: AppColors.dark
                  ? AppColors.inputFill
                  : AppColors.background,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Icon(icon, size: 19, color: color),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _fieldTextStyle,
                  ),
                ),
                Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 18,
                  color: AppColors.textSecondary,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Single-select chip row (exam type / event type).
class _ChoiceChips extends StatelessWidget {
  final List<String> options;
  final String selected;
  final Color color;
  final ValueChanged<String> onSelected;

  const _ChoiceChips({
    required this.options,
    required this.selected,
    required this.color,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final option in options)
          PressScale(
            onTap: () => onSelected(option),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              decoration: BoxDecoration(
                gradient: option == selected
                    ? LinearGradient(
                        colors: [
                          bandShade(color),
                          bandShade(color).withOpacity(0.72),
                        ],
                      )
                    : null,
                color: option == selected
                    ? null
                    : (AppColors.dark
                          ? AppColors.surfaceMuted
                          : AppColors.background),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: option == selected
                      ? color.withOpacity(0.4)
                      : AppColors.border,
                ),
                boxShadow: option == selected
                    ? [
                        BoxShadow(
                          color: color.withOpacity(0.30),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ]
                    : null,
              ),
              child: Text(
                option,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: option == selected
                      ? Colors.white
                      : AppColors.textSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

Widget _errorText(String? message) {
  if (message == null) return const SizedBox.shrink();
  return Padding(
    padding: const EdgeInsets.only(top: 8),
    child: Row(
      children: [
        Icon(
          Icons.error_outline_rounded,
          size: 15,
          color: AppColors.notification,
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            message,
            style: TextStyle(
              color: AppColors.notification,
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    ),
  );
}

Widget _noClassesNote(String message) {
  return Container(
    width: double.infinity,
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: AppColors.notification.withOpacity(0.07),
      borderRadius: BorderRadius.circular(15),
      border: Border.all(color: AppColors.notification.withOpacity(0.20)),
    ),
    child: Row(
      children: [
        Icon(Icons.groups_rounded, size: 19, color: AppColors.notification),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            message,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              height: 1.4,
            ),
          ),
        ),
      ],
    ),
  );
}

// ---------------------------------------------------------------------
// Small helpers
// ---------------------------------------------------------------------

TimeOfDay? _parseTimeOfDay(String raw) {
  final parts = raw.trim().split(':');
  if (parts.length < 2) return null;
  final hour = int.tryParse(parts[0]);
  final minute = int.tryParse(parts[1]);
  if (hour == null || minute == null) return null;
  return TimeOfDay(hour: hour.clamp(0, 23), minute: minute.clamp(0, 59));
}

String _hhmm(TimeOfDay time) =>
    '${time.hour.toString().padLeft(2, '0')}:'
    '${time.minute.toString().padLeft(2, '0')}';

int _minutes(TimeOfDay time) => time.hour * 60 + time.minute;

/// Class dropdown options, keeping the edited row's class selectable
/// even if it is no longer in the teacher's assigned list.
List<ClassInfo> _classOptions(
  List<ClassInfo> classes, {
  String? keepId,
  String keepName = '',
}) {
  final options = [...classes];
  if (keepId != null &&
      keepId.isNotEmpty &&
      !options.any((c) => c.id == keepId)) {
    options.add(
      ClassInfo(
        id: keepId,
        name: keepName.isEmpty ? 'Current Class' : keepName,
      ),
    );
  }
  return options;
}

/// Subject options, keeping an existing non-standard subject.
List<String> _subjectOptions(String? keep) {
  final options = [...kSubjects];
  if (keep != null && keep.isNotEmpty && !options.contains(keep)) {
    options.insert(0, keep);
  }
  return options;
}

Widget _classDropdown({
  required List<ClassInfo> options,
  required String? value,
  required Color color,
  required ValueChanged<String?> onChanged,
  bool includeWholeSchool = false,
}) {
  return DropdownButtonFormField<String>(
    dropdownColor: AppColors.surfaceRaised,
    value: value,
    isExpanded: true,
    style: _fieldTextStyle,
    icon: Icon(
      Icons.keyboard_arrow_down_rounded,
      color: AppColors.textSecondary,
    ),
    decoration: _fieldDecoration(
      hint: 'Select class',
      icon: Icons.groups_rounded,
      color: color,
    ),
    items: [
      if (includeWholeSchool)
        const DropdownMenuItem<String>(
          value: '',
          child: Text('Whole School', overflow: TextOverflow.ellipsis),
        ),
      for (final cls in options)
        DropdownMenuItem<String>(
          value: cls.id,
          child: Text(cls.name, overflow: TextOverflow.ellipsis),
        ),
    ],
    validator: (v) => (v == null || (v.isEmpty && !includeWholeSchool))
        ? 'Please select a class'
        : null,
    onChanged: onChanged,
  );
}

Widget _subjectDropdown({
  required String? value,
  required Color color,
  required ValueChanged<String?> onChanged,
}) {
  return DropdownButtonFormField<String>(
    dropdownColor: AppColors.surfaceRaised,
    value: value,
    isExpanded: true,
    style: _fieldTextStyle,
    icon: Icon(
      Icons.keyboard_arrow_down_rounded,
      color: AppColors.textSecondary,
    ),
    decoration: _fieldDecoration(
      hint: 'Select subject',
      icon: Icons.book_rounded,
      color: color,
    ),
    items: [
      for (final subject in _subjectOptions(value))
        DropdownMenuItem<String>(
          value: subject,
          child: Row(
            children: [
              Icon(
                SubjectColors.iconOf(subject),
                size: 17,
                color: SubjectColors.of(subject),
              ),
              const SizedBox(width: 9),
              Flexible(child: Text(subject, overflow: TextOverflow.ellipsis)),
            ],
          ),
        ),
    ],
    validator: (v) =>
        (v == null || v.isEmpty) ? 'Please select a subject' : null,
    onChanged: onChanged,
  );
}

Future<TimeOfDay?> _pickTime(BuildContext context, TimeOfDay initial) {
  return showTimePicker(context: context, initialTime: initial);
}

Future<DateTime?> _pickDate(BuildContext context, DateTime initial) {
  final now = DateTime.now();
  return showDatePicker(
    context: context,
    initialDate: initial,
    firstDate: DateTime(now.year - 1),
    lastDate: DateTime(now.year + 3),
  );
}

String _prettyDate(DateTime date) =>
    DateFormat('EEE, dd MMM yyyy').format(date);

// ---------------------------------------------------------------------
// Timetable period form
// ---------------------------------------------------------------------

class _TimetableEntryForm extends StatefulWidget {
  final List<ClassInfo> classes;
  final TimetableEntry? initial;
  final int? initialDay;
  final String? initialClassId;

  /// When non-empty (Admin timetable), an optional teacher
  /// dropdown is shown.
  final List<TeacherInfo> teachers;

  const _TimetableEntryForm({
    required this.classes,
    this.initial,
    this.initialDay,
    this.initialClassId,
    this.teachers = const [],
  });

  @override
  State<_TimetableEntryForm> createState() => _TimetableEntryFormState();
}

class _TimetableEntryFormState extends State<_TimetableEntryForm> {
  static List<Color> get _gradient => [Color(0xFF1E40AF), AppColors.timetable];

  final _formKey = GlobalKey<FormState>();
  late final List<ClassInfo> _options;
  String? _classId;
  String? _subject;
  String? _teacherId;
  late int _day;
  late final TextEditingController _period;
  late final TextEditingController _room;
  late TimeOfDay _start;
  late TimeOfDay _end;
  String? _timeError;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    _options = _classOptions(
      widget.classes,
      keepId: initial?.classId,
      keepName: initial?.className ?? '',
    );
    _classId =
        initial?.classId ??
        widget.initialClassId ??
        (_options.length == 1 ? _options.first.id : null);
    if (_classId != null && !_options.any((c) => c.id == _classId)) {
      _classId = null;
    }
    _subject = initial?.subject;
    _teacherId = (initial?.teacherId.isNotEmpty ?? false)
        ? initial!.teacherId
        : null;
    if (_teacherId != null && !widget.teachers.any((t) => t.id == _teacherId)) {
      _teacherId = null;
    }
    _day = (initial?.dayOfWeek ?? widget.initialDay ?? 1).clamp(1, 5);
    _period = TextEditingController(
      text: initial == null ? '' : '${initial.periodNo}',
    );
    _room = TextEditingController(text: initial?.room ?? '');
    _start =
        _parseTimeOfDay(initial?.startTime ?? '') ??
        const TimeOfDay(hour: 8, minute: 0);
    _end =
        _parseTimeOfDay(initial?.endTime ?? '') ??
        const TimeOfDay(hour: 8, minute: 45);
  }

  @override
  void dispose() {
    _period.dispose();
    _room.dispose();
    super.dispose();
  }

  void _save() {
    final formOk = _formKey.currentState?.validate() ?? false;
    final timeOk = _minutes(_end) > _minutes(_start);
    setState(() {
      _timeError = timeOk ? null : 'End time must be after start time.';
    });
    if (!formOk || !timeOk || _classId == null || _subject == null) return;
    final className = _options
        .firstWhere((c) => c.id == _classId, orElse: () => _options.first)
        .name;
    Navigator.of(context).pop(
      TimetableEntry(
        id: widget.initial?.id ?? '',
        classId: _classId!,
        className: className,
        dayOfWeek: _day,
        periodNo: int.parse(_period.text.trim()),
        startTime: _hhmm(_start),
        endTime: _hhmm(_end),
        subject: _subject!,
        room: _room.text.trim(),
        teacherId: _teacherId ?? widget.initial?.teacherId ?? '',
        teacherName: _teacherId == null
            ? (widget.initial?.teacherName ?? '')
            : widget.teachers
                  .firstWhere(
                    (t) => t.id == _teacherId,
                    orElse: () => const TeacherInfo(id: '', name: ''),
                  )
                  .name,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.initial != null;
    return _FormShell(
      title: editing ? 'Edit Period' : 'Add Period',
      subtitle: editing
          ? 'Update this timetable period'
          : 'Add a period to the class timetable',
      icon: Icons.schedule_rounded,
      gradientColors: _gradient,
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_options.isEmpty) ...[
              _noClassesNote(
                'No classes found yet. Add a class first, then '
                'schedule its periods here.',
              ),
              const SizedBox(height: 16),
            ],
            const _FieldLabel('Class'),
            _classDropdown(
              options: _options,
              value: _classId,
              color: AppColors.timetable,
              onChanged: (v) => setState(() => _classId = v),
            ),
            const SizedBox(height: 15),
            const _FieldLabel('Subject'),
            _subjectDropdown(
              value: _subject,
              color: AppColors.timetable,
              onChanged: (v) => setState(() => _subject = v),
            ),
            const SizedBox(height: 15),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _FieldLabel('Day'),
                      DropdownButtonFormField<int>(
                        dropdownColor: AppColors.surfaceRaised,
                        value: _day,
                        isExpanded: true,
                        style: _fieldTextStyle,
                        icon: Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: AppColors.textSecondary,
                        ),
                        decoration: _fieldDecoration(
                          hint: 'Day',
                          icon: Icons.calendar_view_week_rounded,
                          color: AppColors.timetable,
                        ),
                        items: [
                          for (var i = 0; i < kWeekDays.length; i++)
                            DropdownMenuItem<int>(
                              value: i + 1,
                              child: Text(
                                kWeekDays[i],
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                        ],
                        onChanged: (v) =>
                            setState(() => _day = (v ?? 1).clamp(1, 5)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _FieldLabel('Period No.'),
                      TextFormField(
                        controller: _period,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        style: _fieldTextStyle,
                        decoration: _fieldDecoration(
                          hint: 'e.g. 1',
                          icon: Icons.format_list_numbered_rounded,
                          color: AppColors.timetable,
                        ),
                        validator: (v) {
                          final n = int.tryParse((v ?? '').trim());
                          if (n == null || n < 1 || n > 12) {
                            return 'Enter 1 to 12';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 15),
            Row(
              children: [
                Expanded(
                  child: _PickerField(
                    label: 'Start Time',
                    value: _start.format(context),
                    icon: Icons.access_time_rounded,
                    color: AppColors.timetable,
                    onTap: () async {
                      final picked = await _pickTime(context, _start);
                      if (picked != null && mounted) {
                        setState(() {
                          _start = picked;
                          _timeError = null;
                        });
                      }
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _PickerField(
                    label: 'End Time',
                    value: _end.format(context),
                    icon: Icons.access_time_filled_rounded,
                    color: AppColors.timetable,
                    onTap: () async {
                      final picked = await _pickTime(context, _end);
                      if (picked != null && mounted) {
                        setState(() {
                          _end = picked;
                          _timeError = null;
                        });
                      }
                    },
                  ),
                ),
              ],
            ),
            _errorText(_timeError),
            const SizedBox(height: 15),
            const _FieldLabel('Room (optional)'),
            TextFormField(
              controller: _room,
              textCapitalization: TextCapitalization.words,
              style: _fieldTextStyle,
              decoration: _fieldDecoration(
                hint: 'e.g. Room 12',
                icon: Icons.meeting_room_outlined,
                color: AppColors.timetable,
              ),
            ),
            if (widget.teachers.isNotEmpty) ...[
              const SizedBox(height: 15),
              const _FieldLabel('Teacher (optional)'),
              DropdownButtonFormField<String>(
                dropdownColor: AppColors.surfaceRaised,
                value: _teacherId,
                isExpanded: true,
                style: _fieldTextStyle,
                icon: Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: AppColors.textSecondary,
                ),
                decoration: _fieldDecoration(
                  hint: 'No teacher assigned',
                  icon: Icons.person_rounded,
                  color: AppColors.timetable,
                ),
                items: [
                  const DropdownMenuItem<String>(
                    value: null,
                    child: Text(
                      'No teacher assigned',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  for (final teacher in widget.teachers)
                    DropdownMenuItem<String>(
                      value: teacher.id,
                      child: Text(
                        teacher.name,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: (v) => setState(() => _teacherId = v),
              ),
            ],
            const SizedBox(height: 22),
            _formActions(
              context: context,
              saveLabel: editing ? 'Save Changes' : 'Add Period',
              gradientColors: _gradient,
              onSave: _options.isEmpty ? null : _save,
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------
// Exam form
// ---------------------------------------------------------------------

class _ExamForm extends StatefulWidget {
  final List<ClassInfo> classes;
  final ExamItem? initial;
  final String? initialClassId;
  final DateTime? initialDate;

  const _ExamForm({
    required this.classes,
    this.initial,
    this.initialClassId,
    this.initialDate,
  });

  @override
  State<_ExamForm> createState() => _ExamFormState();
}

class _ExamFormState extends State<_ExamForm> {
  static List<Color> get _gradient => [Color(0xFF881337), AppColors.datesheet];

  final _formKey = GlobalKey<FormState>();
  late final List<ClassInfo> _options;
  String? _classId;
  String? _subject;
  late DateTime _date;
  late TimeOfDay _start;
  late TimeOfDay _end;
  late String _type;
  late final TextEditingController _room;
  String? _timeError;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    _options = _classOptions(
      widget.classes,
      keepId: initial?.classId,
      keepName: initial?.className ?? '',
    );
    _classId =
        initial?.classId ??
        widget.initialClassId ??
        (_options.length == 1 ? _options.first.id : null);
    if (_classId != null && !_options.any((c) => c.id == _classId)) {
      _classId = null;
    }
    _subject = initial?.subject;
    _date = initial?.examDate ?? widget.initialDate ?? DateTime.now();
    _start =
        _parseTimeOfDay(initial?.startTime ?? '') ??
        const TimeOfDay(hour: 9, minute: 0);
    _end =
        _parseTimeOfDay(initial?.endTime ?? '') ??
        const TimeOfDay(hour: 11, minute: 0);
    _type = kExamTypes.contains(initial?.examType)
        ? initial!.examType
        : 'Written';
    _room = TextEditingController(text: initial?.room ?? '');
  }

  @override
  void dispose() {
    _room.dispose();
    super.dispose();
  }

  void _save() {
    final formOk = _formKey.currentState?.validate() ?? false;
    final timeOk = _minutes(_end) > _minutes(_start);
    setState(() {
      _timeError = timeOk ? null : 'End time must be after start time.';
    });
    if (!formOk || !timeOk || _classId == null || _subject == null) return;
    final className = _options
        .firstWhere((c) => c.id == _classId, orElse: () => _options.first)
        .name;
    Navigator.of(context).pop(
      ExamItem(
        id: widget.initial?.id ?? '',
        classId: _classId!,
        className: className,
        subject: _subject!,
        examDate: DateTime(_date.year, _date.month, _date.day),
        startTime: _hhmm(_start),
        endTime: _hhmm(_end),
        room: _room.text.trim(),
        examType: _type,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.initial != null;
    return _FormShell(
      title: editing ? 'Edit Exam' : 'Add Exam',
      subtitle: editing
          ? 'Update this date sheet entry'
          : 'Add an exam to the date sheet',
      icon: Icons.event_note_rounded,
      gradientColors: _gradient,
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_options.isEmpty) ...[
              _noClassesNote(
                'No classes are assigned to you yet. Ask the school '
                'admin to assign a class before adding exams.',
              ),
              const SizedBox(height: 16),
            ],
            const _FieldLabel('Class'),
            _classDropdown(
              options: _options,
              value: _classId,
              color: AppColors.datesheet,
              onChanged: (v) => setState(() => _classId = v),
            ),
            const SizedBox(height: 15),
            const _FieldLabel('Subject'),
            _subjectDropdown(
              value: _subject,
              color: AppColors.datesheet,
              onChanged: (v) => setState(() => _subject = v),
            ),
            const SizedBox(height: 15),
            _PickerField(
              label: 'Exam Date',
              value: _prettyDate(_date),
              icon: Icons.calendar_month_rounded,
              color: AppColors.datesheet,
              onTap: () async {
                final picked = await _pickDate(context, _date);
                if (picked != null && mounted) {
                  setState(() => _date = picked);
                }
              },
            ),
            const SizedBox(height: 15),
            Row(
              children: [
                Expanded(
                  child: _PickerField(
                    label: 'Start Time',
                    value: _start.format(context),
                    icon: Icons.access_time_rounded,
                    color: AppColors.datesheet,
                    onTap: () async {
                      final picked = await _pickTime(context, _start);
                      if (picked != null && mounted) {
                        setState(() {
                          _start = picked;
                          _timeError = null;
                        });
                      }
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _PickerField(
                    label: 'End Time',
                    value: _end.format(context),
                    icon: Icons.access_time_filled_rounded,
                    color: AppColors.datesheet,
                    onTap: () async {
                      final picked = await _pickTime(context, _end);
                      if (picked != null && mounted) {
                        setState(() {
                          _end = picked;
                          _timeError = null;
                        });
                      }
                    },
                  ),
                ),
              ],
            ),
            _errorText(_timeError),
            const SizedBox(height: 15),
            const _FieldLabel('Exam Type'),
            _ChoiceChips(
              options: kExamTypes,
              selected: _type,
              color: AppColors.datesheet,
              onSelected: (v) => setState(() => _type = v),
            ),
            const SizedBox(height: 15),
            const _FieldLabel('Room (optional)'),
            TextFormField(
              controller: _room,
              textCapitalization: TextCapitalization.words,
              style: _fieldTextStyle,
              decoration: _fieldDecoration(
                hint: 'e.g. Exam Hall 1',
                icon: Icons.meeting_room_outlined,
                color: AppColors.datesheet,
              ),
            ),
            const SizedBox(height: 22),
            _formActions(
              context: context,
              saveLabel: editing ? 'Save Changes' : 'Add Exam',
              gradientColors: _gradient,
              onSave: _options.isEmpty ? null : _save,
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------
// Event form
// ---------------------------------------------------------------------

class _EventForm extends StatefulWidget {
  final List<ClassInfo> classes;
  final SchoolEvent? initial;
  final DateTime? initialDate;
  final bool allowWholeSchool;

  const _EventForm({
    required this.classes,
    this.initial,
    this.initialDate,
    this.allowWholeSchool = true,
  });

  @override
  State<_EventForm> createState() => _EventFormState();
}

class _EventFormState extends State<_EventForm> {
  static List<Color> get _gradient => [Color(0xFF075985), AppColors.calendar];

  final _formKey = GlobalKey<FormState>();
  late final List<ClassInfo> _options;

  /// '' = whole school.
  String? _classId;
  late final TextEditingController _title;
  late final TextEditingController _location;
  late DateTime _date;
  late bool _allDay;
  late TimeOfDay _start;
  late TimeOfDay _end;
  late String _type;
  String? _timeError;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    _options = _classOptions(
      widget.classes,
      keepId: initial?.classId,
      keepName: initial?.className ?? '',
    );
    _classId = initial == null
        ? (widget.allowWholeSchool ? '' : null)
        : (initial.classId ?? '');
    if (_classId != null &&
        _classId!.isNotEmpty &&
        !_options.any((c) => c.id == _classId)) {
      _classId = widget.allowWholeSchool ? '' : null;
    }
    _title = TextEditingController(text: initial?.title ?? '');
    _location = TextEditingController(text: initial?.location ?? '');
    _date = initial?.date ?? widget.initialDate ?? DateTime.now();
    _allDay = initial == null
        ? false
        : initial.startTime.isEmpty && initial.endTime.isEmpty;
    _start =
        _parseTimeOfDay(initial?.startTime ?? '') ??
        const TimeOfDay(hour: 10, minute: 0);
    _end =
        _parseTimeOfDay(initial?.endTime ?? '') ??
        const TimeOfDay(hour: 11, minute: 0);
    _type = kEventTypes.contains(initial?.type) ? initial!.type : 'Other';
  }

  @override
  void dispose() {
    _title.dispose();
    _location.dispose();
    super.dispose();
  }

  void _save() {
    final formOk = _formKey.currentState?.validate() ?? false;
    final timeOk = _allDay || _minutes(_end) > _minutes(_start);
    setState(() {
      _timeError = timeOk ? null : 'End time must be after start time.';
    });
    if (!formOk || !timeOk) return;
    final classId = (_classId == null || _classId!.isEmpty) ? null : _classId;
    final className = classId == null
        ? ''
        : _options
              .firstWhere((c) => c.id == classId, orElse: () => _options.first)
              .name;
    Navigator.of(context).pop(
      SchoolEvent(
        id: widget.initial?.id ?? '',
        title: _title.text.trim(),
        date: DateTime(_date.year, _date.month, _date.day),
        startTime: _allDay ? '' : _hhmm(_start),
        endTime: _allDay ? '' : _hhmm(_end),
        location: _location.text.trim(),
        type: _type,
        classId: classId,
        className: className,
        createdBy: widget.initial?.createdBy ?? '',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.initial != null;
    final noClassesBlocked = _options.isEmpty && !widget.allowWholeSchool;
    return _FormShell(
      title: editing ? 'Edit Event' : 'Add Event',
      subtitle: editing
          ? 'Update this calendar event'
          : 'Add an event to the school calendar',
      icon: Icons.calendar_month_rounded,
      gradientColors: _gradient,
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (noClassesBlocked) ...[
              _noClassesNote(
                'No classes are assigned to you yet. Ask the school '
                'admin to assign a class before adding events.',
              ),
              const SizedBox(height: 16),
            ],
            const _FieldLabel('Event Title'),
            TextFormField(
              controller: _title,
              textCapitalization: TextCapitalization.sentences,
              style: _fieldTextStyle,
              decoration: _fieldDecoration(
                hint: 'e.g. Parent Teacher Meeting',
                icon: Icons.event_note_rounded,
                color: AppColors.calendar,
              ),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Please enter an event title'
                  : null,
            ),
            const SizedBox(height: 15),
            const _FieldLabel('Event Type'),
            _ChoiceChips(
              options: kEventTypes,
              selected: _type,
              color: AppColors.calendar,
              onSelected: (v) => setState(() => _type = v),
            ),
            const SizedBox(height: 15),
            const _FieldLabel('For'),
            _classDropdown(
              options: _options,
              value: _classId,
              color: AppColors.calendar,
              includeWholeSchool: widget.allowWholeSchool,
              onChanged: (v) => setState(() => _classId = v),
            ),
            const SizedBox(height: 15),
            _PickerField(
              label: 'Event Date',
              value: _prettyDate(_date),
              icon: Icons.calendar_month_rounded,
              color: AppColors.calendar,
              onTap: () async {
                final picked = await _pickDate(context, _date);
                if (picked != null && mounted) {
                  setState(() => _date = picked);
                }
              },
            ),
            const SizedBox(height: 15),
            Container(
              padding: const EdgeInsets.fromLTRB(14, 6, 8, 6),
              decoration: BoxDecoration(
                color: AppColors.dark
                    ? AppColors.inputFill
                    : AppColors.background,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.wb_sunny_outlined,
                    size: 19,
                    color: AppColors.calendar,
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: Text('All Day', style: _fieldTextStyle)),
                  Switch(
                    value: _allDay,
                    onChanged: (v) => setState(() {
                      _allDay = v;
                      _timeError = null;
                    }),
                  ),
                ],
              ),
            ),
            AnimatedCrossFade(
              duration: const Duration(milliseconds: 260),
              sizeCurve: Curves.easeOutCubic,
              crossFadeState: _allDay
                  ? CrossFadeState.showSecond
                  : CrossFadeState.showFirst,
              firstChild: Padding(
                padding: const EdgeInsets.only(top: 15),
                child: Row(
                  children: [
                    Expanded(
                      child: _PickerField(
                        label: 'Start Time',
                        value: _start.format(context),
                        icon: Icons.access_time_rounded,
                        color: AppColors.calendar,
                        onTap: () async {
                          final picked = await _pickTime(context, _start);
                          if (picked != null && mounted) {
                            setState(() {
                              _start = picked;
                              _timeError = null;
                            });
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _PickerField(
                        label: 'End Time',
                        value: _end.format(context),
                        icon: Icons.access_time_filled_rounded,
                        color: AppColors.calendar,
                        onTap: () async {
                          final picked = await _pickTime(context, _end);
                          if (picked != null && mounted) {
                            setState(() {
                              _end = picked;
                              _timeError = null;
                            });
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),
              secondChild: const SizedBox(width: double.infinity),
            ),
            _errorText(_timeError),
            const SizedBox(height: 15),
            const _FieldLabel('Location (optional)'),
            TextFormField(
              controller: _location,
              textCapitalization: TextCapitalization.words,
              style: _fieldTextStyle,
              decoration: _fieldDecoration(
                hint: 'e.g. School Hall',
                icon: Icons.location_on_outlined,
                color: AppColors.calendar,
              ),
            ),
            const SizedBox(height: 22),
            _formActions(
              context: context,
              saveLabel: editing ? 'Save Changes' : 'Add Event',
              gradientColors: _gradient,
              onSave: noClassesBlocked ? null : _save,
            ),
          ],
        ),
      ),
    );
  }
}
