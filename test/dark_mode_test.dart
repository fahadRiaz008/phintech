import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:phintech/teachers_app/utils/AppColors/app_colors.dart';
import 'package:phintech/widgets/glass_polish.dart';
import 'package:phintech/widgets/people_list.dart';
import 'package:phintech/widgets/theme_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _sample() {
  return Scaffold(
    backgroundColor: AppColors.background,
    body: SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GlassSummaryBand(
            title: 'Teaching Staff',
            subtitle: 'Our teachers',
            icon: Icons.person_rounded,
            gradientColors: [AppColors.primary, AppColors.primaryDark],
            stats: const [
              GlassStat(
                icon: Icons.people_rounded,
                value: 12,
                label: 'Teachers',
              ),
            ],
          ),
          const SizedBox(height: 16),
          PersonTile(
            name: 'Ali Raza',
            meta: 'Class 5 • Roll 12',
            color: AppColors.fees,
            pillLabel: 'Paid',
          ),
          const SizedBox(height: 16),
          SoftCard(
            tint: AppColors.datesheet,
            child: Text(
              'Soft card text',
              style: TextStyle(color: AppColors.textPrimary),
            ),
          ),
          const SizedBox(height: 16),
          const DarkModeTile(),
        ],
      ),
    ),
  );
}

void main() {
  tearDown(() {
    AppColors.dark = false;
    Get.reset();
  });

  group('brightness-aware palette', () {
    test('light values are the deep palette', () {
      AppColors.dark = false;
      expect(AppColors.background, const Color(0xFFF7F8FC));
      expect(AppColors.white, Colors.white);
      expect(AppColors.primary, const Color(0xFF0E7C86));
      expect(AppColors.textPrimary, const Color(0xFF171A2C));
    });

    test('dark values are deep teal-navy, never pure black', () {
      AppColors.dark = true;
      expect(AppColors.background, const Color(0xFF0B1420));
      expect(AppColors.white, const Color(0xFF16232F));
      expect(AppColors.textPrimary, const Color(0xFFE8EEF2));
      expect(AppColors.primary, const Color(0xFF1FA8B5));
      expect(AppColors.background, isNot(Colors.black));
    });
  });

  group('renders in both themes', () {
    for (final dark in [false, true]) {
      for (final width in [390.0, 1200.0]) {
        testWidgets('${dark ? 'dark' : 'light'} at ${width}px', (tester) async {
          AppColors.dark = dark;
          tester.view.physicalSize = Size(width, 1200);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          await tester.pumpWidget(
            GetMaterialApp(
              theme: ThemeData(brightness: Brightness.light),
              darkTheme: ThemeData(brightness: Brightness.dark),
              themeMode: dark ? ThemeMode.dark : ThemeMode.light,
              home: _sample(),
            ),
          );
          await tester.pump(const Duration(milliseconds: 400));
          expect(find.text('Ali Raza'), findsOneWidget);
          expect(find.text('Dark Mode'), findsOneWidget);
          expect(tester.takeException(), isNull);
        });
      }
    }
  });

  test('toggle persists across restarts', () async {
    SharedPreferences.setMockInitialValues({});
    final controller = ThemeController();
    await controller.load();
    expect(controller.isDark.value, isFalse);
    await controller.setDark(true);
    expect(AppColors.dark, isTrue);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('phintech_dark_mode'), isTrue);

    final restored = ThemeController();
    await restored.load();
    expect(restored.isDark.value, isTrue);
  });
}
