import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:phintech/widgets/notifications_data.dart';
import 'package:phintech/widgets/notifications_screen.dart';

/// Fake service: no Supabase, refresh is a no-op, items are
/// seeded locally. Exercises the real mark-read logic, whose
/// database half is best-effort and silently skips when
/// Supabase is not initialised.
class _FakeNotificationsService extends NotificationsService {
  _FakeNotificationsService(List<AppNotification> seed) {
    replaceItems(seed);
    tableReady.value = true;
  }

  @override
  Future<void> refresh() async {}
}

AppNotification _n({
  String id = '1',
  String title = 'New homework',
  String body = 'Mathematics worksheet, due tomorrow.',
  String type = 'homework',
  bool isRead = false,
  DateTime? createdAt,
}) {
  return AppNotification(
    id: id,
    title: title,
    body: body,
    type: type,
    isRead: isRead,
    createdAt: createdAt ?? DateTime.now(),
  );
}

void main() {
  group('AppNotification.fromRow', () {
    test('maps a full row', () {
      final n = AppNotification.fromRow({
        'id': 'abc-123',
        'title': 'Fee bill generated',
        'body': 'Your July bill is ready.',
        'type': 'fees',
        'related_id': 'bill-9',
        'is_read': true,
        'created_at': '2026-12-14T10:30:00.000Z',
      });
      expect(n.id, 'abc-123');
      expect(n.title, 'Fee bill generated');
      expect(n.body, 'Your July bill is ready.');
      expect(n.type, 'fees');
      expect(n.relatedId, 'bill-9');
      expect(n.isRead, isTrue);
      expect(n.createdAt.toUtc().hour, 10);
    });

    test('nulls and missing keys fall back safely', () {
      final n = AppNotification.fromRow({
        'id': null,
        'title': null,
        'body': null,
        'type': null,
        'related_id': null,
        'is_read': null,
        'created_at': null,
      });
      expect(n.id, '');
      expect(n.title, '');
      expect(n.body, '');
      expect(n.type, 'general');
      expect(n.relatedId, isNull);
      expect(n.isRead, isFalse);
      expect(n.createdAt, isNotNull);

      final empty = AppNotification.fromRow(const {});
      expect(empty.type, 'general');
      expect(empty.isRead, isFalse);
    });

    test('normalises type case and blank related_id', () {
      final n = AppNotification.fromRow({
        'type': ' Result ',
        'related_id': '  ',
        'is_read': 1,
      });
      expect(n.type, 'result');
      expect(n.relatedId, isNull);
      expect(n.isRead, isTrue);
    });
  });

  group('timeAgoLabel', () {
    final now = DateTime(2026, 12, 14, 12, 0);

    test('just now and minutes', () {
      expect(AppNotification.timeAgoLabel(now, now: now), 'Just now');
      expect(
        AppNotification.timeAgoLabel(
          now.subtract(const Duration(seconds: 30)),
          now: now,
        ),
        'Just now',
      );
      expect(
        AppNotification.timeAgoLabel(
          now.subtract(const Duration(minutes: 1)),
          now: now,
        ),
        '1 minute ago',
      );
      expect(
        AppNotification.timeAgoLabel(
          now.subtract(const Duration(minutes: 45)),
          now: now,
        ),
        '45 minutes ago',
      );
    });

    test('hours and days', () {
      expect(
        AppNotification.timeAgoLabel(
          now.subtract(const Duration(hours: 1)),
          now: now,
        ),
        '1 hour ago',
      );
      expect(
        AppNotification.timeAgoLabel(
          now.subtract(const Duration(hours: 5)),
          now: now,
        ),
        '5 hours ago',
      );
      expect(
        AppNotification.timeAgoLabel(
          now.subtract(const Duration(days: 1)),
          now: now,
        ),
        '1 day ago',
      );
      expect(
        AppNotification.timeAgoLabel(
          now.subtract(const Duration(days: 3)),
          now: now,
        ),
        '3 days ago',
      );
    });

    test('weeks, old dates and future times', () {
      expect(
        AppNotification.timeAgoLabel(
          now.subtract(const Duration(days: 14)),
          now: now,
        ),
        '2 weeks ago',
      );
      expect(
        AppNotification.timeAgoLabel(DateTime(2026, 10, 2), now: now),
        '2 Oct 2026',
      );
      expect(
        AppNotification.timeAgoLabel(
          now.add(const Duration(minutes: 10)),
          now: now,
        ),
        'Just now',
      );
    });
  });

  group('type icon and colour mapping', () {
    test('every type has its deep colour and icon', () {
      final expected = <String, (Color, IconData)>{
        'homework': (const Color(0xFF047857), Icons.assignment_rounded),
        'result': (const Color(0xFF881337), Icons.emoji_events_rounded),
        'fees': (const Color(0xFFE5484D), Icons.receipt_long_rounded),
        'event': (const Color(0xFF1D4ED8), Icons.event_rounded),
        'payment': (const Color(0xFF15803D), Icons.payments_rounded),
        'general': (const Color(0xFF0E7C86), Icons.notifications_rounded),
      };
      for (final entry in expected.entries) {
        final n = _n(type: entry.key);
        expect(n.color, entry.value.$1, reason: entry.key);
        expect(n.icon, entry.value.$2, reason: entry.key);
      }
    });

    test('unknown type falls back to general teal, never pink/purple', () {
      final n = _n(type: 'something-new');
      expect(n.color, const Color(0xFF0E7C86));
      expect(n.icon, Icons.notifications_rounded);

      for (final type in [
        'homework',
        'result',
        'fees',
        'event',
        'payment',
        'general',
        'unknown',
      ]) {
        final hsl = HSLColor.fromColor(_n(type: type).color);
        // Purple hues live roughly between 255 and 330. The
        // burgundy result colour (hue ~342, very dark) is a
        // deep red, not pink — lightness below separates them.
        expect(
          hsl.hue < 255 || hsl.hue > 330,
          isTrue,
          reason: '$type hue ${hsl.hue} must not be purple',
        );
        // Deep, not pastel/pink: the fee red is the lightest
        // of the set and still saturated, not washed out.
        expect(hsl.lightness, lessThan(0.62), reason: type);
        expect(hsl.saturation, greaterThan(0.5), reason: type);
      }
    });
  });

  group('unread count logic', () {
    test('countUnread counts only unread rows', () {
      expect(NotificationsService.countUnread(const []), 0);
      expect(
        NotificationsService.countUnread([
          _n(id: '1'),
          _n(id: '2', isRead: true),
          _n(id: '3'),
        ]),
        2,
      );
    });

    test('replaceItems and markAllRead keep unreadCount in sync', () async {
      final svc = _FakeNotificationsService([
        _n(id: '1'),
        _n(id: '2', isRead: true),
        _n(id: '3'),
      ]);
      expect(svc.unreadCount.value, 2);

      await svc.markRead(svc.items.first);
      expect(svc.items.first.isRead, isTrue);
      expect(svc.unreadCount.value, 1);

      await svc.markAllRead();
      expect(svc.unreadCount.value, 0);
      expect(svc.items.every((n) => n.isRead), isTrue);
    });

    test('refresh and notify helpers never throw without Supabase', () async {
      final svc = NotificationsService();
      await svc.refresh();
      expect(svc.tableReady.value, isFalse);
      expect(svc.items, isEmpty);
      expect(svc.unreadCount.value, 0);

      await svc.notifyClass(
        classId: 'class-1',
        title: 'Homework',
        body: 'Due tomorrow',
        type: 'homework',
      );
      await svc.notifyUsers(
        userIds: const ['user-1', 'user-1', ''],
        title: 'Hello',
        body: '',
        type: 'general',
      );
      await svc.notifySchool(
        title: 'School closed',
        body: 'Tomorrow',
        type: 'event',
      );
    });
  });

  Future<void> pumpScreen(
    WidgetTester tester,
    double width,
    NotificationsService svc,
  ) async {
    tester.view.physicalSize = Size(width, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(home: NotificationsScreen(service: svc)),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
  }

  for (final width in [320.0, 390.0, 1200.0]) {
    testWidgets('empty state renders without overflow at $width', (
      tester,
    ) async {
      await pumpScreen(tester, width, _FakeNotificationsService(const []));
      expect(find.text('Notifications'), findsOneWidget);
      expect(find.text('No notifications yet'), findsOneWidget);
      expect(find.text('Mark all read'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  for (final width in [320.0, 390.0, 1200.0]) {
    testWidgets('populated list renders without overflow at $width', (
      tester,
    ) async {
      final svc = _FakeNotificationsService([
        _n(
          id: '1',
          title:
              'A very long homework title that must ellipsise '
              'cleanly on a narrow phone screen',
          body:
              'A long body that wraps over two lines and then '
              'ellipsises instead of overflowing the tile, however '
              'much text the sender wrote in it.',
          createdAt: DateTime.now().subtract(const Duration(minutes: 5)),
        ),
        _n(
          id: '2',
          title: 'Result published',
          body: 'Mathematics test result is now available.',
          type: 'result',
          isRead: true,
          createdAt: DateTime.now().subtract(const Duration(hours: 3)),
        ),
        _n(
          id: '3',
          title: 'Fee bill generated',
          body: 'Your December fee bill is ready to download.',
          type: 'fees',
          createdAt: DateTime.now().subtract(const Duration(days: 2)),
        ),
      ]);
      await pumpScreen(tester, width, svc);
      expect(find.textContaining('A very long homework'), findsOneWidget);
      expect(find.text('Result published'), findsOneWidget);
      expect(find.text('5 minutes ago'), findsOneWidget);
      expect(find.text('2 unread'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('tapping a tile marks it read; mark all read clears badge', (
    tester,
  ) async {
    final svc = _FakeNotificationsService([
      _n(id: '1', title: 'New homework'),
      _n(id: '2', title: 'Sports day', type: 'event'),
    ]);
    await pumpScreen(tester, 390, svc);
    expect(svc.unreadCount.value, 2);

    await tester.tap(find.text('New homework'));
    await tester.pump();
    expect(svc.items.first.isRead, isTrue);
    expect(svc.unreadCount.value, 1);

    await tester.tap(find.text('Mark all read'));
    await tester.pump();
    expect(svc.unreadCount.value, 0);
    expect(find.text('All read'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
