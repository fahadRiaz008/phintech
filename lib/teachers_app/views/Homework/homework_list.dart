import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phintech/teachers_app/controllers/homework_controller/homework_controller.dart';
import 'package:phintech/teachers_app/utils/AppColors/app_colors.dart';
import 'package:phintech/widgets/glass_polish.dart';
import 'package:phintech/teachers_app/views/Homework/add_homework.dart';

class HomeworkList extends StatelessWidget {
  final String className;

  HomeworkList({super.key, required this.className});

  final HomeworkController controller = Get.find<HomeworkController>();

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    return Scaffold(
      backgroundColor: AppColors.background,

      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Get.to(() => AddHomework(className: className));
        },
        backgroundColor: AppColors.homework,
        elevation: 4,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text(
          'Add Homework',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
        ),
      ),

      body: SafeArea(
        child: _CentredContent(
          child: Padding(
            padding: EdgeInsets.only(top: compact ? 11 : 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: compact ? 14 : 20),
                  child: Container(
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
                                className,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: compact ? 18.5 : 21,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 2),
                              const Text(
                                'Class homework',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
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
                            Icons.assignment_rounded,
                            color: Colors.white,
                            size: compact ? 20 : 23,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                Expanded(
                  child: RefreshIndicator(
                    onRefresh: controller.refresh,
                    color: AppColors.homework,
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(
                        parent: BouncingScrollPhysics(),
                      ),
                      padding: EdgeInsets.fromLTRB(
                        compact ? 14 : 20,
                        compact ? 12 : 16,
                        compact ? 14 : 20,
                        compact ? 12 : 16,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Obx(() {
                            final items = controller.getHomeworkForClass(
                              className,
                            );
                            return GlassSummaryBand(
                              title: '$className Homework',
                              subtitle: 'Assigned tasks for this class',
                              icon: Icons.assignment_rounded,
                              gradientColors: [
                                AppColors.homework,
                                Color(0xFF0F766E),
                              ],
                              stats: [
                                GlassStat(
                                  icon: Icons.assignment_rounded,
                                  label: 'Tasks',
                                  value: items.length,
                                ),
                                GlassStat(
                                  icon: Icons.book_rounded,
                                  label: 'Subjects',
                                  value: items
                                      .map((e) => e['subject'] ?? '')
                                      .toSet()
                                      .length,
                                ),
                              ],
                            );
                          }),

                          SizedBox(height: compact ? 12 : 20),

                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Homework',
                                      style: TextStyle(
                                        color: AppColors.textPrimary,
                                        fontSize: compact ? 19 : 22,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    SizedBox(height: 4),
                                    Text(
                                      'Assigned tasks for this class',
                                      style: TextStyle(
                                        color: AppColors.textSecondary,
                                        fontSize: compact ? 12 : 13,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              Obx(() {
                                final count = controller
                                    .getHomeworkForClass(className)
                                    .length;

                                return Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: compact ? 10 : 12,
                                    vertical: compact ? 6 : 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.homework.withOpacity(0.10),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    '$count Tasks',
                                    style: TextStyle(
                                      color: AppColors.homework,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                );
                              }),
                            ],
                          ),

                          SizedBox(height: compact ? 12 : 18),

                          Obx(() {
                            final homework = controller.getHomeworkForClass(
                              className,
                            );

                            if (controller.isLoading.value &&
                                homework.isEmpty) {
                              return SizedBox(
                                height: 320,
                                child: _LoadingState(color: AppColors.homework),
                              );
                            }
                            if (controller.loadError.value.isNotEmpty &&
                                homework.isEmpty) {
                              return SizedBox(
                                height: 320,
                                child: _LoadErrorState(
                                  message: controller.loadError.value,
                                  color: AppColors.homework,
                                  onRetry: controller.refresh,
                                ),
                              );
                            }
                            if (homework.isEmpty) {
                              return SizedBox(
                                height: 320,
                                child: GlassEmptyState(
                                  icon: Icons.menu_book_rounded,
                                  title: 'No Homework Yet',
                                  subtitle:
                                      'Tap Add Homework to assign the first task.',
                                  color: AppColors.homework,
                                ),
                              );
                            }

                            return _ResponsiveCardList(
                              itemCount: homework.length,
                              // Fixed grid row height; cards keep their
                              // natural height in the single-column list.
                              cardExtent: 212,
                              spacing: compact ? 10 : 13,
                              bottomPadding: 90,
                              itemBuilder: (context, index) {
                                final item = homework[index];
                                final subjectColor = SubjectColors.of(
                                  item['subject']?.toString(),
                                );

                                return StaggeredItem(
                                  index: index,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: AppColors.white,
                                      borderRadius: BorderRadius.circular(
                                        compact ? 17 : 21,
                                      ),
                                      border: Border.all(
                                        color: AppColors.border,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: AppColors.shadow.withOpacity(
                                            0.035,
                                          ),
                                          blurRadius: compact ? 9 : 14,
                                          offset: Offset(0, compact ? 4 : 6),
                                        ),
                                      ],
                                    ),
                                    child: IntrinsicHeight(
                                      child: Row(
                                        children: [
                                          Container(
                                            width: 4,
                                            decoration: BoxDecoration(
                                              color: subjectColor,
                                              borderRadius: BorderRadius.only(
                                                topLeft: Radius.circular(
                                                  compact ? 17 : 21,
                                                ),
                                                bottomLeft: Radius.circular(
                                                  compact ? 17 : 21,
                                                ),
                                              ),
                                            ),
                                          ),

                                          Expanded(
                                            child: Padding(
                                              padding: EdgeInsets.all(
                                                compact ? 12 : 15,
                                              ),
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Row(
                                                    children: [
                                                      Container(
                                                        height: 42,
                                                        width: 42,
                                                        decoration: BoxDecoration(
                                                          gradient: LinearGradient(
                                                            begin: Alignment
                                                                .topLeft,
                                                            end: Alignment
                                                                .bottomRight,
                                                            colors: [
                                                              subjectColor,
                                                              subjectColor
                                                                  .withOpacity(
                                                                    0.68,
                                                                  ),
                                                            ],
                                                          ),
                                                          borderRadius:
                                                              BorderRadius.circular(
                                                                13,
                                                              ),
                                                          boxShadow: [
                                                            BoxShadow(
                                                              color: subjectColor
                                                                  .withOpacity(
                                                                    compact
                                                                        ? 0.21
                                                                        : 0.32,
                                                                  ),
                                                              blurRadius: 9,
                                                              offset:
                                                                  const Offset(
                                                                    0,
                                                                    4,
                                                                  ),
                                                            ),
                                                          ],
                                                        ),
                                                        child: Icon(
                                                          SubjectColors.iconOf(
                                                            item['subject']
                                                                ?.toString(),
                                                          ),
                                                          color: Colors.white,
                                                          size: compact
                                                              ? 19
                                                              : 22,
                                                        ),
                                                      ),

                                                      SizedBox(
                                                        width: compact
                                                            ? 10
                                                            : 12,
                                                      ),

                                                      Expanded(
                                                        child: Column(
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment
                                                                  .start,
                                                          children: [
                                                            Align(
                                                              alignment: Alignment
                                                                  .centerLeft,
                                                              child: SubjectPill(
                                                                subject:
                                                                    item['subject'] ??
                                                                    '',
                                                              ),
                                                            ),
                                                            const SizedBox(
                                                              height: 7,
                                                            ),
                                                            Text(
                                                              item['title'] ??
                                                                  '',
                                                              maxLines: 2,
                                                              overflow:
                                                                  TextOverflow
                                                                      .ellipsis,
                                                              style: TextStyle(
                                                                color: AppColors
                                                                    .textPrimary,
                                                                fontSize:
                                                                    compact
                                                                    ? 15
                                                                    : 16,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w800,
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ),

                                                      PopupMenuButton<String>(
                                                        color: AppColors
                                                            .surfaceRaised,
                                                        surfaceTintColor:
                                                            Colors.transparent,
                                                        icon: Icon(
                                                          Icons
                                                              .more_vert_rounded,
                                                          color: AppColors
                                                              .textSecondary,
                                                        ),
                                                        shape: RoundedRectangleBorder(
                                                          borderRadius:
                                                              BorderRadius.circular(
                                                                14,
                                                              ),
                                                        ),
                                                        onSelected: (value) {
                                                          if (value ==
                                                              'delete') {
                                                            controller
                                                                .deleteHomework(
                                                                  item,
                                                                );
                                                          }

                                                          if (value == 'edit') {
                                                            Get.to(
                                                              () => AddHomework(
                                                                className:
                                                                    className,
                                                                homework: item,
                                                              ),
                                                            );
                                                          }
                                                        },
                                                        itemBuilder: (context) => [
                                                          PopupMenuItem(
                                                            value: 'edit',
                                                            child: Row(
                                                              children: [
                                                                Icon(
                                                                  Icons
                                                                      .edit_rounded,
                                                                  size: 19,
                                                                  color: AppColors
                                                                      .textPrimary,
                                                                ),
                                                                SizedBox(
                                                                  width: compact
                                                                      ? 8
                                                                      : 10,
                                                                ),
                                                                Text(
                                                                  'Edit',
                                                                  style: TextStyle(
                                                                    color: AppColors
                                                                        .textPrimary,
                                                                  ),
                                                                ),
                                                              ],
                                                            ),
                                                          ),
                                                          PopupMenuItem(
                                                            value: 'delete',
                                                            child: Row(
                                                              children: [
                                                                Icon(
                                                                  Icons
                                                                      .delete_outline_rounded,
                                                                  size: 19,
                                                                  color:
                                                                      AppColors
                                                                          .dark
                                                                      ? AppColors
                                                                            .notification
                                                                      : Colors
                                                                            .red,
                                                                ),
                                                                SizedBox(
                                                                  width: compact
                                                                      ? 8
                                                                      : 10,
                                                                ),
                                                                Text(
                                                                  'Delete',
                                                                  style: TextStyle(
                                                                    color:
                                                                        AppColors
                                                                            .dark
                                                                        ? AppColors
                                                                              .notification
                                                                        : Colors
                                                                              .red,
                                                                  ),
                                                                ),
                                                              ],
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ],
                                                  ),

                                                  SizedBox(
                                                    height: compact ? 10 : 13,
                                                  ),

                                                  Text(
                                                    item['description'] ?? '',
                                                    maxLines: 2,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: TextStyle(
                                                      color: AppColors
                                                          .textSecondary,
                                                      fontSize: compact
                                                          ? 12
                                                          : 13,
                                                      height: 1.4,
                                                    ),
                                                  ),

                                                  SizedBox(
                                                    height: compact ? 10 : 13,
                                                  ),

                                                  Container(
                                                    padding:
                                                        EdgeInsets.symmetric(
                                                          horizontal: compact
                                                              ? 9
                                                              : 10,
                                                          vertical: compact
                                                              ? 6
                                                              : 7,
                                                        ),
                                                    decoration: BoxDecoration(
                                                      color: subjectColor
                                                          .withOpacity(0.09),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            compact ? 16 : 20,
                                                          ),
                                                      border: Border.all(
                                                        color: subjectColor
                                                            .withOpacity(0.18),
                                                      ),
                                                    ),
                                                    child: Row(
                                                      mainAxisSize:
                                                          MainAxisSize.min,
                                                      children: [
                                                        Icon(
                                                          Icons
                                                              .calendar_today_rounded,
                                                          size: 14,
                                                          color: AppColors
                                                              .textSecondary,
                                                        ),
                                                        const SizedBox(
                                                          width: 6,
                                                        ),
                                                        Flexible(
                                                          child: Text(
                                                            'Due ${item['dueDate'] ?? ''}',
                                                            maxLines: 1,
                                                            overflow:
                                                                TextOverflow
                                                                    .ellipsis,
                                                            style: TextStyle(
                                                              color: AppColors
                                                                  .textSecondary,
                                                              fontSize: 11,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w700,
                                                            ),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              },
                            );
                          }),
                        ],
                      ),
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

/// Centres content on wide (web) screens, capped at 1280.
class _CentredContent extends StatelessWidget {
  final Widget child;
  const _CentredContent({required this.child});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1280),
        child: SizedBox(width: double.infinity, child: child),
      ),
    );
  }
}

/// 1 column on mobile, 2 from 760 content width, 3 from 1120.
/// Shrink-wrapped: the screen's outer scroll view owns scrolling.
class _ResponsiveCardList extends StatelessWidget {
  final int itemCount;
  final double cardExtent;
  final double spacing;
  final double bottomPadding;
  final Widget Function(BuildContext, int) itemBuilder;

  const _ResponsiveCardList({
    required this.itemCount,
    required this.cardExtent,
    required this.spacing,
    this.bottomPadding = 10,
    required this.itemBuilder,
  });

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final columns = width >= 1120 ? 3 : (width >= 760 ? 2 : 1);
        if (columns == 1) {
          return ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.only(bottom: bottomPadding),
            itemCount: itemCount,
            itemBuilder: (context, index) => Padding(
              padding: EdgeInsets.only(bottom: spacing),
              child: itemBuilder(context, index),
            ),
          );
        }
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.only(bottom: bottomPadding),
          itemCount: itemCount,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: compact ? 10 : 14,
            mainAxisSpacing: spacing,
            mainAxisExtent: cardExtent,
          ),
          itemBuilder: itemBuilder,
        );
      },
    );
  }
}

class _LoadingState extends StatelessWidget {
  final Color color;
  const _LoadingState({required this.color});

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(color: color),
          SizedBox(height: compact ? 11 : 14),
          Text(
            'Loading...',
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
}

class _LoadErrorState extends StatelessWidget {
  final String message;
  final Color color;
  final VoidCallback onRetry;
  const _LoadErrorState({
    required this.message,
    required this.color,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            GlassEmptyState(
              icon: Icons.cloud_off_rounded,
              title: 'Something went wrong',
              subtitle: message,
              color: color,
            ),
            const SizedBox(height: 6),
            FilledButton.icon(
              onPressed: onRetry,
              style: FilledButton.styleFrom(
                backgroundColor: color,
                foregroundColor: Colors.white,
              ),
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }
}
