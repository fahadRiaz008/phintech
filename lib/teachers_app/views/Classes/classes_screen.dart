import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phintech/teachers_app/controllers/classes_controller/classes_controller.dart';
import 'package:phintech/teachers_app/utils/AppColors/app_colors.dart';
import 'package:phintech/widgets/glass_polish.dart';
import 'package:phintech/teachers_app/views/students_screen/class_students_screen.dart';

class ClassesScreen extends StatelessWidget {
  ClassesScreen({super.key});

  final ClassesController controller = Get.put(ClassesController());

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    final wide = MediaQuery.sizeOf(context).width >= 1024;
    // Summary band: fixed above the scroll area on mobile/tablet
    // (<1024), first item inside the scroll on web (>=1024).
    final summaryBand = Obx(
      () => GlassSummaryBand(
        title: 'My Classes',
        subtitle: 'Tap a class to view its students',
        icon: Icons.groups_rounded,
        gradientColors: [AppColors.primary, Color(0xFF0B6E7A)],
        stats: [
          GlassStat(
            icon: Icons.meeting_room_rounded,
            label: 'Classes',
            value: controller.classes.length,
          ),
          GlassStat(
            icon: Icons.school_rounded,
            label: 'Assigned',
            value: controller.classes.length,
          ),
        ],
      ),
    );
    final List<Color> colors = [
      AppColors.primary,
      AppColors.homework,
      AppColors.calendar,
      AppColors.timetable,
      AppColors.datesheet,
      AppColors.primaryDark,
    ];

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
                    padding: EdgeInsets.symmetric(
                      horizontal: compact ? 10 : 12,
                      vertical: compact ? 8 : 10,
                    ),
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
                        GestureDetector(
                          onTap: () {
                            Get.back();
                          },
                          child: Container(
                            height: compact ? 40 : 46,
                            width: compact ? 40 : 46,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.16),
                              borderRadius: BorderRadius.circular(15),
                              border: Border.all(
                                color: Colors.white.withOpacity(0.20),
                              ),
                            ),
                            child: Icon(
                              Icons.arrow_back_rounded,
                              color: Colors.white,
                              size: compact ? 20 : 23,
                            ),
                          ),
                        ),

                        SizedBox(width: compact ? 10 : 12),

                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Classes',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: compact ? 17.5 : 19,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.3,
                                ),
                              ),
                              SizedBox(height: 2),
                              Text(
                                'Manage your classes',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),

                        Container(
                          height: compact ? 40 : 46,
                          width: compact ? 40 : 46,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.16),
                            borderRadius: BorderRadius.circular(15),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.20),
                            ),
                          ),
                          child: Icon(
                            Icons.school_rounded,
                            color: Colors.white,
                            size: compact ? 20 : 23,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                if (!wide)
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      compact ? 14 : 20,
                      compact ? 12 : 16,
                      compact ? 14 : 20,
                      0,
                    ),
                    child: summaryBand,
                  ),
                if (!wide) SizedBox(height: compact ? 2 : 4),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: controller.refresh,
                    color: AppColors.primary,
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(
                        parent: BouncingScrollPhysics(),
                      ),
                      padding: EdgeInsets.fromLTRB(
                        compact ? 14 : 20,
                        compact ? 12 : 16,
                        compact ? 14 : 20,
                        wide ? 420 : 28,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (wide) ...[
                            summaryBand,
                            SizedBox(height: compact ? 12 : 20),
                          ],

                          Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Select a Class',
                                      style: TextStyle(
                                        color: AppColors.textPrimary,
                                        fontSize: compact ? 20 : 23,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: -0.4,
                                      ),
                                    ),
                                    SizedBox(height: 5),
                                    Text(
                                      'Choose a class to continue',
                                      style: TextStyle(
                                        color: AppColors.textSecondary,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: compact ? 10 : 11,
                                  vertical: compact ? 6 : 7,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withOpacity(0.08),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      height: 6,
                                      width: 6,
                                      decoration: BoxDecoration(
                                        color: AppColors.primary,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Obx(
                                      () => Text(
                                        '${controller.classes.length} Classes',
                                        style: TextStyle(
                                          color: AppColors.primary,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),

                          SizedBox(height: compact ? 12 : 18),

                          Obx(() {
                            if (controller.isLoading.value &&
                                controller.classes.isEmpty) {
                              return SizedBox(
                                height: 320,
                                child: _LoadingState(color: AppColors.primary),
                              );
                            }
                            if (controller.loadError.value.isNotEmpty &&
                                controller.classes.isEmpty) {
                              return SizedBox(
                                height: 320,
                                child: _LoadErrorState(
                                  message: controller.loadError.value,
                                  color: AppColors.primary,
                                  onRetry: controller.refresh,
                                ),
                              );
                            }
                            if (controller.classes.isEmpty) {
                              return const SizedBox(
                                height: 320,
                                child: GlassEmptyState(
                                  icon: Icons.groups_rounded,
                                  title: 'No classes assigned yet',
                                  subtitle:
                                      'Ask the admin to assign classes to you.',
                                ),
                              );
                            }
                            return _ResponsiveCardList(
                              itemCount: controller.classes.length,
                              cardExtent: 76,
                              spacing: compact ? 9 : 12,
                              bottomPadding: 10,
                              itemBuilder: (context, index) {
                                final className = controller.classes[index];
                                final color = colors[index % colors.length];

                                return StaggeredItem(
                                  index: index,
                                  child: PressScale(
                                    onTap: () {
                                      Get.to(
                                        () => ClassStudentsScreen(
                                          className: className,
                                        ),
                                      );
                                    },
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
                                            color: color.withOpacity(0.07),
                                            blurRadius: compact ? 10 : 16,
                                            spreadRadius: -2,
                                            offset: Offset(0, compact ? 4 : 7),
                                          ),
                                        ],
                                      ),
                                      child: Stack(
                                        children: [
                                          Positioned(
                                            left: 0,
                                            top: compact ? 14 : 17,
                                            bottom: compact ? 14 : 17,
                                            child: Container(
                                              width: 4,
                                              decoration: BoxDecoration(
                                                color: color,
                                                borderRadius:
                                                    const BorderRadius.only(
                                                      topRight: Radius.circular(
                                                        5,
                                                      ),
                                                      bottomRight:
                                                          Radius.circular(5),
                                                    ),
                                              ),
                                            ),
                                          ),

                                          Padding(
                                            padding: EdgeInsets.fromLTRB(
                                              compact ? 14 : 16,
                                              compact ? 9 : 11,
                                              12,
                                              compact ? 9 : 11,
                                            ),
                                            child: Row(
                                              children: [
                                                Container(
                                                  height: compact ? 42 : 52,
                                                  width: compact ? 42 : 52,
                                                  decoration: BoxDecoration(
                                                    color: color.withOpacity(
                                                      0.09,
                                                    ),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          17,
                                                        ),
                                                  ),
                                                  child: Icon(
                                                    Icons.groups_rounded,
                                                    color: color,
                                                    size: compact ? 20 : 25,
                                                  ),
                                                ),

                                                SizedBox(
                                                  width: compact ? 11 : 14,
                                                ),

                                                Expanded(
                                                  child: Column(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .center,
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      Text(
                                                        className,
                                                        maxLines: 1,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                        style: TextStyle(
                                                          color: AppColors
                                                              .textPrimary,
                                                          fontSize: compact
                                                              ? 15
                                                              : 16,
                                                          fontWeight:
                                                              FontWeight.w800,
                                                          letterSpacing: -0.2,
                                                        ),
                                                      ),

                                                      const SizedBox(height: 4),

                                                      Row(
                                                        children: [
                                                          Container(
                                                            height: 5,
                                                            width: 5,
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
                                                              'View class details',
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
                                                  height: 38,
                                                  width: 38,
                                                  decoration: BoxDecoration(
                                                    color: color.withOpacity(
                                                      0.08,
                                                    ),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          13,
                                                        ),
                                                  ),
                                                  child: Icon(
                                                    Icons.arrow_forward_rounded,
                                                    color: color,
                                                    size: 18,
                                                  ),
                                                ),
                                              ],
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
