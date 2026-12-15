// Student screens scroll entirely except the header: the summary
// band, search and list move together as one (Teachers pattern).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:phintech/admin_app/controllers/admin_controller.dart';
import 'package:phintech/admin_app/views/students/class_students_screen.dart';
import 'package:phintech/admin_app/views/students/manage_students_screen.dart';
import 'package:phintech/widgets/glass_polish.dart';

class _FakeAdminController extends AdminController {
  @override
  // ignore: must_call_super
  void onInit() {}

  @override
  Future<void> refreshLists() async {}
}

void main() {
  Future<void> pump(WidgetTester tester, Widget screen) async {
    Get.testMode = true;
    final c = _FakeAdminController();
    c.classes.assignAll(['Class 6', 'Class 7']);
    c.students.assignAll([
      for (var i = 1; i <= 30; i++)
        {
          'id': 's$i',
          'name': 'Student Number $i',
          'email': 'student$i@phintech.edu.pk',
          'roll': '$i',
          'className': 'Class 6',
          'admissionNo': 'ADM-2026-$i',
          'avatarUrl': '',
        },
    ]);
    Get.put<AdminController>(c);
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    addTearDown(Get.reset);
    await tester.pumpWidget(GetMaterialApp(home: screen));
    await tester.pump(const Duration(milliseconds: 700));
  }

  for (final entry in <String, Widget>{
    'admissions': const ManageStudentsScreen(),
    'class students': const ClassStudentsScreen(),
  }.entries) {
    testWidgets('${entry.key}: summary scrolls, header fixed', (tester) async {
      await pump(tester, entry.value);
      final band = find.byType(GlassSummaryBand);
      final header = find.byType(ModernInnerHeader);
      expect(band, findsOneWidget);
      expect(header, findsOneWidget);
      final bandTopBefore = tester.getTopLeft(band).dy;
      final headerTopBefore = tester.getTopLeft(header).dy;

      await tester.drag(
        find.byType(SingleChildScrollView).first,
        const Offset(0, -420),
      );
      await tester.pump(const Duration(milliseconds: 700));

      // Summary card moved up with the scroll; header did not move.
      expect(tester.getTopLeft(band).dy, lessThan(bandTopBefore - 100));
      expect(tester.getTopLeft(header).dy, headerTopBefore);
      expect(tester.takeException(), isNull);
    });
  }
}
