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
      cardTheme: CardThemeData(
        color: dark ? const Color(0xFF16232F) : Colors.white,
        surfaceTintColor: Colors.transparent,
      ),
      dividerTheme: DividerThemeData(
        color: dark ? const Color(0xFF26364A) : const Color(0xFFE9EAF1),
      ),
      iconTheme: IconThemeData(
        color: dark ? const Color(0xFFE8EEF2) : const Color(0xFF171A2C),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: dark ? const Color(0xFF14222F) : const Color(0xFFF4F7FA),
        hintStyle: TextStyle(
          color: dark ? const Color(0xFF7E8FA0) : const Color(0xFF858A9A),
        ),
        labelStyle: TextStyle(
          color: dark ? const Color(0xFF9AA8B5) : const Color(0xFF858A9A),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(
            color: dark ? const Color(0xFF26364A) : const Color(0xFFE9EAF1),
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(
            color: dark ? const Color(0xFF26364A) : const Color(0xFFE9EAF1),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(
            color: dark ? const Color(0xFF1FA8B5) : const Color(0xFF0E7C86),
            width: 1.4,
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor:
            dark ? const Color(0xFF1A2A3A) : const Color(0xFFF1F4F8),
        side: BorderSide(
          color: dark ? const Color(0xFF26364A) : const Color(0xFFE9EAF1),
        ),
        labelStyle: TextStyle(
          color: dark ? const Color(0xFFE8EEF2) : const Color(0xFF171A2C),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor:
            dark ? const Color(0xFF1C2E3E) : const Color(0xFF102A43),
        contentTextStyle: const TextStyle(color: Colors.white),
        behavior: SnackBarBehavior.floating,
      ),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: dark ? const Color(0xFF16232F) : Colors.white,
        surfaceTintColor: Colors.transparent,
        headerBackgroundColor:
            dark ? const Color(0xFF0B6E7A) : const Color(0xFF0E7C86),
        headerForegroundColor: Colors.white,
      ),
      timePickerTheme: TimePickerThemeData(
        backgroundColor: dark ? const Color(0xFF16232F) : Colors.white,
        dialBackgroundColor:
            dark ? const Color(0xFF1A2A3A) : const Color(0xFFE6F2F3),
      ),
      dropdownMenuTheme: DropdownMenuThemeData(
        menuStyle: MenuStyle(
          backgroundColor: WidgetStatePropertyAll(
            dark ? const Color(0xFF16232F) : Colors.white,
          ),
          surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? Colors.white
              : (dark ? const Color(0xFF9AA8B5) : Colors.white),
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? (dark ? const Color(0xFF1FA8B5) : const Color(0xFF0E7C86))
              : (dark ? const Color(0xFF26364A) : const Color(0xFFD8DEE8)),
        ),
      ),
      // Accessibility: minimum 48px tap targets.
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(48, 48),
          tapTargetSize: MaterialTapTargetSize.padded,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 48),
          backgroundColor: const Color(0xFF0E7C86),
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(48, 48),
          backgroundColor: const Color(0xFF0E7C86),
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: dark ? const Color(0xFF1FA8B5) : const Color(0xFF0E7C86),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeController = ThemeController.instance;
    return ThemeBlendAnimator(
      child: Obx(
        () => GetMaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'School App',
          theme: _theme(Brightness.light),
          darkTheme: _theme(Brightness.dark),
          themeMode: themeController.isDark.value
              ? ThemeMode.dark
              : ThemeMode.light,
          // Subtle page transition everywhere.
          defaultTransition: Transition.fadeIn,
          transitionDuration: const Duration(milliseconds: 260),
          home: SplashView(),
        ),
      ),
    );
  }
}
