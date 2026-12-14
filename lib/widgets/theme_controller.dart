import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phintech/teachers_app/utils/AppColors/app_colors.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Dark Mode state: persisted across restarts, default light.
/// Drives both GetX themeMode and the brightness-aware
/// [AppColors] getters, so every screen follows the toggle.
class ThemeController extends GetxController {
  static const _key = 'phintech_dark_mode';

  final isDark = false.obs;

  static ThemeController get instance => Get.isRegistered<ThemeController>()
      ? Get.find<ThemeController>()
      : Get.put(ThemeController());

  /// Loads the saved choice before the first frame (no flash).
  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _apply(prefs.getBool(_key) ?? false, save: false);
    } catch (_) {
      _apply(false, save: false);
    }
  }

  Future<void> setDark(bool value) async {
    _apply(value, save: true);
  }

  void _apply(bool value, {required bool save}) {
    isDark.value = value;
    AppColors.dark = value;
    Get.changeThemeMode(value ? ThemeMode.dark : ThemeMode.light);
    if (save) {
      SharedPreferences.getInstance()
          .then((prefs) => prefs.setBool(_key, value))
          .catchError((_) => false);
    }
  }
}

/// Drawer/sidebar Dark Mode switch row, styled like the other
/// account tiles (tinted icon chip, label, switch on the right).
class DarkModeTile extends StatelessWidget {
  const DarkModeTile({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = ThemeController.instance;
    return Obx(
      () => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        child: Row(
          children: [
            Container(
              height: 38,
              width: 38,
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.10),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                controller.isDark.value
                    ? Icons.dark_mode_rounded
                    : Icons.light_mode_rounded,
                color: AppColors.primary,
                size: 19,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Dark Mode',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Switch(
              value: controller.isDark.value,
              activeThumbColor: AppColors.primary,
              onChanged: controller.setDark,
            ),
          ],
        ),
      ),
    );
  }
}
