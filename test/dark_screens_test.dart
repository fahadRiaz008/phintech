import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:phintech/teachers_app/utils/AppColors/app_colors.dart';
import 'package:phintech/widgets/glass_polish.dart';
import 'package:phintech/widgets/people_list.dart';

Widget _darkSample() {
  return MaterialApp(
    theme: ThemeData(brightness: Brightness.dark),
    home: Scaffold(
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ModernDashboardHeader(
              greeting: 'Good Evening',
              name: Text(
                'Admin',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              roleLabel: 'ADMIN',
              roleIcon: Icons.admin_panel_settings_rounded,
              showMenu: true,
              onNotifications: () {},
            ),
            const SizedBox(height: 16),
            PeopleSearchField(
              controller: TextEditingController(),
              hintText: 'Search teachers...',
              query: '',
              onChanged: (_) {},
              resultText: 'Showing 3 of 3 teachers',
            ),
            const SizedBox(height: 12),
            PersonTile(
              name: 'Ali Raza',
              meta: 'Class 5 • Roll 12',
              color: AppColors.fees,
              pillLabel: 'Paid',
            ),
            const SizedBox(height: 12),
            GlassSummaryBand(
              title: 'Attendance',
              subtitle: 'Today',
              icon: Icons.fact_check_rounded,
              gradientColors: [AppColors.attendance, AppColors.primary],
              stats: const [
                GlassStat(
                  icon: Icons.people_rounded,
                  value: 95,
                  label: 'Students',
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

void main() {
  tearDown(() {
    AppColors.dark = false;
    Get.reset();
  });

  test('dark palette surfaces are dark, text is light', () {
    AppColors.dark = true;
    expect(AppColors.background.computeLuminance(), lessThan(0.05));
    expect(AppColors.white.computeLuminance(), lessThan(0.1));
    expect(AppColors.surfaceRaised.computeLuminance(), lessThan(0.15));
    expect(AppColors.inputFill.computeLuminance(), lessThan(0.1));
    expect(AppColors.textPrimary.computeLuminance(), greaterThan(0.5));
    expect(AppColors.primary.computeLuminance(),
        greaterThan(const Color(0xFF0E7C86).computeLuminance()));
  });

  for (final width in [390.0, 1200.0]) {
    testWidgets('dark dashboard pieces render at $width', (tester) async {
      AppColors.dark = true;
      tester.view.physicalSize = Size(width, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(_darkSample());
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('Admin'), findsOneWidget);
      expect(find.text('Ali Raza'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('light dashboard pieces render at $width', (tester) async {
      AppColors.dark = false;
      tester.view.physicalSize = Size(width, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(_darkSample());
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('Admin'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
