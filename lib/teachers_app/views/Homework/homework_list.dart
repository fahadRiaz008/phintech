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
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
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
                              className,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 21,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 2),
                            const Text(
                              'Class homework',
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
                        height: 44,
                        width: 44,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.18),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.assignment_rounded,
                          color: Colors.white,
                          size: 23,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                Obx(() {
                  final items = controller.getHomeworkForClass(className);
                  return GlassSummaryBand(
                    title: '$className Homework',
                    subtitle: 'Assigned tasks for this class',
                    icon: Icons.assignment_rounded,
                    gradientColors: const [
                      AppColors.homework,
                      Color(0xFF00C2A8),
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

                const SizedBox(height: 20),

                Row(
                  children: [
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Homework',
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Assigned tasks for this class',
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 13,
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
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.homework.withOpacity(0.10),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '$count Tasks',
                          style: const TextStyle(
                            color: AppColors.homework,
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      );
                    }),
                  ],
                ),

                const SizedBox(height: 18),

                Expanded(
                  child: Obx(() {
                    final homework = controller.getHomeworkForClass(className);

                    if (controller.isLoading.value && homework.isEmpty) {
                      return const _LoadingState(color: AppColors.homework);
                    }
                    if (controller.loadError.value.isNotEmpty &&
                        homework.isEmpty) {
                      return _LoadErrorState(
                        message: controller.loadError.value,
                        color: AppColors.homework,
                        onRetry: controller.refresh,
                      );
                    }
                    if (homework.isEmpty) {
                      return const GlassEmptyState(
                        icon: Icons.menu_book_rounded,
                        title: 'No Homework Yet',
                        subtitle: 'Tap Add Homework to assign the first task.',
                        color: AppColors.homework,
                      );
                    }

                    return _ResponsiveCardList(
                      itemCount: homework.length,
                      // Fixed grid row height; cards keep their
                      // natural height in the single-column list.
                      cardExtent: 212,
                      spacing: 13,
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
                              borderRadius: BorderRadius.circular(21),
                              border: Border.all(color: AppColors.border),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.035),
                                  blurRadius: 14,
                                  offset: const Offset(0, 6),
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
                                        topLeft: Radius.circular(21),
                                        bottomLeft: Radius.circular(21),
                                      ),
                                    ),
                                  ),

                                  Expanded(
                                    child: Padding(
                                      padding: const EdgeInsets.all(15),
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
                                                    begin: Alignment.topLeft,
                                                    end: Alignment.bottomRight,
                                                    colors: [
                                                      subjectColor,
                                                      subjectColor.withOpacity(
                                                        0.68,
                                                      ),
                                                    ],
                                                  ),
                                                  borderRadius:
                                                      BorderRadius.circular(13),
                                                  boxShadow: [
                                                    BoxShadow(
                                                      color: subjectColor
                                                          .withOpacity(0.32),
                                                      blurRadius: 9,
                                                      offset: const Offset(
                                                        0,
                                                        4,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                child: Icon(
                                                  SubjectColors.iconOf(
                                                    item['subject']?.toString(),
                                                  ),
                                                  color: Colors.white,
                                                  size: 22,
                                                ),
                                              ),

                                              const SizedBox(width: 12),

                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Align(
                                                      alignment:
                                                          Alignment.centerLeft,
                                                      child: SubjectPill(
                                                        subject:
                                                            item['subject'] ??
                                                            '',
                                                      ),
                                                    ),
                                                    const SizedBox(height: 7),
                                                    Text(
                                                      item['title'] ?? '',
                                                      maxLines: 2,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      style: const TextStyle(
                                                        color: AppColors
                                                            .textPrimary,
                                                        fontSize: 16,
                                                        fontWeight:
                                                            FontWeight.w800,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),

                                              PopupMenuButton<String>(
                                                icon: const Icon(
                                                  Icons.more_vert_rounded,
                                                  color:
                                                      AppColors.textSecondary,
                                                ),
                                                shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(14),
                                                ),
                                                onSelected: (value) {
                                                  if (value == 'delete') {
                                                    controller.deleteHomework(
                                                      item,
                                                    );
                                                  }

                                                  if (value == 'edit') {
                                                    Get.to(
                                                      () => AddHomework(
                                                        className: className,
                                                        homework: item,
                                                      ),
                                                    );
                                                  }
                                                },
                                                itemBuilder: (context) => [
                                                  const PopupMenuItem(
                                                    value: 'edit',
                                                    child: Row(
                                                      children: [
                                                        Icon(
                                                          Icons.edit_rounded,
                                                          size: 19,
                                                        ),
                                                        SizedBox(width: 10),
                                                        Text('Edit'),
                                                      ],
                                                    ),
                                                  ),
                                                  const PopupMenuItem(
                                                    value: 'delete',
                                                    child: Row(
                                                      children: [
                                                        Icon(
                                                          Icons
                                                              .delete_outline_rounded,
                                                          size: 19,
                                                          color: Colors.red,
                                                        ),
                                                        SizedBox(width: 10),
                                                        Text('Delete'),
                                                      ],
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),

                                          const SizedBox(height: 13),

                                          Text(
                                            item['description'] ?? '',
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              color: AppColors.textSecondary,
                                              fontSize: 13,
                                              height: 1.4,
                                            ),
                                          ),

                                          const SizedBox(height: 13),

                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 7,
                                            ),
                                            decoration: BoxDecoration(
                                              color: subjectColor.withOpacity(
                                                0.09,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(20),
                                              border: Border.all(
                                                color: subjectColor.withOpacity(
                                                  0.18,
                                                ),
                                              ),
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                const Icon(
                                                  Icons.calendar_today_rounded,
                                                  size: 14,
                                                  color:
                                                      AppColors.textSecondary,
                                                ),
                                                const SizedBox(width: 6),
                                                Text(
                                                  'Due ${item['dueDate'] ?? ''}',
                                                  style: const TextStyle(
                                                    color:
                                                        AppColors.textSecondary,
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.w700,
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
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final columns = width >= 1120 ? 3 : (width >= 760 ? 2 : 1);
        if (columns == 1) {
          return ListView.builder(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.only(bottom: bottomPadding),
            itemCount: itemCount,
            itemBuilder: (context, index) => Padding(
              padding: EdgeInsets.only(bottom: spacing),
              child: itemBuilder(context, index),
            ),
          );
        }
        return GridView.builder(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.only(bottom: bottomPadding),
          itemCount: itemCount,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: 14,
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
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(color: color),
          const SizedBox(height: 14),
          const Text(
            'Loading...',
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
              style: FilledButton.styleFrom(backgroundColor: color),
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }
}
