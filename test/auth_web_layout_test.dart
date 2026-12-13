import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:phintech/login/login_view.dart';
import 'package:phintech/login/signup_view.dart';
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
  });

  testWidgets('login web short window scrolls without overflow',
      (tester) async {
    await pumpAt(tester, const Size(1280, 640), const LoginView());
  });

  testWidgets('signup web layout has no overflow', (tester) async {
    await pumpAt(tester, const Size(1440, 900), const SignupView());
  });

  testWidgets('login mobile layout unchanged, no overflow', (tester) async {
    await pumpAt(tester, const Size(390, 760), const LoginView());
    expect(find.text('Welcome Back!'), findsOneWidget);
  });
}
