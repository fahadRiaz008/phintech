import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:phintech/admin_app/controllers/admin_controller.dart';
import 'package:phintech/admin_app/views/fees/manage_fees_screen.dart';
import 'package:phintech/students_app/views/std_fee_screen.dart';
import 'package:phintech/teachers_app/utils/AppColors/app_colors.dart';
import 'package:phintech/widgets/glass_polish.dart';

class _FakeAdminController extends AdminController {
  @override
  // ignore: must_call_super
  void onInit() {}

  @override
  Future<void> refreshLists() async {}

  @override
  Future<void> loadFeeVouchers() async {}

  @override
  Future<void> loadFeeStructures() async {}
}

Map<String, dynamic> _voucher(
  String name,
  String className,
  String roll,
  String status,
  String voucherNo,
) => {
  'id': voucherNo,
  'studentName': name,
  'className': className,
  'roll': roll,
  'avatarUrl': '',
  'status': status,
  'total': 5300,
  'tuition': 4500,
  'exam': 500,
  'lab': 300,
  'discount': 0,
  'month': 'December 2026',
  'voucherNo': voucherNo,
  'dueDate': '2026-12-10',
};

Future<void> _pumpFees(WidgetTester tester, double width) async {
  tester.view.physicalSize = Size(width, 2600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final controller = _FakeAdminController();
  controller.feesTableReady.value = true;
  controller.feeVouchers.assignAll([
    _voucher('Ali Raza', 'Class 5', '12', 'unpaid', 'VCH-2026-DEC-C5-R12'),
    _voucher('Fatima Noor', 'Class 6', '3', 'paid', 'VCH-2026-DEC-C6-R3'),
    _voucher('Bilal Ahmed', 'Class 5', '7', 'overdue', 'VCH-2026-DEC-C5-R7'),
  ]);
  Get.put<AdminController>(controller);
  addTearDown(Get.reset);
  await tester.pumpWidget(const GetMaterialApp(home: ManageFeesScreen()));
  await tester.pump(const Duration(milliseconds: 600));
}

void main() {
  group('deep colour palette (no light pink/purple shades)', () {
    test('feature colours are deep navy/royal/emerald/burgundy', () {
      expect(AppColors.classes, const Color(0xFF2F3E5C));
      expect(AppColors.homework, const Color(0xFF047857));
      expect(AppColors.calendar, const Color(0xFF0369A1));
      expect(AppColors.timetable, const Color(0xFF1D4ED8));
      expect(AppColors.datesheet, const Color(0xFF9F1239));
      expect(AppColors.fees, const Color(0xFF15803D));
      expect(AppColors.attendance, const Color(0xFF1E40AF));
      expect(AppColors.attendanceDeep, const Color(0xFF172554));
      expect(AppColors.results, const Color(0xFF881337));
      expect(AppColors.unpaid, const Color(0xFF9F1239));
      expect(AppColors.leave, const Color(0xFF1D4ED8));
      expect(AppColors.draft, const Color(0xFF475569));
      expect(AppColors.attendanceGradient.colors, const [
        Color(0xFF172554),
        Color(0xFF1D4ED8),
        Color(0xFF0E7C86),
      ]);
    });

    test('old pink/purple/light hexes are gone from the palette', () {
      const banned = [
        Color(0xFF8B5CF6),
        Color(0xFF7C5CFC),
        Color(0xFF6D28D9),
        Color(0xFF9D4EDD),
        Color(0xFFDB2777),
        Color(0xFFE76F9A),
        Color(0xFFD94F82),
      ];
      final palette = [
        AppColors.primary,
        AppColors.classes,
        AppColors.homework,
        AppColors.calendar,
        AppColors.timetable,
        AppColors.datesheet,
        AppColors.fees,
        AppColors.attendance,
        AppColors.results,
        AppColors.unpaid,
        AppColors.leave,
        AppColors.draft,
        SubjectColors.of('chemistry'),
        SubjectColors.of('art'),
        SubjectColors.of('physics'),
        SubjectColors.of('urdu'),
        SubjectColors.of('computer'),
        SubjectColors.of('social studies'),
      ];
      for (final color in palette) {
        expect(banned, isNot(contains(color)));
      }
    });
  });

  group('Admin Fees compact tiles + search', () {
    for (final width in [320.0, 390.0, 1200.0]) {
      testWidgets('renders tiles without overflow at ${width}px', (
        tester,
      ) async {
        await _pumpFees(tester, width);
        expect(find.text('Ali Raza'), findsOneWidget);
        expect(find.text('Fatima Noor'), findsOneWidget);
        expect(find.text('Mark Paid'), findsNWidgets(2));
        expect(find.text('Unpaid'), findsWidgets);
        expect(
          find.text('Search by student, class or voucher no...'),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('search filters by name and voucher number', (tester) async {
      await _pumpFees(tester, 390);
      await tester.enterText(find.byType(TextField).first, 'fatima');
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Fatima Noor'), findsOneWidget);
      expect(find.text('Ali Raza'), findsNothing);
      expect(find.text('Showing 1 of 3 vouchers'), findsOneWidget);

      await tester.enterText(find.byType(TextField).first, 'C5-R7');
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Bilal Ahmed'), findsOneWidget);
      expect(find.text('Fatima Noor'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });

  group('Student Fees compact', () {
    for (final width in [320.0, 390.0, 1200.0]) {
      testWidgets('renders with Download Bill at ${width}px', (tester) async {
        tester.view.physicalSize = Size(width, 1600);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        addTearDown(Get.reset);
        await tester.pumpWidget(const GetMaterialApp(home: StdFeeScreen()));
        await tester.pump(const Duration(milliseconds: 600));
        expect(find.text('Download Bill (PDF)'), findsOneWidget);
        expect(find.text('Payment History'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  });
}
