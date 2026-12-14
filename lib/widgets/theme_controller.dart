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
    // A user toggle animates: flip the logical flag now and let
    // ThemeBlendAnimator melt AppColors.blend across. Startup
    // load snaps so the first frame is already correct.
    if (save) {
      AppColors.beginTransition(value);
    } else {
      AppColors.dark = value;
    }
    isDark.value = value;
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
              onChanged: controller.setDark,
            ),
          ],
        ),
      ),
    );
  }
}

/// Wraps the whole app and animates a Dark Mode toggle as one
/// smooth melt across EVERYTHING on screen and in the
/// navigation stack.
///
/// Why this exists: screens read colours from the static
/// [AppColors] getters, not Theme.of(context), so flipping
/// ThemeMode alone only re-themed newly pushed screens — the
/// dashboard behind the drawer stayed light until re-tapped
/// (Fahad's report, 2026-12-14). Here, each animation tick
/// updates [AppColors.blend] (every colour lerps) and marks
/// the entire element tree dirty, so all existing routes,
/// the drawer and dialogs rebuild with the blended colours
/// in the same frame. Element/State objects are retained, so
/// the navigation stack and screen state are preserved.
class ThemeBlendAnimator extends StatefulWidget {
  const ThemeBlendAnimator({super.key, required this.child});

  final Widget child;

  @override
  State<ThemeBlendAnimator> createState() => _ThemeBlendAnimatorState();
}

class _ThemeBlendAnimatorState extends State<ThemeBlendAnimator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim;
  Worker? _worker;

  @override
  void initState() {
    super.initState();
    final controller = ThemeController.instance;
    _anim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 380),
      value: controller.isDark.value ? 1 : 0,
    );
    AppColors.blend = _anim.value;
    _anim.addListener(_onTick);
    _worker = ever<bool>(controller.isDark, (dark) {
      _anim.animateTo(dark ? 1 : 0, curve: Curves.easeInOut);
      // Rebuild once immediately so brightness-flag logic
      // (band shading, aurora strength) flips with the melt.
      _rebuildWholeTree();
    });
  }

  void _onTick() {
    AppColors.blend = _anim.value;
    _rebuildWholeTree();
  }

  void _rebuildWholeTree() {
    if (!mounted) return;
    void visit(Element element) {
      element.markNeedsBuild();
      element.visitChildren(visit);
    }

    context.visitChildElements(visit);
  }

  @override
  void dispose() {
    _worker?.dispose();
    _anim.removeListener(_onTick);
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
