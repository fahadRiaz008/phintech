import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phintech/students_app/Controllers/auth_controller.dart';
import 'package:phintech/widgets/theme_controller.dart';
import 'package:phintech/teachers_app/utils/AppColors/app_colors.dart';

import 'account_drawer.dart';
import 'animated_widgets.dart';

// Width at which the app switches from the mobile layout to the
// web layout (sidebar navigation, wide grids, two-panel auth).
const double kWebBreakpoint = 1024;

bool isWebWidth(BuildContext context) =>
    MediaQuery.of(context).size.width >= kWebBreakpoint;

// ---------------------------------------------------------------------------
// WebSidebar — fixed left navigation panel shown on wide (web)
// screens instead of the drawer. Same items and actions as the
// account drawer: the dashboard's own screens, then My Profile,
// Profile Photo, Change Password, About and Logout.
// ---------------------------------------------------------------------------
class WebSidebar extends StatelessWidget {
  final String roleLabel;
  final List<AccountDrawerItem> navItems;

  const WebSidebar({
    super.key,
    required this.roleLabel,
    this.navItems = const [],
  });

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();
    final displayName = auth.userName.isEmpty ? roleLabel : auth.userName;
    final initial = displayName.isNotEmpty
        ? displayName.trim()[0].toUpperCase()
        : '?';

    return Container(
      width: 272,
      decoration: BoxDecoration(
        color: AppColors.white,
        border: Border(right: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Branding
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 16),
            child: Row(
              children: [
                Container(
                  height: 46,
                  width: 46,
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: AppColors.primary.withOpacity(0.18),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withOpacity(0.12),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.asset(
                      'assets/images/phintech_logo.jpeg',
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Icon(
                        Icons.school_rounded,
                        color: AppColors.primary,
                        size: 24,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                // Scales down at large system fonts instead of
                // overflowing the fixed-width sidebar.
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'PHINTECH',
                          maxLines: 1,
                          softWrap: false,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.0,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          'SCHOOL LMS',
                          maxLines: 1,
                          softWrap: false,
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 2.2,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: AppColors.border),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
              children: [
                if (navItems.isNotEmpty) ...[
                  _sectionLabel('NAVIGATION'),
                  ...navItems.map(
                    (item) => _tile(
                      icon: item.icon,
                      label: item.label,
                      color: item.color,
                      onTap: item.onTap,
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
                _sectionLabel('ACCOUNT'),
                _tile(
                  icon: Icons.person_rounded,
                  label: 'My Profile',
                  color: AppColors.classes,
                  onTap: auth.showProfileDialog,
                ),
                _tile(
                  icon: Icons.camera_alt_rounded,
                  label: 'Profile Photo',
                  color: AppColors.timetable,
                  onTap: auth.pickAndUploadAvatar,
                ),
                _tile(
                  icon: Icons.lock_rounded,
                  label: 'Change Password',
                  color: AppColors.homework,
                  onTap: auth.showChangePasswordDialog,
                ),
                const SizedBox(height: 8),
                _sectionLabel('GENERAL'),
                const DarkModeTile(),
                _tile(
                  icon: Icons.info_rounded,
                  label: 'About Phintech',
                  color: AppColors.calendar,
                  onTap: auth.showAboutDialog,
                ),
              ],
            ),
          ),
          Divider(height: 1, color: AppColors.border),
          // Signed-in user + logout
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 12, 14),
            child: Row(
              children: [
                Obx(
                  () => CircleAvatar(
                    radius: 19,
                    backgroundColor: AppColors.primary.withOpacity(0.12),
                    backgroundImage: auth.avatarUrl.value.isNotEmpty
                        ? NetworkImage(auth.avatarUrl.value)
                        : null,
                    child: auth.avatarUrl.value.isNotEmpty
                        ? null
                        : Text(
                            initial,
                            style: TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        displayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        roleLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 11.5,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: auth.showLogoutDialog,
                  icon: Icon(
                    Icons.logout_rounded,
                    color: AppColors.notification,
                    size: 20,
                  ),
                  tooltip: 'Logout',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionLabel(String text) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 6, 10, 8),
      child: Text(
        text,
        style: TextStyle(
          color: AppColors.textSecondary,
          fontSize: 10.5,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.4,
        ),
      ),
    );
  }

  Widget _tile({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        child: Row(
          children: [
            Container(
              height: 36,
              width: 36,
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(icon, color: color, size: 19),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: AppColors.textSecondary,
              size: 17,
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// AuthWebShell — on wide (web) screens the login/signup form is
// presented as a proper two-panel web card: a gradient branding
// panel on the left and the existing form on the right. On phones
// the child is returned unchanged.
// ---------------------------------------------------------------------------
class AuthWebShell extends StatelessWidget {
  final Widget child;

  const AuthWebShell({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    if (mq.size.width < kWebBreakpoint) return child;

    // Never taller than the window: on a short web window the
    // card shrinks to fit (both panels scroll inside) instead
    // of being clipped at the top/bottom. Normal heights keep
    // the original 560–700 sizing.
    final availableHeight = mq.size.height - 32;
    var cardHeight = (mq.size.height - 64).clamp(560.0, 700.0);
    if (cardHeight > availableHeight) {
      cardHeight = availableHeight.clamp(320.0, 700.0);
    }

    // The whole card rises and settles in when the page opens.
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeOutCubic,
      builder: (context, t, card) {
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, 28 * (1 - t)),
            child: Transform.scale(scale: 0.985 + 0.015 * t, child: card),
          ),
        );
      },
      child: Center(
        child: Container(
          width: 980,
          height: cardHeight,
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(30),
            border: AppColors.dark ? Border.all(color: AppColors.border) : null,
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withOpacity(0.20),
                blurRadius: 48,
                offset: const Offset(0, 22),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: _brandingPanel()),
              // Form side: clean white, content centred both ways
              // with even padding — no nested cards, no dead space
              // stuck at the top or bottom.
              SizedBox(
                width: 500,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    return SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: constraints.maxHeight,
                        ),
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(48, 36, 48, 36),
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 404),
                              child: child,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _brandingPanel() {
    return Container(
      decoration: BoxDecoration(gradient: AppColors.welcomeGradient),
      child: Stack(
        children: [
          // Soft circles drifting gently behind the text
          Positioned(
            top: -70,
            right: -50,
            child: GentleFloat(child: _circle(210, 0.10)),
          ),
          Positioned(
            bottom: -90,
            left: -40,
            child: GentleFloat(child: _circle(240, 0.08)),
          ),
          Positioned(
            top: 210,
            left: -60,
            child: GentleFloat(child: _circle(130, 0.07)),
          ),
          // Scrolls only when the card is too short for the
          // branding column; at normal heights the ConstrainedBox
          // + IntrinsicHeight keep the Spacer layout identical.
          LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Padding(
                    padding: const EdgeInsets.all(40),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        FadeSlideIn(
                          delay: const Duration(milliseconds: 150),
                          child: GentleFloat(
                            child: Container(
                              height: 78,
                              width: 78,
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                // Logo tile stays white in both modes.
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(22),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.18),
                                    blurRadius: 18,
                                    offset: const Offset(0, 8),
                                  ),
                                ],
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(16),
                                child: Image.asset(
                                  'assets/images/phintech_logo.jpeg',
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) =>
                                      Icon(
                                        Icons.school_rounded,
                                        color: AppColors.primary,
                                        size: 38,
                                      ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        FadeSlideIn(
                          delay: Duration(milliseconds: 260),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'PHINTECH',
                              maxLines: 1,
                              softWrap: false,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 32,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1.4,
                              ),
                            ),
                          ),
                        ),
                        const FadeSlideIn(
                          delay: Duration(milliseconds: 340),
                          child: Text(
                            'SCHOOL LMS',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 3.0,
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        FadeSlideIn(
                          delay: Duration(milliseconds: 430),
                          child: Text(
                            'Manage your whole school from one place — teachers, students, classes, homework, timetable and fees.',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              height: 1.55,
                            ),
                          ),
                        ),
                        const Spacer(),
                        FadeSlideIn(
                          delay: const Duration(milliseconds: 560),
                          child: _featureRow(
                            Icons.groups_rounded,
                            'Teachers, Students & Classes',
                          ),
                        ),
                        FadeSlideIn(
                          delay: const Duration(milliseconds: 660),
                          child: _featureRow(
                            Icons.assignment_rounded,
                            'Homework, Timetable & DateSheet',
                          ),
                        ),
                        FadeSlideIn(
                          delay: const Duration(milliseconds: 760),
                          child: _featureRow(
                            Icons.event_rounded,
                            'Events, Exams & Notifications',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _circle(double size, double opacity) {
    return Container(
      height: size,
      width: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withOpacity(opacity),
      ),
    );
  }

  Widget _featureRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Row(
        children: [
          Container(
            height: 34,
            width: 34,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.16),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, color: Colors.white, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
