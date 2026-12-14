import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:phintech/login/splash_view.dart';
import 'package:phintech/students_app/Controllers/auth_controller.dart';
import 'package:phintech/widgets/theme_controller.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Saved Dark Mode choice first, so the first frame already
  // renders in the right brightness (no flash).
  final themeController = Get.put(ThemeController());
  await themeController.load();

  await Supabase.initialize(
    url: 'https://omxpwvtmyklvowgvimbz.supabase.co',
    publishableKey: 'sb_publishable_CG8IbGzNa8BSbKiYPy16lQ_gCW79k5Q',
  );

  // Preload the calligraphy fonts so the daily hadith renders
  // correctly from the very first frame (no fallback-font flash
  // or layout jump while Amiri/Nastaliq download).
  await GoogleFonts.pendingFonts([
    GoogleFonts.amiri(fontWeight: FontWeight.w700),
    GoogleFonts.notoNastaliqUrdu(),
    GoogleFonts.poppins(),
  ]);

  Get.put(AuthController());

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  ThemeData _theme(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: GoogleFonts.poppins().fontFamily,
      scaffoldBackgroundColor: dark
          ? const Color(0xFF0B1420)
          : const Color(0xFFF7F8FC),
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF0E7C86),
        brightness: brightness,
        surface: dark ? const Color(0xFF16232F) : Colors.white,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: dark ? const Color(0xFF16232F) : Colors.white,
        surfaceTintColor: Colors.transparent,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: dark ? const Color(0xFF16232F) : Colors.white,
        surfaceTintColor: Colors.transparent,
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: dark ? const Color(0xFF16232F) : Colors.white,
        surfaceTintColor: Colors.transparent,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeController = ThemeController.instance;
    return Obx(
      () => GetMaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'School App',
        theme: _theme(Brightness.light),
        darkTheme: _theme(Brightness.dark),
        themeMode: themeController.isDark.value
            ? ThemeMode.dark
            : ThemeMode.light,
        home: SplashView(),
      ),
    );
  }
}
