import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phintech/login/splash_view.dart';
import 'package:phintech/students_app/Controllers/auth_controller.dart';

void main() {
   Get.put(AuthController());
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'School App',
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Poppins',
        scaffoldBackgroundColor: const Color(0xFFF6F7FB),
        colorScheme: ColorScheme.fromSeed(seedColor: const Color.fromARGB(255, 180, 177, 237)),
      ),
      home: SplashView(),
    );
  }
}
