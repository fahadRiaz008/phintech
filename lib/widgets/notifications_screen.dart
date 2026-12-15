import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phintech/teachers_app/utils/AppColors/app_colors.dart';
import 'package:phintech/widgets/animated_widgets.dart';
import 'package:phintech/widgets/glass_polish.dart';
import 'package:phintech/widgets/notifications_data.dart';

/// Notifications inbox for the signed-in user (Admin, Teacher
/// or Student — each sees only their own rows).
///
/// Compact tiles in the people-list anatomy: slim accent bar,
/// deep-colour type icon chip, title, two-line body, time ago
/// and an unread dot/highlight. Tap marks a notification read;
/// pull down to refresh. Before the Phase 6 SQL has run (or
/// when there is simply nothing yet) it shows the friendly
/// empty state — never an error.
///
/// The caller should invoke `NotificationsService.instance
/// .refresh()` when opening this screen (e.g. from the bell)
/// so the list is fresh; the service also loads once when it
/// is first registered.
class NotificationsScreen extends StatelessWidget {
  /// Injectable for tests; defaults to the shared service.
  final NotificationsService? service;

  /// Defaults to popping the current route.
  final VoidCallback? onBack;

  const NotificationsScreen({super.key, this.service, this.onBack});

  @override
  Widget build(BuildContext context) {
    final svc = service ?? NotificationsService.instance;
    final compact = MediaQuery.sizeOf(context).width < 600;
    final pad = compact ? 14.0 : 20.0;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: Obx(() {
              final unread = svc.unreadCount.value;
              final items = svc.items;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: EdgeInsets.fromLTRB(pad, pad, pad, 0),
                    child: ModernInnerHeader(
                      title: 'Notifications',
                      subtitle: unread == 0
                          ? 'You are all caught up'
                          : unread == 1
                          ? '1 unread notification'
                          : '$unread unread notifications',
                      icon: Icons.notifications_rounded,
                      gradientColors: [
                        AppColors.primary,
                        AppColors.primaryDark,
                      ],
                      onBack:
                          onBack ??
                          () {
                            if (Navigator.of(context).canPop()) {
                              Navigator.of(context).pop();
                            }
                          },
                    ),
                  ),
                  Expanded(
                    child: RefreshIndicator(
                      color: AppColors.primary,
                      onRefresh: svc.refresh,
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: EdgeInsets.fromLTRB(pad, 10, pad, pad + 8),
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(2, 0, 0, 8),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    items.isEmpty
                                        ? 'Latest updates'
                                        : unread == 0
                                        ? 'All read'
                                        : '$unread unread',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: compact ? 11.5 : 12.5,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.2,
                                    ),
                                  ),
                                ),
                                TextButton.icon(
                                  onPressed: unread == 0
                                      ? null
                                      : () => svc.markAllRead(),
                                  style: TextButton.styleFrom(
                                    foregroundColor: AppColors.primary,
                                    disabledForegroundColor: AppColors
                                        .textSecondary
                                        .withValues(alpha: 0.55),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 6,
                                    ),
                                    minimumSize: Size.zero,
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                    textStyle: TextStyle(
                                      fontSize: compact ? 12 : 12.5,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  icon: const Icon(
                                    Icons.done_all_rounded,
                                    size: 16,
                                  ),
                                  label: const Text('Mark all read'),
                                ),
                              ],
                            ),
                          ),
                          if (svc.isLoading.value && items.isEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 56),
                              child: Center(
                                child: CircularProgressIndicator(
                                  color: AppColors.primary,
                                ),
                              ),
                            )
                          else if (items.isEmpty)
                            Padding(
                              padding: EdgeInsets.only(top: compact ? 36 : 56),
                              child: GlassEmptyState(
                                icon: Icons.notifications_none_rounded,
                                title: 'No notifications yet',
                                subtitle:
                                    'Homework, results, fees and school '
                                    'events will appear here.',
                                color: AppColors.primary,
                              ),
                            )
                          else
                            for (var i = 0; i < items.length; i++) ...[
                              if (i > 0) SizedBox(height: compact ? 9 : 11),
                              FadeSlideIn(
                                delay: Duration(
                                  milliseconds: i * 55 > 330 ? 330 : i * 55,
                                ),
                                child: _NotificationTile(
                                  notification: items[i],
                                  compact: compact,
                                  onTap: () => svc.markRead(items[i]),
                                ),
                              ),
                            ],
                        ],
                      ),
                    ),
                  ),
                ],
              );
            }),
          ),
        ),
      ),
    );
  }
}

/// One compact notification row (people-list tile anatomy).
class _NotificationTile extends StatelessWidget {
  final AppNotification notification;
  final bool compact;
  final VoidCallback onTap;

  const _NotificationTile({
    required this.notification,
    required this.compact,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final n = notification;
    final color = n.color;
    final radius = compact ? 17.0 : 20.0;
    final chip = compact ? 40.0 : 46.0;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(radius),
        child: Container(
          decoration: BoxDecoration(
            // Unread rows carry a whisper of their type colour;
            // read rows sit on the plain theme surface.
            color: n.isRead
                ? AppColors.white
                : Color.alphaBlend(
                    color.withValues(alpha: 0.055),
                    AppColors.white,
                  ),
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(
              color: n.isRead
                  ? AppColors.border
                  : color.withValues(alpha: 0.35),
              width: n.isRead ? 1 : 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: compact ? 0.05 : 0.07),
                blurRadius: compact ? 10 : 14,
                spreadRadius: -2,
                offset: Offset(0, compact ? 3 : 5),
              ),
            ],
          ),
          child: Stack(
            children: [
              Positioned(
                left: 0,
                top: compact ? 13 : 15,
                bottom: compact ? 13 : 15,
                child: Container(
                  width: 4,
                  decoration: BoxDecoration(
                    color: n.isRead ? color.withValues(alpha: 0.35) : color,
                    borderRadius: const BorderRadius.only(
                      topRight: Radius.circular(5),
                      bottomRight: Radius.circular(5),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  compact ? 13 : 15,
                  compact ? 10 : 12,
                  compact ? 11 : 13,
                  compact ? 10 : 12,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: chip,
                      width: chip,
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(13),
                        border: Border.all(
                          color: color.withValues(alpha: 0.18),
                        ),
                      ),
                      child: Icon(
                        n.icon,
                        color: color,
                        size: compact ? 19 : 21,
                      ),
                    ),
                    SizedBox(width: compact ? 10 : 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            n.title.isEmpty ? 'Notification' : n.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: compact ? 13.5 : 14.5,
                              fontWeight: n.isRead
                                  ? FontWeight.w600
                                  : FontWeight.w800,
                              letterSpacing: -0.2,
                            ),
                          ),
                          if (n.body.isNotEmpty) ...[
                            const SizedBox(height: 3),
                            Text(
                              n.body,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: compact ? 11.5 : 12,
                                height: 1.35,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                          const SizedBox(height: 5),
                          Row(
                            children: [
                              Icon(
                                Icons.schedule_rounded,
                                size: 12,
                                color: AppColors.textSecondary,
                              ),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  n.timeAgo,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    if (!n.isRead) ...[
                      const SizedBox(width: 8),
                      Padding(
                        padding: const EdgeInsets.only(top: 5),
                        child: Container(
                          height: 9,
                          width: 9,
                          decoration: BoxDecoration(
                            color: AppColors.notification,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.notification.withValues(
                                  alpha: 0.35,
                                ),
                                blurRadius: 5,
                                spreadRadius: 1,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
