import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phintech/students_app/Controllers/std_datesheet_controller.dart';
import 'package:phintech/teachers_app/utils/AppColors/app_colors.dart';
import 'package:phintech/widgets/glass_polish.dart';

/// Student examination date sheet for their own class (live from
/// Supabase via [StdDateSheetController]). Only the student's own
/// class exists here — no fake class picker.
class StdDateSheetScreen extends StatelessWidget {
  const StdDateSheetScreen({super.key});

  static const _gradient = [Color(0xFFD94F82), AppColors.datesheet];

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(StdDateSheetController());
    final width = MediaQuery.of(context).size.width;
    final horizontal = width >= 1024 ? 28.0 : (width < 400 ? 16.0 : 20.0);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1280),
            child: Padding(
              padding: EdgeInsets.fromLTRB(horizontal, 14, horizontal, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ModernInnerHeader(
                    title: 'Examination Date Sheet',
                    subtitle: 'Your exam schedule at a glance',
                    icon: Icons.event_note_rounded,
                    gradientColors: _gradient,
                    onBack: () => Get.back(),
                  ),
                  const SizedBox(height: 16),
                  _classCard(controller),
                  const SizedBox(height: 16),
                  Expanded(child: Obx(() => _body(controller, width))),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Own-class card. A dropdown only appears if more than one
  /// class is ever available; normally it simply names the
  /// student's class.
  Widget _classCard(StdDateSheetController controller) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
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
          const SizedBox(width: 12),
          Expanded(
            child: Obx(() {
              if (controller.classes.length > 1) {
                return Align(
                  alignment: Alignment.centerRight,
                  child: DropdownButton<String>(
                    value:
                        controller.classes.contains(
                          controller.selectedClass.value,
                        )
                        ? controller.selectedClass.value
                        : null,
                    hint: const Text('Select class'),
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
                    items: controller.classes
                        .map(
                          (cls) =>
                              DropdownMenuItem(value: cls, child: Text(cls)),
                        )
                        .toList(),
                    onChanged: (val) {
                      if (val != null) controller.changeClass(val);
                    },
                  ),
                );
              }
              final label = controller.selectedClass.value.isNotEmpty
                  ? controller.selectedClass.value
                  : 'Your class';
              return Text(
                label,
                textAlign: TextAlign.end,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _body(StdDateSheetController controller, double viewportWidth) {
    if (controller.isLoading.value) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: AppColors.datesheet),
            SizedBox(height: 14),
            Text(
              'Loading your date sheet…',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
    }

    if (controller.errorMessage.value.isNotEmpty &&
        controller.dateSheet.isEmpty) {
      return _scrollableState(
        controller,
        _errorState(controller.errorMessage.value, controller.refresh),
      );
    }

    final list = controller.filteredDateSheet;
    if (list.isEmpty) {
      return _scrollableState(
        controller,
        controller.hasClass.value
            ? const GlassEmptyState(
                icon: Icons.event_busy_rounded,
                title: 'No exams yet',
                subtitle: 'There is no date sheet for your class yet.',
                color: AppColors.datesheet,
              )
            : const GlassEmptyState(
                icon: Icons.groups_rounded,
                title: 'No class assigned yet',
                subtitle:
                    'Once the school admin admits you into a class, '
                    'your date sheet will appear here.',
                color: AppColors.datesheet,
              ),
      );
    }

    final subjects = list.map((e) => e['subject'] ?? '').toSet().length;
    final upcoming = list.where((e) {
      final days = _daysUntil(e['dateRaw']);
      return days != null && days >= 0;
    }).toList();
    final nextExam = upcoming.isEmpty ? null : upcoming.first;

    return RefreshIndicator(
      color: AppColors.datesheet,
      onRefresh: controller.refresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        padding: const EdgeInsets.only(bottom: 10),
        children: [
          GlassSummaryBand(
            title: 'Exam Overview',
            subtitle: 'Prepare well, shine bright',
            icon: Icons.assignment_rounded,
            gradientColors: _gradient,
            stats: [
              GlassStat(
                icon: Icons.event_note_rounded,
                label: 'Exams',
                value: list.length,
              ),
              GlassStat(
                icon: Icons.book_rounded,
                label: 'Subjects',
                value: subjects,
              ),
              GlassStat(
                icon: Icons.upcoming_rounded,
                label: 'Upcoming',
                value: upcoming.length,
              ),
            ],
          ),
          if (nextExam != null) ...[
            const SizedBox(height: 14),
            _nextExamBanner(nextExam),
          ],
          const SizedBox(height: 18),
          _sectionRow('All exams', '${list.length}'),
          const SizedBox(height: 12),
          _cardGrid(list, viewportWidth),
        ],
      ),
    );
  }

  /// One column on phones, two from 760px, three from 1120px.
  Widget _cardGrid(List<Map<String, String>> list, double viewportWidth) {
    final cols = viewportWidth >= 1120
        ? 3
        : viewportWidth >= 760
        ? 2
        : 1;
    if (cols == 1) {
      return Column(
        children: [
          for (var i = 0; i < list.length; i++)
            StaggeredItem(
              index: i,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _examCard(list[i]),
              ),
            ),
        ],
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = 14.0;
        final cardWidth = (constraints.maxWidth - gap * (cols - 1)) / cols;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (var i = 0; i < list.length; i++)
              SizedBox(
                width: cardWidth,
                child: StaggeredItem(index: i, child: _examCard(list[i])),
              ),
          ],
        );
      },
    );
  }

  /// Empty/error content that still pull-to-refreshes.
  Widget _scrollableState(StdDateSheetController controller, Widget child) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final top = constraints.maxHeight > 380
            ? (constraints.maxHeight - 340) / 2
            : 24.0;
        return RefreshIndicator(
          color: AppColors.datesheet,
          onRefresh: controller.refresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            children: [
              SizedBox(height: top),
              child,
            ],
          ),
        );
      },
    );
  }

  Widget _errorState(String message, Future<void> Function() onRetry) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GlassEmptyState(
          icon: Icons.cloud_off_rounded,
          title: 'Something went wrong',
          subtitle: message,
          color: AppColors.notification,
        ),
        const SizedBox(height: 4),
        ElevatedButton.icon(
          onPressed: onRetry,
          icon: const Icon(Icons.refresh_rounded, size: 17),
          label: const Text('Try again'),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.datesheet,
            foregroundColor: Colors.white,
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            textStyle: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }

  Widget _sectionRow(String title, String count) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 17,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.2,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: AppColors.datesheet.withOpacity(0.12),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            count,
            style: const TextStyle(
              color: AppColors.datesheet,
              fontSize: 11,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }

  /// Whole days from today until [dateRaw] ('yyyy-MM-dd').
  int? _daysUntil(String? dateRaw) {
    final date = DateTime.tryParse(dateRaw ?? '');
    if (date == null) return null;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return DateTime(date.year, date.month, date.day).difference(today).inDays;
  }

  String _countdownLabel(int? days) {
    if (days == null) return '';
    if (days < 0) return 'Done';
    if (days == 0) return 'Today';
    if (days == 1) return 'Tomorrow';
    return 'In $days days';
  }

  Widget _nextExamBanner(Map<String, String> exam) {
    final subject = exam['subject'] ?? '';
    final color = SubjectColors.of(subject);
    final days = _daysUntil(exam['dateRaw']);
    return SoftCard(
      tint: AppColors.datesheet,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Row(
        children: [
          Container(
            height: 46,
            width: 46,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: _gradient,
              ),
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: AppColors.datesheet.withOpacity(0.32),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const Icon(
              Icons.flag_rounded,
              color: Colors.white,
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'NEXT EXAM',
                  style: TextStyle(
                    color: AppColors.datesheet,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.1,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subject.isEmpty ? 'Exam' : '$subject Exam',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: color,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.2,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  [
                    if ((exam['date'] ?? '').isNotEmpty) exam['date']!,
                    if ((exam['time'] ?? '').isNotEmpty) exam['time']!,
                  ].join(' • '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.datesheet.withOpacity(0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              _countdownLabel(days),
              style: const TextStyle(
                color: AppColors.datesheet,
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _examCard(Map<String, String> exam) {
    final subject = exam['subject'] ?? '';
    final color = SubjectColors.of(subject);
    final dateParts = (exam['date'] ?? '').split(' ');
    final days = _daysUntil(exam['dateRaw']);
    final room = (exam['room'] ?? '').trim();
    final type = (exam['type'] ?? '').trim();
    final roomLine = [
      if (room.isNotEmpty) room,
      if (type.isNotEmpty) type,
    ].join(' • ');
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
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color:
                            (days != null && days < 0
                                    ? AppColors.textSecondary
                                    : AppColors.datesheet)
                                .withOpacity(0.10),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        _countdownLabel(days),
                        maxLines: 1,
                        style: TextStyle(
                          color: days != null && days < 0
                              ? AppColors.textSecondary
                              : AppColors.datesheet,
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
                  [
                    if ((exam['day'] ?? '').isNotEmpty) exam['day']!,
                    if ((exam['time'] ?? '').isNotEmpty) exam['time']!,
                  ].join(' • '),
                ),
                if (roomLine.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  _metaRow(Icons.meeting_room_outlined, roomLine),
                ],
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
