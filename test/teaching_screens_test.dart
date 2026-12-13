import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:phintech/students_app/views/std_datesheet_screen.dart';
import 'package:phintech/students_app/views/std_homework_screen.dart';
import 'package:phintech/students_app/views/std_timetable_screen.dart';
import 'package:phintech/teachers_app/views/Calender/calendar_screen.dart';
import 'package:phintech/teachers_app/views/Classes/classes_screen.dart';
import 'package:phintech/teachers_app/views/Datesheet/datesheet_screen.dart';
import 'package:phintech/teachers_app/views/Homework/homework_classes.dart';
import 'package:phintech/teachers_app/views/Timetable/timetable_screen.dart';
import 'package:phintech/widgets/attendance_data.dart';
import 'package:phintech/widgets/teaching_data.dart';
import 'package:phintech/widgets/teaching_forms.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// The wired inner screens with no signed-in user: every query
/// short-circuits to its clean empty/loading state, which must
/// render without overflow from small phones to wide web.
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

  final screens = <String, Widget Function()>{
    'teacher homework classes': () => HomeworkClasses(),
    'teacher classes': () => ClassesScreen(),
    'teacher timetable': () => TimetableScreen(),
    'teacher datesheet': () => DateSheetScreen(),
    'teacher calendar': () => CalendarScreen(),
    'student homework': () => const StdHomeworkScreen(),
    'student timetable': () => const StdTimetableScreen(),
    'student datesheet': () => const StdDateSheetScreen(),
  };

  for (final width in [320.0, 390.0, 768.0, 1200.0, 1440.0]) {
    for (final entry in screens.entries) {
      testWidgets('${entry.key} renders at $width', (tester) async {
        tester.view.physicalSize = Size(width, 1200);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(GetMaterialApp(home: entry.value()));
        await tester.pump(const Duration(seconds: 2));
        await tester.pump(const Duration(seconds: 2));
        expect(tester.takeException(), isNull,
            reason: '${entry.key} overflowed at $width');
      });
    }
  }

  const classes = [
    ClassInfo(id: 'c5', name: 'Class 5'),
    ClassInfo(id: 'c6', name: 'Class 6'),
  ];

  for (final width in [320.0, 1200.0]) {
    testWidgets('teaching dialogs render at $width', (tester) async {
      tester.view.physicalSize = Size(width, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      Future<void> open(Future<dynamic> Function(BuildContext) show) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: ElevatedButton(
                    onPressed: () => show(context),
                    child: const Text('Open'),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.text('Open'));
        await tester.pump(const Duration(milliseconds: 500));
        expect(tester.takeException(), isNull);
        await tester.tapAt(const Offset(5, 5));
        await tester.pump(const Duration(milliseconds: 500));
      }

      await open(
        (context) => showTimetableEntryDialog(context, classes: classes),
      );
      await open(
        (context) => showExamDialog(context, classes: classes),
      );
      await open(
        (context) => showEventDialog(context, classes: classes),
      );
      await open(
        (context) => showTimetableEntryDialog(
          context,
          classes: classes,
          initial: const TimetableEntry(
            id: 't1',
            classId: 'c5',
            className: 'Class 5',
            dayOfWeek: 2,
            periodNo: 3,
            startTime: '10:00',
            endTime: '10:45',
            subject: 'Mathematics',
            room: 'Room 12',
          ),
        ),
      );
    });
  }
}
