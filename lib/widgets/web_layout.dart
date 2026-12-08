import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phintech/students_app/Controllers/auth_controller.dart';
import 'package:phintech/teachers_app/utils/AppColors/app_colors.dart';

import 'account_drawer.dart';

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
      decoration: const BoxDecoration(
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
                      errorBuilder: (context, error, stackTrace) =>
                          const Icon(
                        Icons.school_rounded,
                        color: AppColors.primary,
                        size: 24,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'PHINTECH',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.0,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      'SCHOOL LMS',
                      style: TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 2.2,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.border),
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
                _tile(
                  icon: Icons.info_rounded,
                  label: 'About Phintech',
                  color: AppColors.calendar,
                  onTap: auth.showAboutDialog,
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.border),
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
                            style: const TextStyle(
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
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        roleLabel,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 11.5,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: auth.showLogoutDialog,
                  icon: const Icon(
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
        style: const TextStyle(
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
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const Icon(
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

    final cardHeight = (mq.size.height - 48).clamp(640.0, 780.0);

    return Center(
      child: Container(
        width: 940,
        height: cardHeight,
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withOpacity(0.18),
              blurRadius: 40,
              offset: const Offset(0, 18),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Row(
          children: [
            Expanded(child: _brandingPanel()),
            Container(
              width: 470,
              color: AppColors.background,
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: cardHeight),
                  child: IntrinsicHeight(child: child),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _brandingPanel() {
    return Container(
      decoration: const BoxDecoration(gradient: AppColors.welcomeGradient),
      child: Stack(
        children: [
          Positioned(
            top: -70,
            right: -50,
            child: Container(
              height: 210,
              width: 210,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.10),
              ),
            ),
          ),
          Positioned(
            bottom: -90,
            left: -40,
            child: Container(
              height: 240,
              width: 240,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.08),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(36),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 74,
                  width: 74,
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.18),
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Image.asset(
                      'assets/images/phintech_logo.jpeg',
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          const Icon(
                        Icons.school_rounded,
                        color: AppColors.primary,
                        size: 36,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                const Text(
                  'PHINTECH',
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 30,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.4,
                  ),
                ),
                const Text(
                  'SCHOOL LMS',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 3.0,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Apne school ko ek hi jaga se manage karen — teachers, students, classes, homework, timetable aur fees.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    height: 1.5,
                  ),
                ),
                const Spacer(),
                _featureRow(Icons.groups_rounded, 'Teachers, Students & Classes'),
                _featureRow(Icons.assignment_rounded, 'Homework, Timetable & DateSheet'),
                _featureRow(Icons.event_rounded, 'Events, Exams & Notifications'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _featureRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Row(
        children: [
          Container(
            height: 32,
            width: 32,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.16),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: AppColors.white, size: 17),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: AppColors.white,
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
