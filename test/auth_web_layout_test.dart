import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:phintech/login/login_view.dart';
import 'package:phintech/students_app/Controllers/auth_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> pumpAt(WidgetTester tester, Size size, Widget page) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    Get.put(AuthController());
    await tester.pumpWidget(GetMaterialApp(home: page));
    await tester.pump(const Duration(milliseconds: 900));
    expect(tester.takeException(), isNull);
  }

  testWidgets('login web layout has no overflow', (tester) async {
    await pumpAt(tester, const Size(1440, 900), const LoginView());
    expect(find.text('Welcome Back!'), findsOneWidget);
    // Public signup is gone: no Sign Up link anywhere.
    expect(find.text('Sign Up'), findsNothing);
  });

  testWidgets('login web short window scrolls without overflow',
      (tester) async {
    await pumpAt(tester, const Size(1280, 640), const LoginView());
  });

  testWidgets('login mobile layout unchanged, no overflow', (tester) async {
    await pumpAt(tester, const Size(390, 760), const LoginView());
    expect(find.text('Welcome Back!'), findsOneWidget);
  });

  for (final size in [const Size(390, 700), const Size(390, 640), const Size(320, 640)]) {
    testWidgets('login mobile $size no overflow, admin note kept',
        (tester) async {
      await pumpAt(tester, size, const LoginView());
      expect(find.textContaining('Accounts are created by the school admin'),
          findsOneWidget);
      expect(find.text('Sign Up'), findsNothing);
    });
  }

  for (final size in [const Size(1440, 900), const Size(1280, 640)]) {
    testWidgets('web login form has nothing stray at $size', (tester) async {
      await pumpAt(tester, size, const LoginView());
      // Exactly email + password fields, one login button, admin note.
      expect(find.byType(TextField), findsNWidgets(2));
      expect(find.textContaining('Login'), findsWidgets);
      expect(
          find.textContaining('Accounts are created by the school admin'),
          findsOneWidget);
      // Password field sits directly above the button: only the
      // 14px spacing between them, no stray strip/field.
      final passwordRect = tester.getRect(find.byType(TextField).last);
      final buttonRect =
          tester.getRect(find.textContaining('Login').last);
      expect(buttonRect.top - passwordRect.bottom, lessThan(60));
      expect(buttonRect.top, greaterThan(passwordRect.bottom));
    });
  }
}
