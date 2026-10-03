import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:phintech/teachers_app/utils/AppColors/app_colors.dart';
import 'package:phintech/teachers_app/utils/CustomWidgets/custom_dashboard_card.dart';
import 'package:phintech/students_app/Controllers/student_dashboard_controller.dart';

class StudentDashboard extends StatelessWidget {
  const StudentDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(
      StudentDashboardController(),
    );

    final mq = MediaQuery.of(context);

    final clampedScale =
        mq.textScaler.scale(1.0).clamp(0.9, 1.1);

    final hPad =
        (mq.size.width * 0.05).clamp(16.0, 24.0);

    final gap =
        (mq.size.height * 0.013).clamp(8.0, 14.0);

    return MediaQuery(
      data: mq.copyWith(
        textScaler: TextScaler.linear(clampedScale),
      ),

      child: Scaffold(
        backgroundColor: AppColors.background,

        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              hPad,
              gap,
              hPad,
              gap,
            ),

            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [
                _buildHeader(controller),

                SizedBox(height: gap * 1.2),

                Expanded(
                  flex: 3,
                  child: _buildWelcomeBanner(
                    controller,
                  ),
                ),

                SizedBox(height: gap * 1.2),

                _sectionLabel('Quick Access'),

                SizedBox(height: gap * 0.9),

                Expanded(
                  flex: 7,

                  child: Column(
                    children: [
                      // Row 1
                      Expanded(
                        child: Row(
                          children: [
                            Expanded(
                              child: CustomDashboardCard(
                                title: 'Classes',
                                subtitle: 'My classes',
                                icon: Icons.groups_rounded,
                                color: AppColors.classes,
                                onTap: () {
                                  Get.snackbar(
                                    'Classes',
                                    'Classes screen will open here',
                                  );
                                },
                              ),
                            ),

                            SizedBox(width: gap),

                            Expanded(
                              child: CustomDashboardCard(
                                title: 'Homework',
                                subtitle: 'My assignments',
                                icon: Icons.assignment_rounded,
                                color: AppColors.homework,
                                onTap: () {
                                  Get.snackbar(
                                    'Homework',
                                    'Homework screen will open here',
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: gap),

                      // Row 2
                      Expanded(
                        child: Row(
                          children: [
                            Expanded(
                              child: CustomDashboardCard(
                                title: 'Calendar',
                                subtitle: 'School events',
                                icon: Icons.calendar_month_rounded,
                                color: AppColors.calendar,
                                onTap: () {
                                  Get.snackbar(
                                    'Calendar',
                                    'Calendar screen will open here',
                                  );
                                },
                              ),
                            ),

                            SizedBox(width: gap),

                            Expanded(
                              child: CustomDashboardCard(
                                title: 'Timetable',
                                subtitle: 'My schedule',
                                icon: Icons.schedule_rounded,
                                color: AppColors.timetable,
                                onTap: () {
                                  Get.snackbar(
                                    'Timetable',
                                    'Timetable screen will open here',
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: gap),

                      // Row 3
                      Expanded(
                        child: Row(
                          children: [
                            Expanded(
                              child: CustomDashboardCard(
                                title: 'Date Sheet',
                                subtitle: 'Exam schedule',
                                icon: Icons.event_note_rounded,
                                color: AppColors.datesheet,
                                onTap: () {
                                  Get.snackbar(
                                    'Date Sheet',
                                    'Date sheet will open here',
                                  );
                                },
                              ),
                            ),

                            SizedBox(width: gap),

                            Expanded(
                              child: CustomDashboardCard(
                                title: 'Results',
                                subtitle: 'My results',
                                icon: Icons.bar_chart_rounded,
                                color: AppColors.primary,
                                onTap: () {
                                  Get.snackbar(
                                    'Results',
                                    'Results screen will open here',
                                  );
                                },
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
        ),
      ),
    );
  }

  // ------------------------------------------------
  // HEADER
  // ------------------------------------------------

  Widget _buildHeader(
    StudentDashboardController controller,
  ) {
    return SizedBox(
      height: 52,

      child: Row(
        children: [
          // Student Avatar
          Container(
            height: 50,
            width: 50,
            padding: const EdgeInsets.all(2.5),

            decoration: BoxDecoration(
              shape: BoxShape.circle,

              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,

                colors: [
                  AppColors.primary,
                  AppColors.primary.withOpacity(0.35),
                ],
              ),

              boxShadow: [
                BoxShadow(
                  color:
                      AppColors.primary.withOpacity(0.28),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),

            child: Container(
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.white,
              ),

              padding: const EdgeInsets.all(2),

              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,

                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,

                    colors: [
                      AppColors.primary,
                      Color.lerp(
                        AppColors.primary,
                        Colors.black,
                        0.18,
                      )!,
                    ],
                  ),
                ),

                child: const Icon(
                  Icons.school_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              mainAxisAlignment:
                  MainAxisAlignment.center,

              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [
                Text(
                  controller.greeting,
                  maxLines: 1,
                  overflow:
                      TextOverflow.ellipsis,

                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),

                const SizedBox(height: 2),

                const Text(
                  'Student',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),

          // Notification
          Stack(
            clipBehavior: Clip.none,

            children: [
              Container(
                height: 46,
                width: 46,

                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius:
                      BorderRadius.circular(16),

                  border: Border.all(
                    color: AppColors.border,
                  ),

                  boxShadow: [
                    BoxShadow(
                      color:
                          Colors.black.withOpacity(0.05),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),

                child: const Icon(
                  Icons.notifications_none_rounded,
                  color: AppColors.textPrimary,
                  size: 24,
                ),
              ),

              Positioned(
                top: 9,
                right: 10,

                child: Container(
                  height: 10,
                  width: 10,

                  decoration: BoxDecoration(
                    color: AppColors.notification,
                    shape: BoxShape.circle,

                    border: Border.all(
                      color: Colors.white,
                      width: 1.8,
                    ),

                    boxShadow: [
                      BoxShadow(
                        color: AppColors.notification
                            .withOpacity(0.4),
                        blurRadius: 6,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------
  // SECTION LABEL
  // ------------------------------------------------

  Widget _sectionLabel(String text) {
    return Row(
      children: [
        Container(
          height: 18,
          width: 4,

          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,

              colors: [
                AppColors.primary,
                AppColors.primary.withOpacity(0.5),
              ],
            ),

            borderRadius:
                BorderRadius.circular(4),
          ),
        ),

        const SizedBox(width: 10),

        Text(
          text,

          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),

        const SizedBox(width: 12),

        Expanded(
          child: Container(
            height: 1,

            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.border,
                  AppColors.border.withOpacity(0),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ------------------------------------------------
  // WELCOME BANNER
  // ------------------------------------------------

  Widget _buildWelcomeBanner(
    StudentDashboardController controller,
  ) {
    return LayoutBuilder(
      builder: (context, c) {
        final h = c.maxHeight;

        final iconBox =
            (h * 0.42).clamp(48.0, 68.0);

        final titleSize =
            (h * 0.17).clamp(19.0, 24.0);

        final subSize =
            (h * 0.095).clamp(12.0, 14.0);

        final showChip = h >= 120;

        return Container(
          width: double.infinity,

          decoration: BoxDecoration(
            gradient: AppColors.welcomeGradient,

            borderRadius:
                BorderRadius.circular(26),

            boxShadow: [
              BoxShadow(
                color:
                    AppColors.primary.withOpacity(0.32),
                blurRadius: 24,
                spreadRadius: -6,
                offset: const Offset(0, 12),
              ),
            ],
          ),

          child: ClipRRect(
            borderRadius:
                BorderRadius.circular(26),

            child: Stack(
              clipBehavior: Clip.hardEdge,

              children: [
                // Light overlay
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,

                        colors: [
                          Colors.white
                              .withOpacity(0.14),
                          Colors.white
                              .withOpacity(0.0),
                        ],

                        stops: const [
                          0.0,
                          0.6,
                        ],
                      ),
                    ),
                  ),
                ),

                // Decorative circle
                Positioned(
                  bottom: -h * 0.45,
                  left: -30,

                  child: Container(
                    height: 130,
                    width: 130,

                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white
                          .withOpacity(0.07),
                    ),
                  ),
                ),

                // Ring
                Positioned(
                  right: -h * 0.28,
                  top: -h * 0.22,

                  child: Container(
                    height: h * 1.25,
                    width: h * 1.25,

                    decoration: BoxDecoration(
                      shape: BoxShape.circle,

                      border: Border.all(
                        color: Colors.white
                            .withOpacity(0.10),
                        width: 1.2,
                      ),
                    ),
                  ),
                ),

                // Second ring
                Positioned(
                  right: -h * 0.10,
                  top: -h * 0.05,

                  child: Container(
                    height: h * 0.9,
                    width: h * 0.9,

                    decoration: BoxDecoration(
                      shape: BoxShape.circle,

                      border: Border.all(
                        color: Colors.white
                            .withOpacity(0.12),
                        width: 1.2,
                      ),
                    ),
                  ),
                ),

                Padding(
                  padding:
                      const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),

                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          mainAxisAlignment:
                              MainAxisAlignment.center,

                          crossAxisAlignment:
                              CrossAxisAlignment.start,

                          children: [
                            if (showChip) ...[
                              Container(
                                padding:
                                    const EdgeInsets
                                        .symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),

                                decoration:
                                    BoxDecoration(
                                  color: Colors.white
                                      .withOpacity(0.18),

                                  borderRadius:
                                      BorderRadius
                                          .circular(20),

                                  border:
                                      Border.all(
                                    color: Colors.white
                                        .withOpacity(0.25),
                                  ),
                                ),

                                child: Row(
                                  mainAxisSize:
                                      MainAxisSize.min,

                                  children: [
                                    const Icon(
                                      Icons
                                          .calendar_today_rounded,
                                      color:
                                          Colors.white,
                                      size: 11,
                                    ),

                                    const SizedBox(
                                      width: 6,
                                    ),

                                    Text(
                                      controller
                                          .todayLabel,

                                      style:
                                          const TextStyle(
                                        color:
                                            Colors.white,
                                        fontSize: 11,
                                        fontWeight:
                                            FontWeight
                                                .w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              const SizedBox(height: 8),
                            ],

                            Text(
                              'Welcome Back!',

                              maxLines: 1,
                              overflow:
                                  TextOverflow.ellipsis,

                              style: TextStyle(
                                color: Colors.white,
                                fontSize: titleSize,
                                height: 1.15,
                                fontWeight:
                                    FontWeight.w800,
                              ),
                            ),

                            const SizedBox(height: 5),

                            Text(
                              'Ready to learn something new?',

                              maxLines: 1,
                              overflow:
                                  TextOverflow.ellipsis,

                              style: TextStyle(
                                color: Colors.white
                                    .withOpacity(0.82),
                                fontSize: subSize,
                                height: 1.15,
                                fontWeight:
                                    FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(width: 10),

                      // Student icon
                      Container(
                        height: iconBox,
                        width: iconBox,

                        decoration:
                            BoxDecoration(
                          borderRadius:
                              BorderRadius.circular(
                            20,
                          ),

                          gradient:
                              LinearGradient(
                            begin:
                                Alignment.topLeft,
                            end:
                                Alignment.bottomRight,

                            colors: [
                              Colors.white
                                  .withOpacity(0.30),
                              Colors.white
                                  .withOpacity(0.10),
                            ],
                          ),

                          border: Border.all(
                            color: Colors.white
                                .withOpacity(0.35),
                          ),

                          boxShadow: [
                            BoxShadow(
                              color: Colors.black
                                  .withOpacity(0.10),
                              blurRadius: 14,
                              offset:
                                  const Offset(0, 6),
                            ),
                          ],
                        ),

                        child: Icon(
                          Icons
                              .auto_stories_rounded,
                          color: Colors.white,
                          size: iconBox * 0.52,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}