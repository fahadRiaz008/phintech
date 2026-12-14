import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:phintech/login/splash_view.dart';
import 'package:phintech/students_app/Controllers/auth_controller.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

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

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'School App',
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: GoogleFonts.poppins().fontFamily,
        scaffoldBackgroundColor: const Color(0xFFF7F8FC),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0E7C86),
        ),
      ),
      home: SplashView(),
    );
  }
}
