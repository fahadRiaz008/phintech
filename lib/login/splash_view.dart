import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'login_view.dart';

class SplashView extends StatefulWidget {
  const SplashView({super.key});

  static const purple = Color(0xFF4B20A8);
  static const violet = Color(0xFF7040E8);

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView> {
  @override
  void initState() {
    super.initState();

    // Runs only once, when the splash screen is first created.
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        Get.offAll(() => const LoginView());
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    const purple = SplashView.purple;
    const violet = SplashView.violet;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF321078),
              purple,
              violet,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Stack(
          children: [
            // Background circles
            Positioned(
              top: -100,
              right: -80,
              child: _circle(
                260,
                Colors.white.withAlpha(18),
              ),
            ),
            Positioned(
              bottom: -100,
              left: -80,
              child: _circle(
                240,
                Colors.white.withAlpha(15),
              ),
            ),

            Center(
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
                          const Icon(
                        Icons.school_rounded,
                        size: 60,
                        color: purple,
                      ),
                    ),
                  ),

                  const SizedBox(height: 28),

                  const Text(
                    'PHINTECH',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 29,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 3,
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

                  Text(
                    'Learn • Grow • Succeed',
                    style: TextStyle(
                      color: Colors.white.withAlpha(220),
                      fontSize: 13,
                      letterSpacing: 1,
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

            // Bottom branding
            Positioned(
              bottom: 28,
              left: 0,
              right: 0,
              child: Text(
                'Empowering Young Minds',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white.withAlpha(180),
                  fontSize: 11,
                  letterSpacing: .8,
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
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
    );
  }
}