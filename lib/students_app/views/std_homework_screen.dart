import 'package:flutter/material.dart';
import 'package:get/get.dart';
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

  static const _gradient = [AppColors.homework, Color(0xFF00C2A8)];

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
                  Expanded(child: Obx(() => _body(compact, controller, width))),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _body(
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

    final list = controller.homeworkList.toList();
    if (list.isEmpty) {
      return _scrollableState(
        controller,
        controller.hasClass.value
            ? const GlassEmptyState(
                icon: Icons.menu_book_rounded,
                title: 'No homework yet',
                subtitle:
                    'Enjoy your free time — new homework will appear here.',
                color: AppColors.homework,
              )
            : const GlassEmptyState(
                icon: Icons.groups_rounded,
                title: 'No class assigned yet',
                subtitle:
                    'Once the school admin admits you into a class, '
                    'your homework will appear here.',
                color: AppColors.homework,
              ),
      );
    }

    final subjects = list.map((h) => h['subject'] ?? '').toSet().length;
    final dueSoon = list.where((h) {
      final days = _daysUntil(h['dueRaw']?.toString());
      return days != null && days <= 3;
    }).length;

    return RefreshIndicator(
      color: AppColors.homework,
      onRefresh: controller.refresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        padding: EdgeInsets.only(bottom: compact ? 8 : 10),
        children: [
          GlassSummaryBand(
            title: 'Homework Overview',
            subtitle: 'Stay on top of every task',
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
              GlassStat(
                icon: Icons.schedule_rounded,
                label: 'Due soon',
                value: dueSoon,
              ),
            ],
          ),
          SizedBox(height: compact ? 12 : 18),
          _sectionRow(compact, 'All tasks', '${list.length}'),
          SizedBox(height: compact ? 9 : 12),
          _cardGrid(compact, list, viewportWidth),
        ],
      ),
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
            style: const TextStyle(
              color: AppColors.homework,
              fontSize: 11,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }

  /// Whole days from today until [dateRaw] ('yyyy-MM-dd'), or null
  /// when there is no due date.
  int? _daysUntil(String? dateRaw) {
    final date = DateTime.tryParse(dateRaw ?? '');
    if (date == null) return null;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return DateTime(date.year, date.month, date.day).difference(today).inDays;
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
                  child: _duePill(compact, hw),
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

  Widget _duePill(bool compact, Map<String, dynamic> hw) {
    final dueDate = (hw['dueDate'] ?? '').toString();
    final days = _daysUntil(hw['dueRaw']?.toString());
    final String label;
    final Color color;
    if (days == null) {
      label = 'No due date';
      color = AppColors.textSecondary;
    } else if (days < 0) {
      label = 'Overdue • $dueDate';
      color = AppColors.notification;
    } else if (days == 0) {
      label = 'Due today';
      color = AppColors.notification;
    } else if (days == 1) {
      label = 'Due tomorrow';
      color = const Color(0xFF9D4EDD);
    } else if (days <= 7) {
      label = 'Due in $days days';
      color = const Color(0xFF9D4EDD);
    } else {
      label = 'Due $dueDate';
      color = AppColors.homework;
    }
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 9,
        vertical: compact ? 4 : 5,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.10),
        borderRadius: BorderRadius.circular(compact ? 16 : 20),
        border: Border.all(color: color.withOpacity(0.20)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.schedule_rounded, color: color, size: 12),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: color,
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
