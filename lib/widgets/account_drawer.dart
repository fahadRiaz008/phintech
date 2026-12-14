import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phintech/students_app/Controllers/auth_controller.dart';
import 'package:phintech/widgets/theme_controller.dart';
import 'package:phintech/teachers_app/utils/AppColors/app_colors.dart';

// One navigation entry in the account drawer (each dashboard
// passes its own screens).
class AccountDrawerItem {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const AccountDrawerItem({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });
}

// Account drawer shared by the Admin, Teacher and Student
// dashboards. Opened from the menu button in each dashboard's
// header. Header shows the school branding + who is signed in;
// below are the dashboard's own screens, then account actions
// (My Profile, Change Password, About) and Logout.
class AccountDrawer extends StatelessWidget {
  final String roleLabel;
  final List<AccountDrawerItem> navItems;

  const AccountDrawer({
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

    return Drawer(
      width: 302,
      backgroundColor: AppColors.surfaceRaised,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(right: Radius.circular(28)),
      ),
      child: Column(
        children: [
          _buildHeader(displayName, initial, auth.userEmail),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
              children: [
                if (navItems.isNotEmpty) ...[
                  _sectionLabel('NAVIGATION'),
                  ...navItems.map(
                    (item) => _tile(
                      context,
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
                  context,
                  icon: Icons.person_rounded,
                  label: 'My Profile',
                  color: AppColors.classes,
                  onTap: auth.showProfileDialog,
                ),
                _tile(
                  context,
                  icon: Icons.camera_alt_rounded,
                  label: 'Profile Photo',
                  color: AppColors.timetable,
                  onTap: auth.pickAndUploadAvatar,
                ),
                _tile(
                  context,
                  icon: Icons.lock_rounded,
                  label: 'Change Password',
                  color: AppColors.homework,
                  onTap: auth.showChangePasswordDialog,
                ),
                const SizedBox(height: 8),
                _sectionLabel('GENERAL'),
                const DarkModeTile(),
                _tile(
                  context,
                  icon: Icons.info_rounded,
                  label: 'About Phintech',
                  color: AppColors.calendar,
                  onTap: auth.showAboutDialog,
                ),
              ],
            ),
          ),
          Divider(height: 1, color: AppColors.border),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
            child: _tile(
              context,
              icon: Icons.logout_rounded,
              label: 'Logout',
              color: AppColors.notification,
              showChevron: false,
              onTap: auth.showLogoutDialog,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                'Phintech LMS  •  v1.0.0',
                maxLines: 1,
                softWrap: false,
                style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(String displayName, String initial, String email) {
    final auth = Get.find<AuthController>();
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(gradient: AppColors.welcomeGradient),
      child: Stack(
        children: [
          Positioned(
            top: -32,
            right: -18,
            child: Container(
              height: 110,
              width: 110,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.10),
              ),
            ),
          ),
          Positioned(
            bottom: -42,
            left: -14,
            child: Container(
              height: 100,
              width: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.07),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 52, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        // Logo tile stays white in both modes.
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: Image.asset(
                        'assets/images/phintech_logo.jpeg',
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) => Icon(
                          Icons.school_rounded,
                          color: AppColors.primary,
                          size: 22,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'PHINTECH',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.2,
                            ),
                          ),
                          Text(
                            'School LMS',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    // Profile photo (tap to change) with a camera badge
                    GestureDetector(
                      onTap: auth.pickAndUploadAvatar,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Obx(
                            () => CircleAvatar(
                              radius: 26,
                              backgroundColor: Colors.white.withOpacity(0.25),
                              backgroundImage: auth.avatarUrl.value.isNotEmpty
                                  ? NetworkImage(auth.avatarUrl.value)
                                  : null,
                              child: auth.avatarUrl.value.isNotEmpty
                                  ? null
                                  : Text(
                                      initial,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 20,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                            ),
                          ),
                          Positioned(
                            right: -2,
                            bottom: -2,
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppColors.primary,
                                  width: 1.5,
                                ),
                              ),
                              child: Icon(
                                Icons.camera_alt_rounded,
                                size: 11,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            displayName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 1),
                          Text(
                            email,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.85),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Capped + ellipsised so a long role label or
                    // large system font cannot push the name/email
                    // column out of the drawer header.
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 132),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.22),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          roleLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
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
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
      child: Text(
        text,
        style: TextStyle(
          color: AppColors.textSecondary,
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _tile(
    BuildContext context, {
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
    bool showChevron = true,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () {
        Navigator.of(context).pop();
        onTap();
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
        child: Row(
          children: [
            Container(
              height: 40,
              width: 40,
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 14.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (showChevron)
              Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textSecondary,
                size: 18,
              ),
          ],
        ),
      ),
    );
  }
}
