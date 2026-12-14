import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:phintech/teachers_app/utils/AppColors/app_colors.dart';
import 'package:phintech/widgets/theme_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _lightBg = Color(0xFFF7F8FC);
const _darkBg = Color(0xFF0B1420);

class _Dashboard extends StatelessWidget {
  const _Dashboard();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: const Key('dashboard'),
      backgroundColor: AppColors.background,
      drawer: Drawer(
        backgroundColor: AppColors.white,
        child: const DarkModeTile(),
      ),
      body: Center(
        child: ElevatedButton(
          onPressed: () => Get.to(() => const _Fees()),
          child: const Text('Open Fees'),
        ),
      ),
    );
  }
}

class _Fees extends StatelessWidget {
  const _Fees();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: const Key('fees'),
      backgroundColor: AppColors.background,
      body: Text(
        'Fees',
        style: TextStyle(color: AppColors.textPrimary),
      ),
    );
  }
}

Color _bgOf(WidgetTester tester, String key) =>
    tester.widget<Scaffold>(find.byKey(Key(key))).backgroundColor!;

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    AppColors.dark = false;
    Get.put(ThemeController());
  });

  tearDown(() {
    AppColors.dark = false;
    Get.reset();
  });

  Future<void> pumpApp(WidgetTester tester) async {
    final controller = ThemeController.instance;
    await tester.pumpWidget(
      ThemeBlendAnimator(
        child: Obx(
          () => GetMaterialApp(
            theme: ThemeData(brightness: Brightness.light),
            darkTheme: ThemeData(brightness: Brightness.dark),
            themeMode:
                controller.isDark.value ? ThemeMode.dark : ThemeMode.light,
            home: const _Dashboard(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets(
    'toggle deep in the stack melts the whole app at once, '
    'animated, and the route underneath is already dark',
    (tester) async {
      await pumpApp(tester);
      expect(_bgOf(tester, 'dashboard'), _lightBg);

      // Go deep: dashboard -> fees.
      await tester.tap(find.text('Open Fees'));
      await tester.pumpAndSettle();
      expect(_bgOf(tester, 'fees'), _lightBg);

      // Toggle dark while sitting on the pushed route.
      ThemeController.instance.setDark(true);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 120));

      // Mid-animation: neither light nor dark — it is melting,
      // not hard-cutting.
      final mid = _bgOf(tester, 'fees');
      expect(mid, isNot(_lightBg));
      expect(mid, isNot(_darkBg));
      expect(AppColors.blend, greaterThan(0));
      expect(AppColors.blend, lessThan(1));

      await tester.pumpAndSettle();
      expect(_bgOf(tester, 'fees'), _darkBg);
      expect(AppColors.blend, 1);

      // Pop back: the dashboard underneath must ALREADY be dark
      // without re-tapping anything (Fahad's bug), and the
      // navigation stack survived the toggle.
      Get.back();
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('dashboard')), findsOneWidget);
      expect(_bgOf(tester, 'dashboard'), _darkBg);

      // Toggle back to light from the drawer switch itself.
      tester.state<ScaffoldState>(find.byKey(const Key('dashboard')))
          .openDrawer();
      await tester.pumpAndSettle();
      await tester.tap(find.byType(Switch));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 120));
      final midBack = _bgOf(tester, 'dashboard');
      expect(midBack, isNot(_darkBg));
      expect(midBack, isNot(_lightBg));
      await tester.pumpAndSettle();
      expect(_bgOf(tester, 'dashboard'), _lightBg);
      expect(AppColors.blend, 0);
    },
  );

  test('colour getters lerp with blend', () {
    AppColors.dark = false;
    AppColors.blend = 0.5;
    expect(AppColors.background, Color.lerp(_lightBg, _darkBg, 0.5));
    AppColors.blend = 0;
    expect(AppColors.background, _lightBg);
  });
}
