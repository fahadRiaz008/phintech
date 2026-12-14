import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phintech/teachers_app/utils/AppColors/app_colors.dart';
import 'package:phintech/widgets/attendance_data.dart';
import 'package:phintech/widgets/glass_polish.dart';
import 'package:phintech/widgets/teaching_data.dart';
import 'package:phintech/widgets/teaching_forms.dart';

/// Admin timetable management. The timetable belongs to the Admin:
/// teachers and students only view it. The Admin picks any class,
/// sees its week day by day, and adds / edits / deletes periods
/// (with an optional teacher per period).
class AdminTimetableScreen extends StatefulWidget {
  /// Injected data for tests / previews; when null the screen
  /// loads live data from Supabase.
  final List<ClassInfo>? initialClasses;
  final List<TeacherInfo>? initialTeachers;
  final List<TimetableEntry>? initialEntries;

  const AdminTimetableScreen({
    super.key,
    this.initialClasses,
    this.initialTeachers,
    this.initialEntries,
  });

  @override
  State<AdminTimetableScreen> createState() => _AdminTimetableScreenState();
}

class _AdminTimetableScreenState extends State<AdminTimetableScreen> {
  static const _gradient = [Color(0xFF9D4EDD), AppColors.timetable];
  static const _shortDays = ['MON', 'TUE', 'WED', 'THU', 'FRI'];

  List<ClassInfo> _classes = const [];
  List<TeacherInfo> _teachers = const [];
  List<TimetableEntry> _entries = const [];
  String? _classId;
  int _day = _clampSchoolDay(DateTime.now().weekday);
  bool _loading = true;
  bool _saving = false;
  String? _error;

  static int _clampSchoolDay(int weekday) =>
      weekday >= 1 && weekday <= 5 ? weekday : 1;

  bool get _injected => widget.initialClasses != null;

  ClassInfo? get _selectedClass {
    for (final cls in _classes) {
      if (cls.id == _classId) return cls;
    }
    return _classes.isEmpty ? null : _classes.first;
  }

  List<TimetableEntry> get _dayEntries {
    final list = _entries.where((e) => e.dayOfWeek == _day).toList()
      ..sort((a, b) => a.periodNo.compareTo(b.periodNo));
    return list;
  }

  int _countForDay(int day) => _entries.where((e) => e.dayOfWeek == day).length;

  String _teacherName(TimetableEntry entry) {
    if (entry.teacherName.isNotEmpty) return entry.teacherName;
    for (final teacher in _teachers) {
      if (teacher.id == entry.teacherId) return teacher.name;
    }
    return '';
  }

  @override
  void initState() {
    super.initState();
    if (_injected) {
      _classes = widget.initialClasses!;
      _teachers = widget.initialTeachers ?? const [];
      _entries = widget.initialEntries ?? const [];
      _classId = _classes.isEmpty ? null : _classes.first.id;
      _loading = false;
    } else {
      _load();
    }
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await Future.wait<dynamic>([
        AttendanceData.allClasses(),
        TeachingData.allTeachers(),
      ]);
      final classes = results[0] as List<ClassInfo>;
      final teachers = results[1] as List<TeacherInfo>;
      final classId = (_classId != null &&
              classes.any((c) => c.id == _classId))
          ? _classId
          : (classes.isEmpty ? null : classes.first.id);
      final entries = classId == null
          ? const <TimetableEntry>[]
          : await TeachingData.timetableForClasses([classId]);
      if (!mounted) return;
      setState(() {
        _classes = classes;
        _teachers = teachers;
        _classId = classId;
        _entries = entries;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Could not load the timetable. Please try again.';
      });
    }
  }

  Future<void> _selectClass(String classId) async {
    if (classId == _classId) return;
    setState(() {
      _classId = classId;
      _loading = true;
      _error = null;
    });
    if (_injected) {
      setState(() => _loading = false);
      return;
    }
    try {
      final entries = await TeachingData.timetableForClasses([classId]);
      if (!mounted) return;
      setState(() {
        _entries = entries;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Could not load this class timetable. Please try again.';
      });
    }
  }

  Future<void> _addPeriod() async {
    final entry = await showTimetableEntryDialog(
      context,
      classes: _classes,
      teachers: _teachers,
      initialDay: _day,
      initialClassId: _classId,
    );
    if (entry != null) await _save(entry);
  }

  Future<void> _editPeriod(TimetableEntry item) async {
    final entry = await showTimetableEntryDialog(
      context,
      classes: _classes,
      teachers: _teachers,
      initial: item,
    );
    if (entry != null) await _save(entry);
  }

  Future<void> _save(TimetableEntry entry) async {
    // One period per slot: block a clash with an existing period
    // of the same class, day and period number.
    final sameClass = entry.classId == _classId
        ? _entries
        : await TeachingData.timetableForClasses([entry.classId]);
    final conflict = findTimetableConflict(sameClass, entry);
    if (conflict != null) {
      Get.snackbar(
        'Timetable',
        'Period ${entry.periodNo} on ${kWeekDays[entry.dayOfWeek - 1]} '
            'already has ${conflict.subject} for '
            '${entry.className.isEmpty ? 'this class' : entry.className}. '
            'Edit or delete that period first.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    setState(() => _saving = true);
    try {
      await TeachingData.saveTimetableEntry(entry);
      if (!mounted) return;
      setState(() {
        _day = entry.dayOfWeek;
        _saving = false;
      });
      if (entry.classId != _classId) {
        await _selectClass(entry.classId);
      } else {
        await _load();
      }
      Get.snackbar(
        'Timetable',
        entry.id.isEmpty ? 'Period added successfully.' : 'Period updated.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      Get.snackbar(
        'Timetable',
        'Could not save this period. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> _deletePeriod(TimetableEntry item) async {
    final confirmed = await showTeachingConfirmDialog(
      context,
      title: 'Delete Period?',
      message:
          '${item.subject} • ${_selectedClass?.name ?? item.className} '
          'on ${kWeekDays[item.dayOfWeek - 1]} (Period ${item.periodNo}) '
          'will be removed from the timetable.',
    );
    if (!confirmed) return;
    setState(() => _saving = true);
    try {
      await TeachingData.deleteTimetableEntry(item.id);
      if (!mounted) return;
      setState(() => _saving = false);
      await _load();
      Get.snackbar(
        'Timetable',
        'Period deleted.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      Get.snackbar(
        'Timetable',
        'Could not delete this period. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: (_loading || _saving || _classes.isEmpty)
            ? null
            : _addPeriod,
        backgroundColor: AppColors.timetable,
        foregroundColor: AppColors.white,
        elevation: 6,
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'Add Period',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = MediaQuery.of(context).size.width >= 1024;
            final twoColumn = wide && constraints.maxWidth >= 760;
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1280),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    wide ? 28 : 20,
                    12,
                    wide ? 28 : 20,
                    12,
                  ),
                  child: Column(
                    children: [
                      _buildHeader(),
                      if (_loading || _saving)
                        const Padding(
                          padding: EdgeInsets.only(top: 10),
                          child: ClipRRect(
                            borderRadius: BorderRadius.all(
                              Radius.circular(8),
                            ),
                            child: LinearProgressIndicator(
                              minHeight: 3,
                              color: AppColors.timetable,
                              backgroundColor: AppColors.border,
                            ),
                          ),
                        )
                      else
                        const SizedBox(height: 12),
                      Expanded(
                        child: RefreshIndicator(
                          color: AppColors.timetable,
                          onRefresh: _injected ? () async {} : _load,
                          child: SingleChildScrollView(
                            physics: const AlwaysScrollableScrollPhysics(
                              parent: BouncingScrollPhysics(),
                            ),
                            child: _buildBody(
                              wide: wide,
                              twoColumn: twoColumn,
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

  Widget _buildBody({required bool wide, required bool twoColumn}) {
    if (_error != null && _classes.isEmpty) {
      return Padding(
        padding: const EdgeInsets.only(top: 40, bottom: 92),
        child: Column(
          children: [
            GlassEmptyState(
              icon: Icons.cloud_off_rounded,
              title: 'Something went wrong',
              subtitle: _error,
              color: AppColors.timetable,
            ),
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: _load,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.timetable,
              ),
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Try Again'),
            ),
          ],
        ),
      );
    }

    final schedule = _dayEntries;
    final mainColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GlassSummaryBand(
          title: 'Class Timetable',
          subtitle:
              '${_selectedClass?.name ?? 'No class selected'} • '
              '${kWeekDays[_day - 1]} at a glance',
          icon: Icons.schedule_rounded,
          gradientColors: _gradient,
          stats: [
            GlassStat(
              icon: Icons.view_timeline_rounded,
              label: 'Periods',
              value: schedule.length,
            ),
            GlassStat(
              icon: Icons.book_rounded,
              label: 'Subjects',
              value: schedule.map((e) => e.subject).toSet().length,
            ),
            GlassStat(
              icon: Icons.calendar_view_week_rounded,
              label: 'Week Total',
              value: _entries.length,
            ),
          ],
        ),
        const SizedBox(height: 14),
        _buildClassFilter(),
        const SizedBox(height: 12),
        _buildDaySelector(),
        const SizedBox(height: 14),
        _buildScheduleHeader(schedule.length),
        const SizedBox(height: 9),
        _buildSchedule(schedule),
      ],
    );

    if (!twoColumn) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 92),
        child: mainColumn,
      );
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 92),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: 5, child: mainColumn),
          const SizedBox(width: 18),
          SizedBox(width: 320, child: _buildWeekOverview()),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      height: 64,
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: AppColors.welcomeGradient,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.20),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Get.back(),
            icon: const Icon(
              Icons.arrow_back_ios_new_rounded,
              color: AppColors.white,
              size: 18,
            ),
          ),
          const Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Timetable',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Manage every class schedule',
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
              onTap: _injected ? null : _load,
              child: Container(
                height: 42,
                width: 42,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.14),
                  borderRadius: BorderRadius.circular(13),
                  border: Border.all(color: Colors.white.withOpacity(0.20)),
                ),
                child: const Icon(
                  Icons.refresh_rounded,
                  color: AppColors.white,
                  size: 20,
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
            child: const Icon(
              Icons.schedule_rounded,
              color: AppColors.white,
              size: 23,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildClassFilter() {
    if (_classes.isEmpty) return const SizedBox.shrink();
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: _classes.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final cls = _classes[index];
          final selected = cls.id == _classId;
          return PressScale(
            onTap: () => _selectClass(cls.id),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 240),
              curve: Curves.easeOutCubic,
              padding: const EdgeInsets.symmetric(horizontal: 15),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                gradient: selected
                    ? const LinearGradient(colors: _gradient)
                    : null,
                color: selected ? null : AppColors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: selected
                      ? AppColors.timetable.withOpacity(0.4)
                      : AppColors.border,
                ),
                boxShadow: selected
                    ? [
                        BoxShadow(
                          color: AppColors.timetable.withOpacity(0.32),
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
                    Icons.groups_rounded,
                    size: 15,
                    color: selected
                        ? AppColors.white
                        : AppColors.textSecondary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    cls.name,
                    style: TextStyle(
                      color: selected
                          ? AppColors.white
                          : AppColors.textSecondary,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildDaySelector() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.timetable.withOpacity(0.08),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: List.generate(_shortDays.length, (index) {
          final day = index + 1;
          return Expanded(
            child: DayChip(
              label: _shortDays[index],
              selected: _day == day,
              isToday: DateTime.now().weekday == day,
              color: AppColors.timetable,
              onTap: () => setState(() => _day = day),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildScheduleHeader(int count) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                kWeekDays[_day - 1],
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${_selectedClass?.name ?? ''} periods',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.timetable.withOpacity(0.10),
            borderRadius: BorderRadius.circular(9),
          ),
          child: Text(
            '$count Periods',
            style: const TextStyle(
              color: AppColors.timetable,
              fontSize: 9,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSchedule(List<TimetableEntry> schedule) {
    if (_loading && schedule.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 44),
        child: Center(
          child: CircularProgressIndicator(color: AppColors.timetable),
        ),
      );
    }
    if (_classes.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 18),
        child: GlassEmptyState(
          icon: Icons.groups_rounded,
          title: 'No classes yet',
          subtitle:
              'Classes will appear here once they are set up, then '
              'you can schedule their periods.',
          color: AppColors.timetable,
        ),
      );
    }
    if (schedule.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 18),
        child: GlassEmptyState(
          icon: Icons.event_busy_rounded,
          title: 'No periods scheduled',
          subtitle:
              'Tap Add Period to schedule the first '
              '${kWeekDays[_day - 1]} period for '
              '${_selectedClass?.name ?? 'this class'}.',
          color: AppColors.timetable,
        ),
      );
    }
    return Column(
      children: List.generate(schedule.length, (index) {
        final item = schedule[index];
        final teacher = _teacherName(item);
        final metaParts = [
          'P${item.periodNo}',
          if (teacher.isNotEmpty) teacher,
          if (item.room.isNotEmpty) item.room,
        ];
        return StaggeredItem(
          index: index,
          child: TimelineTile(
            time: timeRange(item.startTime, item.endTime),
            periodLabel: 'P${item.periodNo}',
            subject: item.subject,
            meta: metaParts.join(' • '),
            isLast: index == schedule.length - 1,
            highlighted: index == 0,
            trailing: TeachingCardMenu(
              color: SubjectColors.of(item.subject),
              onEdit: () => _editPeriod(item),
              onDelete: () => _deletePeriod(item),
            ),
          ),
        );
      }),
    );
  }

  /// Wide-web side panel: per-day period counts for the week.
  Widget _buildWeekOverview() {
    final counts = [for (var day = 1; day <= 5; day++) _countForDay(day)];
    final maxCount = counts.fold(0, (a, b) => a > b ? a : b);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.timetable.withOpacity(0.08),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 38,
                width: 38,
                decoration: BoxDecoration(
                  color: AppColors.timetable.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.calendar_view_week_rounded,
                  color: AppColors.timetable,
                  size: 19,
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Week Overview',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${_selectedClass?.name ?? ''} periods per day',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          for (var day = 1; day <= 5; day++) ...[
            _weekDayRow(day, counts[day - 1], maxCount),
            if (day < 5) const SizedBox(height: 10),
          ],
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.timetable.withOpacity(0.14),
                  AppColors.timetable.withOpacity(0.06),
                ],
              ),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(
                color: AppColors.timetable.withOpacity(0.20),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.view_timeline_rounded,
                  color: AppColors.timetable,
                  size: 18,
                ),
                const SizedBox(width: 9),
                const Expanded(
                  child: Text(
                    'Total this week',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                CountUpText(
                  value: _entries.length,
                  style: const TextStyle(
                    color: AppColors.timetable,
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _weekDayRow(int day, int count, int maxCount) {
    final selected = _day == day;
    final fraction = maxCount == 0 ? 0.0 : count / maxCount;
    return PressScale(
      onTap: () => setState(() => _day = day),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.timetable.withOpacity(0.09)
              : AppColors.background,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: selected
                ? AppColors.timetable.withOpacity(0.35)
                : AppColors.border,
          ),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 74,
              child: Row(
                children: [
                  Flexible(
                    child: Text(
                      kWeekDays[day - 1],
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: selected
                            ? AppColors.timetable
                            : AppColors.textPrimary,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  if (DateTime.now().weekday == day) ...[
                    const SizedBox(width: 5),
                    Container(
                      height: 6,
                      width: 6,
                      decoration: const BoxDecoration(
                        color: AppColors.timetable,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: fraction,
                  minHeight: 7,
                  color: AppColors.timetable,
                  backgroundColor: AppColors.border,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.timetable.withOpacity(0.10),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '$count',
                style: const TextStyle(
                  color: AppColors.timetable,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
