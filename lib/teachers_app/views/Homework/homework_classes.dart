import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phintech/teachers_app/controllers/homework_controller/homework_controller.dart';
import 'package:phintech/teachers_app/utils/AppColors/app_colors.dart';
import 'package:phintech/widgets/glass_polish.dart';
import 'package:phintech/teachers_app/views/Homework/homework_list.dart';

class HomeworkClasses extends StatelessWidget {
  HomeworkClasses({super.key});

  final HomeworkController controller = Get.put(HomeworkController());

  List<Color> get cardColors => [
    AppColors.homework,
    AppColors.primary,
    AppColors.calendar,
    AppColors.timetable,
    AppColors.datesheet,
    AppColors.primaryDark,
  ];

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    return Scaffold(
      backgroundColor: AppColors.background,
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
                    constraints: BoxConstraints(minHeight: compact ? 60 : 72),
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
                                'Homework',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: compact ? 18.5 : 21,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              SizedBox(height: 2),
                              Text(
                                'Manage homework by class',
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
                            Icons.menu_book_rounded,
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
                          Obx(
                            () => GlassSummaryBand(
                              title: 'Homework by Class',
                              subtitle: 'Assign and track class homework',
                              icon: Icons.menu_book_rounded,
                              gradientColors: [
                                AppColors.homework,
                                Color(0xFF0F766E),
                              ],
                              stats: [
                                GlassStat(
                                  icon: Icons.meeting_room_rounded,
                                  label: 'Classes',
                                  value: controller.homeworkClasses.length,
                                ),
                                GlassStat(
                                  icon: Icons.assignment_rounded,
                                  label: 'Homework',
                                  value: controller.homeworkClasses.fold<int>(
                                    0,
                                    (sum, c) =>
                                        sum +
                                        controller
                                            .getHomeworkForClass(c)
                                            .length,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          SizedBox(height: compact ? 12 : 20),

                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Select a Class',
                                      style: TextStyle(
                                        color: AppColors.textPrimary,
                                        fontSize: compact ? 19 : 22,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    SizedBox(height: 4),
                                    Text(
                                      'Choose a class to manage homework',
                                      style: TextStyle(
                                        color: AppColors.textSecondary,
                                        fontSize: compact ? 12 : 13,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: compact ? 10 : 12,
                                  vertical: compact ? 6 : 8,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.homework.withOpacity(0.10),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Obx(
                                  () => Text(
                                    '${controller.homeworkClasses.length} Classes',
                                    style: TextStyle(
                                      color: AppColors.homework,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),

                          SizedBox(height: compact ? 12 : 18),

                          Obx(() {
                            if (controller.isLoading.value &&
                                controller.homeworkClasses.isEmpty) {
                              return SizedBox(
                                height: 320,
                                child: _LoadingState(color: AppColors.homework),
                              );
                            }
                            if (controller.loadError.value.isNotEmpty &&
                                controller.homeworkClasses.isEmpty) {
                              return SizedBox(
                                height: 320,
                                child: _LoadErrorState(
                                  message: controller.loadError.value,
                                  color: AppColors.homework,
                                  onRetry: controller.refresh,
                                ),
                              );
                            }
                            if (controller.homeworkClasses.isEmpty) {
                              return SizedBox(
                                height: 320,
                                child: GlassEmptyState(
                                  icon: Icons.menu_book_rounded,
                                  title: 'No classes assigned yet',
                                  subtitle:
                                      'Ask the admin to assign classes to you.',
                                  color: AppColors.homework,
                                ),
                              );
                            }
                            return _ResponsiveCardList(
                              itemCount: controller.homeworkClasses.length,
                              cardExtent: 76,
                              spacing: compact ? 9 : 12,
                              bottomPadding: 10,
                              itemBuilder: (context, index) {
                                final className =
                                    controller.homeworkClasses[index];

                                final color =
                                    cardColors[index % cardColors.length];
                                final count = controller.homeworkCountForClass(
                                  className,
                                );

                                return StaggeredItem(
                                  index: index,
                                  child: Container(
                                    height: compact ? 64 : 76,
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
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(
                                        compact ? 17 : 21,
                                      ),
                                      child: Material(
                                        color: Colors.transparent,
                                        child: InkWell(
                                          onTap: () {
                                            Get.to(
                                              () => HomeworkList(
                                                className: className,
                                              ),
                                            );
                                          },
                                          splashColor: color.withOpacity(0.08),
                                          highlightColor: color.withOpacity(
                                            0.04,
                                          ),
                                          child: Row(
                                            children: [
                                              Container(width: 4, color: color),

                                              const SizedBox(width: 13),

                                              Container(
                                                height: compact ? 42 : 52,
                                                width: compact ? 42 : 52,
                                                decoration: BoxDecoration(
                                                  color: color.withOpacity(
                                                    0.10,
                                                  ),
                                                  borderRadius:
                                                      BorderRadius.circular(16),
                                                ),
                                                child: Icon(
                                                  Icons.menu_book_rounded,
                                                  color: color,
                                                  size: compact ? 20 : 25,
                                                ),
                                              ),

                                              const SizedBox(width: 13),

                                              Expanded(
                                                child: Column(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.center,
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      className,
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      style: TextStyle(
                                                        color: AppColors
                                                            .textPrimary,
                                                        fontSize: compact
                                                            ? 15
                                                            : 16,
                                                        fontWeight:
                                                            FontWeight.w800,
                                                      ),
                                                    ),

                                                    const SizedBox(height: 5),

                                                    Row(
                                                      children: [
                                                        Container(
                                                          width: 6,
                                                          height: 6,
                                                          decoration:
                                                              BoxDecoration(
                                                                color: color,
                                                                shape: BoxShape
                                                                    .circle,
                                                              ),
                                                        ),

                                                        const SizedBox(
                                                          width: 6,
                                                        ),

                                                        Flexible(
                                                          child: Text(
                                                            'View class homework',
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
                                                                      .w500,
                                                            ),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ],
                                                ),
                                              ),

                                              Container(
                                                margin: const EdgeInsets.only(
                                                  right: 8,
                                                ),
                                                padding: EdgeInsets.symmetric(
                                                  horizontal: compact ? 8 : 9,
                                                  vertical: compact ? 4 : 5,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: color.withOpacity(
                                                    0.10,
                                                  ),
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                        999,
                                                      ),
                                                ),
                                                child: Text(
                                                  count == 1
                                                      ? '1 task'
                                                      : '$count tasks',
                                                  style: TextStyle(
                                                    color: color,
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.w800,
                                                  ),
                                                ),
                                              ),

                                              Container(
                                                margin: const EdgeInsets.only(
                                                  right: 14,
                                                ),
                                                height: 38,
                                                width: 38,
                                                decoration: BoxDecoration(
                                                  color: AppColors.dark
                                                      ? AppColors.surfaceMuted
                                                      : AppColors.background,
                                                  borderRadius:
                                                      BorderRadius.circular(12),
                                                ),
                                                child: Icon(
                                                  Icons
                                                      .arrow_forward_ios_rounded,
                                                  color:
                                                      AppColors.textSecondary,
                                                  size: 15,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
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
