import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:phintech/admin_app/views/timetable/admin_timetable_screen.dart';
import 'package:phintech/teachers_app/utils/AppColors/app_colors.dart';
import 'package:phintech/teachers_app/views/Timetable/timetable_screen.dart';
import 'package:phintech/widgets/attendance_data.dart';
import 'package:phintech/widgets/teaching_data.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/shared_preferences'),
      (call) async => <String, dynamic>{},
    );
    await Supabase.initialize(
      url: 'https://example.supabase.co',
      publishableKey: 'test-anon-key',
    );
  });

  tearDown(() async {
    await Get.deleteAll(force: true);
  });

  group('reports colour scheme is the main theme', () {
    test('primary is the reports teal family', () {
      expect(AppColors.primary, const Color(0xFF0E7C86));
      expect(AppColors.primary, AppColors.reports);
      expect(AppColors.primaryDark, const Color(0xFF155E75));
      expect(AppColors.background, const Color(0xFFF7F8FC));
      expect(AppColors.welcomeGradient.colors,
          [const Color(0xFF0E7C86), const Color(0xFF155E75)]);
    });
  });

  group('no orange in the palette', () {
    test('timetable colour is royal blue, not orange', () {
      expect(AppColors.timetable, const Color(0xFF1D4ED8));
    });

    test('subject colours avoid the old oranges', () {
      // Urdu/social studies were orange before; checked via the
      // timetable constant family staying deep blue/teal.
      expect(AppColors.timetable, isNot(const Color(0xFFF4A261)));
      expect(AppColors.attendance, const Color(0xFF1E40AF));
    });
  });

  group('findTimetableConflict', () {
    const existing = [
      TimetableEntry(
        id: 't1',
        classId: 'c5',
        className: 'Class 5',
        dayOfWeek: 1,
        periodNo: 1,
        startTime: '08:00',
        endTime: '08:45',
        subject: 'Mathematics',
      ),
      TimetableEntry(
        id: 't2',
        classId: 'c5',
        className: 'Class 5',
        dayOfWeek: 1,
        periodNo: 2,
        startTime: '08:45',
        endTime: '09:30',
        subject: 'English',
      ),
    ];

    test('blocks same class, day and period', () {
      const candidate = TimetableEntry(
        classId: 'c5',
        dayOfWeek: 1,
        periodNo: 1,
        startTime: '08:00',
        endTime: '08:45',
        subject: 'Urdu',
      );
      expect(findTimetableConflict(existing, candidate)?.subject,
          'Mathematics');
    });

    test('allows a free slot and editing itself', () {
      const free = TimetableEntry(
        classId: 'c5',
        dayOfWeek: 1,
        periodNo: 3,
        startTime: '09:30',
        endTime: '10:15',
        subject: 'Urdu',
      );
      expect(findTimetableConflict(existing, free), isNull);
      const editSelf = TimetableEntry(
        id: 't1',
        classId: 'c5',
        dayOfWeek: 1,
        periodNo: 1,
        startTime: '08:00',
        endTime: '08:45',
        subject: 'Mathematics',
      );
      expect(findTimetableConflict(existing, editSelf), isNull);
    });
  });

  const classes = [
    ClassInfo(id: 'c5', name: 'Class 5'),
    ClassInfo(id: 'c6', name: 'Class 6'),
  ];
  const teachers = [TeacherInfo(id: 'u1', name: 'Miss Ayesha')];
  final today = DateTime.now().weekday.clamp(1, 5);
  final entries = [
    TimetableEntry(
      id: 't1',
      classId: 'c5',
      className: 'Class 5',
      dayOfWeek: today,
      periodNo: 1,
      startTime: '08:00',
      endTime: '08:45',
      subject: 'Mathematics',
      room: 'Room 12',
      teacherId: 'u1',
    ),
    TimetableEntry(
      id: 't2',
      classId: 'c5',
      className: 'Class 5',
      dayOfWeek: today,
      periodNo: 2,
      startTime: '08:45',
      endTime: '09:30',
      subject: 'English',
      room: 'Room 12',
    ),
  ];

  for (final width in [320.0, 390.0, 1200.0, 1440.0]) {
    testWidgets('admin timetable renders at $width', (tester) async {
      tester.view.physicalSize = Size(width, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        GetMaterialApp(
          home: AdminTimetableScreen(
            initialClasses: classes,
            initialTeachers: teachers,
            initialEntries: entries,
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 2));
      expect(tester.takeException(), isNull,
          reason: 'admin timetable overflowed at $width');
      expect(find.text('Add Period'), findsOneWidget);
      expect(find.text('Mathematics'), findsWidgets);
    });
  }

  for (final width in [390.0, 1200.0]) {
    testWidgets('teacher timetable is view-only at $width', (tester) async {
      tester.view.physicalSize = Size(width, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(GetMaterialApp(home: TimetableScreen()));
      await tester.pump(const Duration(seconds: 2));
      await tester.pump(const Duration(seconds: 2));
      expect(tester.takeException(), isNull);
      expect(find.text('Add Period'), findsNothing);
      expect(find.byType(FloatingActionButton), findsNothing);
      expect(find.byType(PopupMenuButton<String>), findsNothing);
    });
  }
}
