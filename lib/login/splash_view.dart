import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phintech/students_app/Controllers/auth_controller.dart';
import 'package:phintech/teachers_app/utils/AppColors/app_colors.dart';

import 'package:phintech/widgets/install_prompt.dart';

import 'login_view.dart';

class SplashView extends StatefulWidget {
  const SplashView({super.key});

  static Color get teal => AppColors.primary;
  static const tealLight = Color(0xFF0B6E7A); // lighter teal gradient partner

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView> {
  @override
  void initState() {
    super.initState();

    // PWA install option: splash screen only, mobile width
    // (enforced on the web side). Hidden again on dispose, so it
    // never shows on login or any dashboard.
    setInstallPromptAllowed(true);

    // Runs only once, when the splash screen is first created.
    // If a Supabase session already exists, go straight to that
    // user's dashboard; otherwise show the login screen.
    Future.delayed(const Duration(seconds: 3), () async {
      // If the install button is showing, give the user a few
      // extra seconds to tap it; if they do, wait until they have
      // answered the browser install dialog. Ignoring it simply
      // continues after the extra wait.
      if (isInstallPromptVisible()) {
        await Future.delayed(const Duration(seconds: 4));
      }
      while (isInstallPromptBusy()) {
        await Future.delayed(const Duration(milliseconds: 300));
      }
      var restored = false;
      try {
        restored = await Get.find<AuthController>().restoreSession();
      } catch (_) {
        restored = false;
      }
      if (mounted && !restored) {
        Get.offAll(() => const LoginView());
      }
    });
  }

  @override
  void dispose() {
    setInstallPromptAllowed(false);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final teal = SplashView.teal;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(gradient: AppColors.welcomeGradient),
        child: Stack(
          children: [
            // Background circles
            Positioned(
              top: -100,
              right: -80,
              child: _circle(260, Colors.white.withAlpha(18)),
            ),
            Positioned(
              bottom: -100,
              left: -80,
              child: _circle(240, Colors.white.withAlpha(15)),
            ),

            Center(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Logo
                    Container(
                      height: 125,
                      width: 125,
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(36),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withAlpha(45),
                            blurRadius: 30,
                            offset: const Offset(0, 12),
                          ),
                        ],
                      ),
                      child: Image.asset(
                        'assets/images/phintech_logo.jpeg',
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) =>
                            Icon(Icons.school_rounded, size: 60, color: teal),
                      ),
                    ),

                    const SizedBox(height: 28),

                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 24),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          'PHINTECH',
                          maxLines: 1,
                          softWrap: false,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 29,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 3,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 5),

                    const Text(
                      'S C H O O L',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 4,
                      ),
                    ),

                    const SizedBox(height: 18),

                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          'Learn • Grow • Succeed',
                          maxLines: 1,
                          softWrap: false,
                          style: TextStyle(
                            color: Colors.white.withAlpha(220),
                            fontSize: 13,
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 35),

                    // Small loading indicator
                    SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          Colors.white.withAlpha(210),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Bottom branding
            Positioned(
              bottom: 28,
              left: 0,
              right: 0,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'Empowering Young Minds',
                    maxLines: 1,
                    softWrap: false,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white.withAlpha(180),
                      fontSize: 11,
                      letterSpacing: .8,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _circle(double size, Color color) {
    return Container(
      height: size,
      width: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}
