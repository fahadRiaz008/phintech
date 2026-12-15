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
  static List<Color> get _gradient => [Color(0xFF1E40AF), AppColors.timetable];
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
      final classId = (_classId != null && classes.any((c) => c.id == _classId))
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
    final compact = MediaQuery.sizeOf(context).width < 600;
    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: (_loading || _saving || _classes.isEmpty)
            ? null
            : _addPeriod,
        backgroundColor: bandShade(AppColors.timetable),
        foregroundColor: Colors.white,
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
                    wide ? 28 : (compact ? 14 : 20),
                    12,
                    wide ? 28 : (compact ? 14 : 20),
                    12,
                  ),
                  child: Column(
                    children: [
                      _buildHeader(),
                      if (_loading || _saving)
                        Padding(
                          padding: EdgeInsets.only(top: compact ? 8 : 10),
                          child: ClipRRect(
                            borderRadius: BorderRadius.all(Radius.circular(8)),
                            child: LinearProgressIndicator(
                              minHeight: 3,
                              color: AppColors.timetable,
                              backgroundColor: AppColors.border,
                            ),
                          ),
                        )
                      else
                        SizedBox(height: compact ? 9 : 12),
                      // Web (>=1024): summary scrolls with the
                      // schedule below the fixed header.
                      // Mobile/tablet (<1024): header + summary
                      // stay fixed; only filters/schedule scroll.
                      if (wide)
                        Expanded(
                          child: RefreshIndicator(
                            color: AppColors.timetable,
                            onRefresh: _injected ? () async {} : _load,
                            child: SingleChildScrollView(
                              physics: const AlwaysScrollableScrollPhysics(
                                parent: BouncingScrollPhysics(),
                              ),
                              padding: const EdgeInsets.only(bottom: 420),
                              child: _buildBody(
                                wide: wide,
                                twoColumn: twoColumn,
                                includeSummary: true,
                              ),
                            ),
                          ),
                        )
                      else ...[
                        if (!(_error != null && _classes.isEmpty)) ...[
                          _summaryBand(),
                          SizedBox(height: compact ? 11 : 14),
                        ],
                        Expanded(
                          child: RefreshIndicator(
                            color: AppColors.timetable,
                            onRefresh: _injected ? () async {} : _load,
                            child: SingleChildScrollView(
                              physics: const AlwaysScrollableScrollPhysics(
                                parent: BouncingScrollPhysics(),
                              ),
                              padding: const EdgeInsets.only(bottom: 84),
                              child: _buildBody(
                                wide: wide,
                                twoColumn: twoColumn,
                                includeSummary: false,
                              ),
                            ),
                          ),
                        ),
                      ],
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

  Widget _summaryBand() {
    final schedule = _dayEntries;
    return GlassSummaryBand(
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
    );
  }

  Widget _buildBody({
    required bool wide,
    required bool twoColumn,
    required bool includeSummary,
  }) {
    final compact = MediaQuery.sizeOf(context).width < 600;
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
            SizedBox(height: compact ? 11 : 14),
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
        if (includeSummary) ...[
          _summaryBand(),
          SizedBox(height: compact ? 11 : 14),
        ],
        _buildClassFilter(),
        SizedBox(height: compact ? 9 : 12),
        _buildDaySelector(),
        SizedBox(height: compact ? 11 : 14),
        _buildScheduleHeader(schedule.length),
        const SizedBox(height: 9),
        _buildSchedule(schedule),
      ],
    );

    if (!twoColumn) return mainColumn;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(flex: 5, child: mainColumn),
        SizedBox(width: compact ? 12 : 18),
        SizedBox(width: 320, child: _buildWeekOverview()),
      ],
    );
  }

  Widget _buildHeader() {
    final compact = MediaQuery.sizeOf(context).width < 600;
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
            onPressed: () => Get.back(),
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
                  'Timetable',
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
              Icons.schedule_rounded,
              color: Colors.white,
              size: compact ? 20 : 23,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildClassFilter() {
    final compact = MediaQuery.sizeOf(context).width < 600;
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
              padding: EdgeInsets.symmetric(horizontal: compact ? 13 : 15),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                gradient: selected
                    ? LinearGradient(colors: bandGradient(_gradient))
                    : null,
                color: selected ? null : AppColors.white,
                borderRadius: BorderRadius.circular(compact ? 16 : 20),
                border: Border.all(
                  color: selected
                      ? AppColors.timetable.withOpacity(0.4)
                      : AppColors.border,
                ),
                boxShadow: selected
                    ? [
                        BoxShadow(
                          color: AppColors.timetable.withOpacity(
                            compact ? 0.21 : 0.32,
                          ),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ]
                    : null,
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 230),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.groups_rounded,
                      size: 15,
                      color: selected ? Colors.white : AppColors.textSecondary,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        cls.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: selected
                              ? Colors.white
                              : AppColors.textSecondary,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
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
    );
  }

  Widget _buildDaySelector() {
    final compact = MediaQuery.sizeOf(context).width < 600;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(compact ? 18 : 22),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.timetable.withOpacity(0.08),
            blurRadius: compact ? 9 : 14,
            offset: Offset(0, compact ? 4 : 6),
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
    final compact = MediaQuery.sizeOf(context).width < 600;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                kWeekDays[_day - 1],
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: compact ? 15.5 : 17,
                  fontWeight: compact ? FontWeight.w700 : FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${_selectedClass?.name ?? ''} periods',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        Flexible(
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 9 : 10,
              vertical: compact ? 5 : 6,
            ),
            decoration: BoxDecoration(
              color: AppColors.timetable.withOpacity(0.10),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Text(
              '$count Periods',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: AppColors.timetable,
                fontSize: 9,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSchedule(List<TimetableEntry> schedule) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    if (_loading && schedule.isEmpty) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 44),
        child: Center(
          child: CircularProgressIndicator(color: AppColors.timetable),
        ),
      );
    }
    if (_classes.isEmpty) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: compact ? 13 : 18),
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
        padding: EdgeInsets.symmetric(vertical: compact ? 13 : 18),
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
    final compact = MediaQuery.sizeOf(context).width < 600;
    final counts = [for (var day = 1; day <= 5; day++) _countForDay(day)];
    final maxCount = counts.fold(0, (a, b) => a > b ? a : b);
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(compact ? 13 : 18),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(compact ? 18 : 22),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.timetable.withOpacity(0.08),
            blurRadius: compact ? 10 : 16,
            offset: Offset(0, compact ? 4 : 6),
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
                child: Icon(
                  Icons.calendar_view_week_rounded,
                  color: AppColors.timetable,
                  size: 19,
                ),
              ),
              SizedBox(width: compact ? 9 : 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Week Overview',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: compact ? 14 : 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${_selectedClass?.name ?? ''} periods per day',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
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
          SizedBox(height: compact ? 12 : 16),
          for (var day = 1; day <= 5; day++) ...[
            _weekDayRow(day, counts[day - 1], maxCount),
            if (day < 5) SizedBox(height: compact ? 8 : 10),
          ],
          SizedBox(height: compact ? 12 : 16),
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 12 : 14,
              vertical: compact ? 10 : 12,
            ),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.timetable.withOpacity(0.14),
                  AppColors.timetable.withOpacity(0.06),
                ],
              ),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: AppColors.timetable.withOpacity(0.20)),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.view_timeline_rounded,
                  color: AppColors.timetable,
                  size: 18,
                ),
                const SizedBox(width: 9),
                Expanded(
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
                  style: TextStyle(
                    color: AppColors.timetable,
                    fontSize: compact ? 15.5 : 17,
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
    final compact = MediaQuery.sizeOf(context).width < 600;
    final selected = _day == day;
    final fraction = maxCount == 0 ? 0.0 : count / maxCount;
    return PressScale(
      onTap: () => setState(() => _day = day),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 10 : 12,
          vertical: compact ? 8 : 10,
        ),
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
                      decoration: BoxDecoration(
                        color: AppColors.timetable,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            SizedBox(width: compact ? 8 : 10),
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
            SizedBox(width: compact ? 8 : 10),
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: compact ? 7 : 8,
                vertical: compact ? 3 : 4,
              ),
              decoration: BoxDecoration(
                color: AppColors.timetable.withOpacity(0.10),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '$count',
                style: TextStyle(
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
