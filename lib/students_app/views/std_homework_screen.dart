import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:phintech/students_app/Controllers/std_homework_controller.dart';
import 'package:phintech/teachers_app/utils/AppColors/app_colors.dart';
import 'package:phintech/widgets/glass_polish.dart';

/// Student homework for their own class (live from Supabase via
/// [StdHomeworkController]). [studentClass] is only a subtitle
/// hint while the profile loads — the list itself always comes
/// from the controller, which loads the student's own class.
class StdHomeworkScreen extends StatelessWidget {
  final String studentClass;
  const StdHomeworkScreen({super.key, this.studentClass = ''});

  static List<Color> get _gradient => [AppColors.homework, Color(0xFF0F766E)];

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    final controller = Get.put(StdHomeworkController());
    final width = MediaQuery.of(context).size.width;
    final horizontal = width >= 1024 ? 28.0 : (width < 600 ? 14.0 : 20.0);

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
                  Obx(() {
                    final cls = controller.className.value.isNotEmpty
                        ? controller.className.value
                        : studentClass;
                    return ModernInnerHeader(
                      title: 'Homework & Tasks',
                      subtitle: cls.isEmpty
                          ? 'Your assigned homework'
                          : 'Your assigned homework for $cls',
                      icon: Icons.menu_book_rounded,
                      gradientColors: _gradient,
                      onBack: () => Get.back(),
                    );
                  }),
                  SizedBox(height: compact ? 12 : 16),
                  Expanded(
                    child: Obx(
                      () => _body(context, compact, controller, width),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _body(
    BuildContext context,
    bool compact,
    StdHomeworkController controller,
    double viewportWidth,
  ) {
    if (controller.isLoading.value) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: AppColors.homework),
            SizedBox(height: compact ? 11 : 14),
            Text(
              'Loading your homework…',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: compact ? 12 : 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
    }

    if (controller.errorMessage.value.isNotEmpty &&
        controller.homeworkList.isEmpty) {
      return _scrollableState(
        controller,
        _errorState(compact, controller.errorMessage.value, controller.refresh),
      );
    }

    if (!controller.hasClass.value) {
      return _scrollableState(
        controller,
        GlassEmptyState(
          icon: Icons.groups_rounded,
          title: 'No class assigned yet',
          subtitle:
              'Once the school admin admits you into a class, '
              'your homework will appear here.',
          color: AppColors.homework,
        ),
      );
    }

    // One day at a time: today by default, previous days for
    // history. A day the teacher gave nothing shows nothing.
    final list = controller.selectedDayHomework;
    final subjects = list.map((h) => h['subject'] ?? '').toSet().length;
    final isToday = controller.isToday;

    // Fahad's scroll rule: below 1024 the summary band + date
    // selector stay fixed and only the list below scrolls; on
    // web (>=1024) they scroll together with the list.
    final web = viewportWidth >= 1024;
    final summary = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GlassSummaryBand(
          title: isToday ? "Today's Homework" : 'Homework History',
          subtitle: isToday
              ? 'Homework given today'
              : 'Homework given on this day',
          icon: Icons.assignment_turned_in_rounded,
          gradientColors: _gradient,
          stats: [
            GlassStat(
              icon: Icons.assignment_rounded,
              label: 'Tasks',
              value: list.length,
            ),
            GlassStat(
              icon: Icons.book_rounded,
              label: 'Subjects',
              value: subjects,
            ),
          ],
        ),
        SizedBox(height: compact ? 12 : 18),
        _dateSelector(context, compact, controller),
        SizedBox(height: compact ? 12 : 16),
      ],
    );
    final listScroll = RefreshIndicator(
      color: AppColors.homework,
      onRefresh: controller.refresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        // Web: extra bottom room so even a short list scrolls
        // enough for the summary card to move.
        padding: EdgeInsets.only(bottom: web ? 420 : 28),
        children: [
          if (web) summary,
          if (list.isEmpty)
            GlassEmptyState(
              icon: Icons.menu_book_rounded,
              title: isToday ? 'No homework today' : 'No homework on this day',
              subtitle: isToday
                  ? 'Enjoy your free time — if your teacher gives '
                        'homework today, it will appear here.'
                  : 'Your teacher did not give any homework on '
                        'this day. Use the arrows to check other days.',
              color: AppColors.homework,
            )
          else ...[
            _sectionRow(
              compact,
              isToday ? "Today's tasks" : 'Tasks on this day',
              '${list.length}',
            ),
            SizedBox(height: compact ? 9 : 12),
            _cardGrid(compact, list, viewportWidth),
          ],
        ],
      ),
    );
    if (web) return listScroll;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        summary,
        Expanded(child: listScroll),
      ],
    );
  }

  /// Previous / next day arrows, the selected date (tap to pick a
  /// day) and a Today chip when viewing history.
  Widget _dateSelector(
    BuildContext context,
    bool compact,
    StdHomeworkController controller,
  ) {
    final date = controller.selectedDate.value;
    final isToday = controller.isToday;
    final label = isToday
        ? 'Today • ${DateFormat('EEE, d MMM').format(date)}'
        : DateFormat('EEE, d MMM yyyy').format(date);
    Widget arrow(IconData icon, VoidCallback? onTap, String tooltip) {
      return IconButton(
        onPressed: onTap,
        tooltip: tooltip,
        icon: Icon(icon, size: compact ? 20 : 22),
        color: AppColors.homework,
        disabledColor: AppColors.textSecondary.withOpacity(0.35),
        style: IconButton.styleFrom(
          backgroundColor: AppColors.homework.withOpacity(0.10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(compact ? 12 : 14),
          ),
        ),
      );
    }

    return Row(
      children: [
        arrow(
          Icons.chevron_left_rounded,
          controller.previousDay,
          'Previous day',
        ),
        SizedBox(width: compact ? 8 : 10),
        Expanded(
          child: InkWell(
            borderRadius: BorderRadius.circular(compact ? 12 : 14),
            onTap: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: date,
                firstDate: DateTime(date.year - 2),
                lastDate: DateTime.now(),
              );
              if (picked != null) controller.selectDate(picked);
            },
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: compact ? 12 : 14,
                vertical: compact ? 11 : 13,
              ),
              decoration: BoxDecoration(
                color: AppColors.homework.withOpacity(0.08),
                borderRadius: BorderRadius.circular(compact ? 12 : 14),
                border: Border.all(color: AppColors.homework.withOpacity(0.18)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.calendar_month_rounded,
                    color: AppColors.homework,
                    size: compact ? 16 : 18,
                  ),
                  SizedBox(width: compact ? 7 : 9),
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: compact ? 13 : 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        SizedBox(width: compact ? 8 : 10),
        arrow(
          Icons.chevron_right_rounded,
          isToday ? null : controller.nextDay,
          'Next day',
        ),
        if (!isToday) ...[
          SizedBox(width: compact ? 8 : 10),
          ActionChip(
            label: const Text('Today'),
            avatar: Icon(
              Icons.today_rounded,
              size: 15,
              color: AppColors.homework,
            ),
            onPressed: controller.goToday,
            backgroundColor: AppColors.homework.withOpacity(0.10),
            side: BorderSide(color: AppColors.homework.withOpacity(0.25)),
            labelStyle: TextStyle(
              color: AppColors.homework,
              fontWeight: FontWeight.w800,
              fontSize: compact ? 12 : 13,
            ),
          ),
        ],
      ],
    );
  }

  /// One column on phones, two from 760px, three from 1120px.
  Widget _cardGrid(
    bool compact,
    List<Map<String, dynamic>> list,
    double viewportWidth,
  ) {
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
                padding: EdgeInsets.only(bottom: compact ? 9 : 12),
                child: _homeworkCard(compact, list[i]),
              ),
            ),
        ],
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final gap = compact ? 10.0 : 14.0;
        final cardWidth = (constraints.maxWidth - gap * (cols - 1)) / cols;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (var i = 0; i < list.length; i++)
              SizedBox(
                width: cardWidth,
                child: StaggeredItem(
                  index: i,
                  child: _homeworkCard(compact, list[i]),
                ),
              ),
          ],
        );
      },
    );
  }

  /// Empty/error content that still pull-to-refreshes.
  Widget _scrollableState(StdHomeworkController controller, Widget child) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final top = constraints.maxHeight > 380
            ? (constraints.maxHeight - 340) / 2
            : 24.0;
        return RefreshIndicator(
          color: AppColors.homework,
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

  Widget _errorState(
    bool compact,
    String message,
    Future<void> Function() onRetry,
  ) {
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
            backgroundColor: AppColors.homework,
            foregroundColor: Colors.white,
            elevation: 0,
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 17 : 20,
              vertical: compact ? 10 : 12,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            textStyle: TextStyle(
              fontSize: compact ? 12 : 13,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }

  Widget _sectionRow(bool compact, String title, String count) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: compact ? 15.5 : 17,
              fontWeight: compact ? FontWeight.w700 : FontWeight.w800,
              letterSpacing: -0.2,
            ),
          ),
        ),
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 9 : 10,
            vertical: compact ? 4 : 5,
          ),
          decoration: BoxDecoration(
            color: AppColors.homework.withOpacity(0.12),
            borderRadius: BorderRadius.circular(compact ? 16 : 20),
          ),
          child: Text(
            count,
            style: TextStyle(
              color: AppColors.homework,
              fontSize: 11,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }

  Widget _homeworkCard(bool compact, Map<String, dynamic> hw) {
    final subject = (hw['subject'] ?? '').toString();
    final description = (hw['description'] ?? '').toString().trim();
    final color = SubjectColors.of(subject);
    return SoftCard(
      tint: color,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Flexible(child: SubjectPill(subject: subject)),
              const SizedBox(width: 8),
              Flexible(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: _givenPill(compact, hw),
                ),
              ),
            ],
          ),
          SizedBox(height: compact ? 9 : 12),
          Text(
            (hw['title'] ?? '').toString(),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w800,
              fontSize: compact ? 15 : 16,
              letterSpacing: -0.2,
            ),
          ),
          if (description.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              description,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: compact ? 12 : 13,
                height: 1.45,
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// The day this homework was given (no due dates any more).
  Widget _givenPill(bool compact, Map<String, dynamic> hw) {
    final given = (hw['givenDate'] ?? '').toString();
    if (given.isEmpty) return const SizedBox.shrink();
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 9,
        vertical: compact ? 4 : 5,
      ),
      decoration: BoxDecoration(
        color: AppColors.homework.withOpacity(0.10),
        borderRadius: BorderRadius.circular(compact ? 16 : 20),
        border: Border.all(color: AppColors.homework.withOpacity(0.20)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.calendar_month_rounded,
            color: AppColors.homework,
            size: 12,
          ),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              given,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: AppColors.homework,
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
