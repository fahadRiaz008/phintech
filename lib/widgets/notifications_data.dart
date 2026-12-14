import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// In-app notifications data layer (Phase 6).
///
/// Rows live in the `notifications` table
/// (supabase/phase6_notifications.sql). A user only ever reads
/// their own rows; new rows are created exclusively through the
/// security-definer RPCs `notify_users` / `notify_class` /
/// `notify_school`, which check the caller's role server-side
/// (students can never send, `notify_school` is Admin-only).
///
/// Everything here is best-effort and never throws: before the
/// Phase 6 SQL has run, [NotificationsService.refresh] simply
/// leaves the list empty with `tableReady == false`, and the
/// notify helpers silently do nothing — so homework / fees /
/// results flows can call them unconditionally.
///
/// Notification type strings (keep in sync with the SQL check
/// constraint): 'homework', 'result', 'fees', 'event',
/// 'payment', 'general'.

/// One notification row for the signed-in user.
class AppNotification {
  final String id;
  final String title;
  final String body;

  /// homework / result / fees / event / payment / general.
  final String type;

  /// Optional id of the thing this points at (homework id,
  /// fee bill id, event id, ...), as text.
  final String? relatedId;
  final bool isRead;
  final DateTime createdAt;

  const AppNotification({
    required this.id,
    required this.title,
    this.body = '',
    this.type = 'general',
    this.relatedId,
    this.isRead = false,
    required this.createdAt,
  });

  /// Tolerant row mapping: nulls / missing keys / odd types
  /// fall back to safe defaults instead of throwing.
  factory AppNotification.fromRow(Map<String, dynamic> row) {
    final rawType = row['type']?.toString().trim().toLowerCase() ?? '';
    final rawRelated = row['related_id']?.toString().trim();
    return AppNotification(
      id: row['id']?.toString() ?? '',
      title: row['title']?.toString() ?? '',
      body: row['body']?.toString() ?? '',
      type: rawType.isEmpty ? 'general' : rawType,
      relatedId: (rawRelated == null || rawRelated.isEmpty) ? null : rawRelated,
      isRead: row['is_read'] == true || row['is_read'] == 1,
      createdAt: _parseDate(row['created_at']),
    );
  }

  static DateTime _parseDate(Object? value) {
    if (value is DateTime) return value;
    return DateTime.tryParse(value?.toString() ?? '')?.toLocal() ??
        DateTime.now();
  }

  AppNotification copyWith({bool? isRead}) {
    return AppNotification(
      id: id,
      title: title,
      body: body,
      type: type,
      relatedId: relatedId,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt,
    );
  }

  /// Icon per type (deep, mature set — same family as the rest
  /// of the inner screens).
  IconData get icon {
    switch (type) {
      case 'homework':
        return Icons.assignment_rounded;
      case 'result':
        return Icons.emoji_events_rounded;
      case 'fees':
        return Icons.receipt_long_rounded;
      case 'event':
        return Icons.event_rounded;
      case 'payment':
        return Icons.payments_rounded;
      default:
        return Icons.notifications_rounded;
    }
  }

  /// Deep colour per type. Fixed literals (not AppColors) so
  /// the type identity stays deep and recognisable in both
  /// light and dark mode: emerald homework, burgundy result,
  /// red fee bill due, royal-blue event, deep-green payment
  /// received, teal general. No pink / purple / orange / pastel.
  Color get color {
    switch (type) {
      case 'homework':
        return const Color(0xFF047857); // deep emerald
      case 'result':
        return const Color(0xFF881337); // burgundy
      case 'fees':
        return const Color(0xFFE5484D); // red — bill due
      case 'event':
        return const Color(0xFF1D4ED8); // royal blue
      case 'payment':
        return const Color(0xFF15803D); // deep green — received
      default:
        return const Color(0xFF0E7C86); // brand teal
    }
  }

  String get timeAgo => timeAgoLabel(createdAt);

  /// 'Just now', '5 minutes ago', '2 hours ago', '3 days ago',
  /// '2 weeks ago', then a plain date for anything older.
  /// [now] is injectable for tests.
  static String timeAgoLabel(DateTime time, {DateTime? now}) {
    final diff = (now ?? DateTime.now()).difference(time);
    if (diff.isNegative || diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) {
      final m = diff.inMinutes;
      return m == 1 ? '1 minute ago' : '$m minutes ago';
    }
    if (diff.inHours < 24) {
      final h = diff.inHours;
      return h == 1 ? '1 hour ago' : '$h hours ago';
    }
    if (diff.inDays < 7) {
      final d = diff.inDays;
      return d == 1 ? '1 day ago' : '$d days ago';
    }
    if (diff.inDays < 30) {
      final w = diff.inDays ~/ 7;
      return w == 1 ? '1 week ago' : '$w weeks ago';
    }
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${time.day} ${months[time.month - 1]} ${time.year}';
  }

  @override
  bool operator ==(Object other) => other is AppNotification && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

/// Reactive notifications store for the signed-in user.
///
/// Registered lazily via [instance]; the constructor never
/// touches Supabase, so tests can build/subclass it freely.
class NotificationsService extends GetxService {
  /// Latest notifications for the signed-in user, newest first.
  final RxList<AppNotification> items = <AppNotification>[].obs;

  /// Unread count for the bell badge (kept in sync with
  /// [items] by every mutation below).
  final RxInt unreadCount = 0.obs;

  /// False until a fetch succeeds. Stays false before the
  /// Phase 6 SQL has run (missing table) or on any fetch
  /// error — the UI then just shows its friendly empty state.
  final RxBool tableReady = false.obs;

  /// True while [refresh] is in flight.
  final RxBool isLoading = false.obs;

  static NotificationsService get instance =>
      Get.isRegistered<NotificationsService>()
      ? Get.find<NotificationsService>()
      : Get.put(NotificationsService());

  @override
  void onInit() {
    super.onInit();
    // Best-effort first load so the bell badge is right as
    // soon as a dashboard appears. Never throws.
    refresh();
  }

  /// Null when Supabase is not initialised (tests, early
  /// startup) — every caller below treats that as "do nothing".
  SupabaseClient? get _client {
    try {
      return Supabase.instance.client;
    } catch (_) {
      return null;
    }
  }

  String? get _userId {
    try {
      return _client?.auth.currentUser?.id;
    } catch (_) {
      return null;
    }
  }

  /// Unread count for any list (pure, so it is unit-testable).
  static int countUnread(Iterable<AppNotification> list) =>
      list.where((n) => !n.isRead).length;

  /// Replaces [items] and re-syncs [unreadCount].
  void replaceItems(List<AppNotification> list) {
    items.assignAll(list);
    unreadCount.value = countUnread(items);
  }

  void _syncUnread() => unreadCount.value = countUnread(items);

  /// Fetches the signed-in user's latest 50 notifications.
  /// Graceful on a missing table / no session / any error:
  /// list cleared, [tableReady] false, never throws.
  Future<void> refresh() async {
    final client = _client;
    final userId = _userId;
    if (client == null || userId == null) {
      tableReady.value = false;
      replaceItems(const []);
      return;
    }
    isLoading.value = true;
    try {
      final rows = await client
          .from('notifications')
          .select('id, title, body, type, related_id, is_read, created_at')
          .eq('user_id', userId)
          .order('created_at', ascending: false)
          .limit(50);
      replaceItems([
        for (final row in rows)
          AppNotification.fromRow(Map<String, dynamic>.from(row)),
      ]);
      tableReady.value = true;
    } catch (_) {
      // Table not created yet (Phase 6 SQL not run) or any
      // other failure: show the empty state, never crash.
      tableReady.value = false;
      replaceItems(const []);
    } finally {
      isLoading.value = false;
    }
  }

  /// Marks one notification read: optimistic local update,
  /// then a best-effort database update.
  Future<void> markRead(AppNotification notification) async {
    if (notification.isRead) return;
    final index = items.indexWhere((n) => n.id == notification.id);
    if (index >= 0) {
      items[index] = items[index].copyWith(isRead: true);
      _syncUnread();
    }
    final client = _client;
    final userId = _userId;
    if (client == null || userId == null || notification.id.isEmpty) {
      return;
    }
    try {
      await client
          .from('notifications')
          .update({'is_read': true})
          .eq('id', notification.id)
          .eq('user_id', userId);
    } catch (_) {
      // Best-effort: the local state already reflects the tap;
      // the next refresh reconciles with the server.
    }
  }

  /// Marks every notification read (optimistic + best-effort).
  Future<void> markAllRead() async {
    if (unreadCount.value == 0) return;
    replaceItems([for (final n in items) n.copyWith(isRead: true)]);
    final client = _client;
    final userId = _userId;
    if (client == null || userId == null) return;
    try {
      await client
          .from('notifications')
          .update({'is_read': true})
          .eq('user_id', userId)
          .eq('is_read', false);
    } catch (_) {
      // Best-effort, as above.
    }
  }

  // ----------------------------------------------------------------
  // Sending (best-effort, never throw). Server-side role checks
  // in the RPCs are the real gate; a student calling these, or
  // the Phase 6 SQL not having run yet, is a silent no-op.
  // ----------------------------------------------------------------

  /// Notifies every student of a class. Admin: any class.
  /// Teacher: only their assigned classes (enforced in SQL).
  Future<void> notifyClass({
    required String classId,
    required String title,
    required String body,
    required String type,
    String? relatedId,
  }) async {
    if (classId.trim().isEmpty || title.trim().isEmpty) return;
    await _rpc('notify_class', {
      'p_class_id': classId,
      'p_title': title,
      'p_body': body,
      'p_type': type,
      'p_related_id': relatedId,
    });
  }

  /// Notifies an explicit list of profile ids (Admin/Teacher).
  /// Duplicates, blanks and the caller are skipped server-side.
  Future<void> notifyUsers({
    required List<String> userIds,
    required String title,
    required String body,
    required String type,
    String? relatedId,
  }) async {
    final ids = userIds
        .map((id) => id.trim())
        .where((id) => id.isNotEmpty)
        .toSet()
        .toList();
    if (ids.isEmpty || title.trim().isEmpty) return;
    await _rpc('notify_users', {
      'p_user_ids': ids,
      'p_title': title,
      'p_body': body,
      'p_type': type,
      'p_related_id': relatedId,
    });
  }

  /// Notifies the whole school. ADMIN ONLY (enforced in SQL);
  /// teachers should use [notifyClass] per assigned class.
  Future<void> notifySchool({
    required String title,
    required String body,
    required String type,
    String? relatedId,
  }) async {
    if (title.trim().isEmpty) return;
    await _rpc('notify_school', {
      'p_title': title,
      'p_body': body,
      'p_type': type,
      'p_related_id': relatedId,
    });
  }

  Future<void> _rpc(String function, Map<String, dynamic> params) async {
    final client = _client;
    if (client == null) return;
    try {
      await client.rpc(function, params: params);
    } catch (_) {
      // Silent by design: notifications must never break the
      // homework / fees / results flow that triggered them.
    }
  }
}
