import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:phintech/teachers_app/utils/AppColors/app_colors.dart';
import 'package:phintech/widgets/state_widgets.dart';

double _lum(Color c) {
  double f(double v) =>
      v <= 0.03928 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * f(c.r) + 0.7152 * f(c.g) + 0.0722 * f(c.b);
}

double _contrast(Color a, Color b) {
  final l1 = _lum(a), l2 = _lum(b);
  return (math.max(l1, l2) + 0.05) / (math.min(l1, l2) + 0.05);
}

void main() {
  test('semantic colours + spacing tokens exist', () {
    AppColors.dark = false;
    expect(AppColors.success, AppColors.fees);
    expect(AppColors.danger, AppColors.notification);
    expect(AppSpacing.md, 16);
    expect(AppRadius.md, 14);
  });

  test('WCAG AA contrast: text on background, white on teal', () {
    AppColors.dark = false;
    expect(_contrast(AppColors.textPrimary, AppColors.background),
        greaterThanOrEqualTo(4.5));
    expect(_contrast(AppColors.textSecondary, Colors.white),
        greaterThanOrEqualTo(4.5));
    expect(_contrast(Colors.white, AppColors.primaryDark),
        greaterThanOrEqualTo(4.5));
    AppColors.dark = true;
    expect(_contrast(AppColors.textPrimary, AppColors.background),
        greaterThanOrEqualTo(4.5));
    AppColors.dark = false;
  });

  testWidgets('skeleton + error retry + empty render, retry taps',
      (tester) async {
    var retries = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ListView(
            children: [
              const SkeletonList(tiles: 2),
              AppErrorState(onRetry: () => retries++),
            ],
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(ShimmerBox), findsWidgets);
    expect(find.text('Retry'), findsOneWidget);
    final size = tester.getSize(find.byType(FilledButton));
    expect(size.height, greaterThanOrEqualTo(48));
    await tester.tap(find.text('Retry'));
    expect(retries, 1);
  });

  testWidgets('states survive 2.0 text scale at 320px', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(2)),
          child: child!,
        ),
        home: Scaffold(body: AppErrorState(onRetry: () {})),
      ),
    );
    await tester.pump(const Duration(milliseconds: 600));
    expect(tester.takeException(), isNull);
  });
}
