import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phintech/students_app/Controllers/auth_controller.dart';
import 'package:phintech/teachers_app/utils/AppColors/app_colors.dart';
import 'package:phintech/widgets/animated_widgets.dart';
import 'package:phintech/widgets/install_prompt.dart';
import 'package:phintech/widgets/web_layout.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  @override
  void initState() {
    super.initState();
    // PWA install option: login screen only (mobile width is
    // enforced on the web side). Hidden again on dispose, i.e.
    // after login or any navigation away from here.
    setInstallPromptAllowed(true);
  }

  @override
  void dispose() {
    setInstallPromptAllowed(false);
    super.dispose();
  }

  static Color get teal => AppColors.primary;
  static Color get tealLight => AppColors.primaryLight;
  static Color get dark => AppColors.textPrimary;
  static Color get muted => AppColors.textSecondary;
  static Color get bg => AppColors.background;

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();
    final web = MediaQuery.of(context).size.width >= kWebBreakpoint;

    return Scaffold(
      backgroundColor: bg,
      body: Stack(
        children: [
          // Aurora background: soft gradient glows gently drifting
          Positioned(
            top: -120,
            right: -90,
            child: GentleFloat(
              child: _aurora(
                320,
                const Color(0xFF0E7C86),
                AppColors.dark ? 0.34 : 0.20,
              ),
            ),
          ),
          Positioned(
            top: 240,
            left: -120,
            child: GentleFloat(
              child: _aurora(
                260,
                const Color(0xFF0369A1),
                AppColors.dark ? 0.28 : 0.16,
              ),
            ),
          ),
          Positioned(
            bottom: -120,
            right: -70,
            child: GentleFloat(
              child: _aurora(
                300,
                const Color(0xFF1D4ED8),
                AppColors.dark ? 0.28 : 0.16,
              ),
            ),
          ),
          Positioned(
            bottom: 180,
            left: -60,
            child: GentleFloat(
              child: _aurora(
                170,
                const Color(0xFFF5C15D),
                AppColors.dark ? 0.18 : 0.12,
              ),
            ),
          ),

          // Web: the two-panel shell centred on the aurora
          // background — no scroll/intrinsic wrappers around it,
          // so no stray card edge peeks out below the form.
          if (web)
            SafeArea(child: AuthWebShell(child: _webForm(auth)))
          else
            // Mobile full-screen layout — everything fits without
            // scrolling, sections animate in one after another.
            SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) => SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: IntrinsicHeight(
                      child: Padding(
                        padding: web
                            ? EdgeInsets.zero
                            : const EdgeInsets.fromLTRB(22, 14, 22, 16),
                        child: AuthWebShell(
                          child: Column(
                            mainAxisSize: web
                                ? MainAxisSize.min
                                : MainAxisSize.max,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // School branding (on web this lives in the
                              // shell's left panel, so it is hidden here)
                              if (!web)
                                FadeSlideIn(
                                  child: Row(
                                    children: [
                                      GentleFloat(
                                        child: Container(
                                          padding: const EdgeInsets.all(2),
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(
                                              17,
                                            ),
                                            gradient: const LinearGradient(
                                              begin: Alignment.topLeft,
                                              end: Alignment.bottomRight,
                                              colors: [
                                                Color(0xFF0E7C86),
                                                Color(0xFF0369A1),
                                                Color(0xFFF5C15D),
                                              ],
                                            ),
                                            boxShadow: [
                                              BoxShadow(
                                                color: tealLight.withAlpha(70),
                                                blurRadius: 18,
                                                offset: const Offset(0, 7),
                                              ),
                                            ],
                                          ),
                                          child: Container(
                                            height: 48,
                                            width: 48,
                                            padding: const EdgeInsets.all(7),
                                            decoration: BoxDecoration(
                                              color: Colors.white,
                                              borderRadius:
                                                  BorderRadius.circular(15),
                                            ),
                                            child: Image.asset(
                                              'assets/images/phintech_logo.jpeg',
                                              fit: BoxFit.contain,
                                              errorBuilder:
                                                  (
                                                    context,
                                                    error,
                                                    stackTrace,
                                                  ) => Icon(
                                                    Icons.school_rounded,
                                                    color: teal,
                                                    size: 26,
                                                  ),
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Flexible(
                                        child: FittedBox(
                                          fit: BoxFit.scaleDown,
                                          alignment: Alignment.centerLeft,
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                'PHINTECH',
                                                maxLines: 1,
                                                softWrap: false,
                                                style: TextStyle(
                                                  fontSize: 19,
                                                  fontWeight: FontWeight.w900,
                                                  letterSpacing: 1.1,
                                                  color: dark,
                                                ),
                                              ),
                                              Text(
                                                'S C H O O L',
                                                maxLines: 1,
                                                softWrap: false,
                                                style: TextStyle(
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.w700,
                                                  letterSpacing: 2.4,
                                                  color: teal,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                              if (!web) const SizedBox(height: 12),

                              // Welcome section (gradient card on mobile; on web
                              // a clean heading, the shell panel has the branding)
                              if (web)
                                FadeSlideIn(
                                  delay: Duration(milliseconds: 200),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Welcome Back!',
                                        style: TextStyle(
                                          fontSize: 30,
                                          height: 1.12,
                                          fontWeight: FontWeight.w900,
                                          color: dark,
                                          letterSpacing: -.7,
                                        ),
                                      ),
                                      SizedBox(height: 8),
                                      Text(
                                        'Learn with confidence. Grow with purpose.',
                                        style: TextStyle(
                                          color: muted,
                                          fontSize: 13.5,
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              else
                                FadeSlideIn(
                                  delay: const Duration(milliseconds: 120),
                                  child: Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                        colors: [
                                          Color(0xFF0E7C86),
                                          Color(0xFF1D4ED8),
                                          Color(0xFF0369A1),
                                        ],
                                      ),
                                      borderRadius: BorderRadius.circular(28),
                                      boxShadow: [
                                        BoxShadow(
                                          color: teal.withAlpha(45),
                                          blurRadius: 25,
                                          offset: const Offset(0, 12),
                                        ),
                                      ],
                                    ),
                                    child: Stack(
                                      children: [
                                        Positioned(
                                          right: -12,
                                          top: -15,
                                          child: Icon(
                                            Icons.auto_awesome_rounded,
                                            size: 90,
                                            color: Colors.white.withAlpha(20),
                                          ),
                                        ),
                                        const Positioned(
                                          right: 64,
                                          bottom: 12,
                                          child: GentleFloat(
                                            child: Icon(
                                              Icons.auto_awesome_rounded,
                                              size: 16,
                                              color: Color(0xFFF5C15D),
                                            ),
                                          ),
                                        ),
                                        Positioned(
                                          right: 26,
                                          bottom: 34,
                                          child: GentleFloat(
                                            child: Icon(
                                              Icons.star_rounded,
                                              size: 12,
                                              color: Colors.white.withAlpha(
                                                160,
                                              ),
                                            ),
                                          ),
                                        ),
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 12,
                                                    vertical: 7,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: Colors.white.withAlpha(
                                                  25,
                                                ),
                                                borderRadius:
                                                    BorderRadius.circular(30),
                                                border: Border.all(
                                                  color: Colors.white.withAlpha(
                                                    35,
                                                  ),
                                                ),
                                              ),
                                              child: const FittedBox(
                                                fit: BoxFit.scaleDown,
                                                child: Text(
                                                  '✦  YOUR FUTURE STARTS HERE',
                                                  maxLines: 1,
                                                  softWrap: false,
                                                  style: TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 10,
                                                    fontWeight: FontWeight.w700,
                                                    letterSpacing: .7,
                                                  ),
                                                ),
                                              ),
                                            ),
                                            const SizedBox(height: 12),
                                            const Text(
                                              'Welcome Back!',
                                              style: TextStyle(
                                                fontSize: 27,
                                                height: 1.12,
                                                fontWeight: FontWeight.w900,
                                                color: Colors.white,
                                                letterSpacing: -.7,
                                              ),
                                            ),
                                            const SizedBox(height: 8),
                                            Text(
                                              'Learn with confidence. Grow with purpose.',
                                              style: TextStyle(
                                                color: Colors.white.withAlpha(
                                                  220,
                                                ),
                                                fontSize: 13,
                                                height: 1.5,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),

                              SizedBox(height: web ? 26 : 12),

                              // Login form (card on mobile, plain on web)
                              FadeSlideIn(
                                delay: const Duration(milliseconds: 240),
                                child: web
                                    ? _formColumn(auth)
                                    : ClipRRect(
                                        borderRadius: BorderRadius.circular(26),
                                        child: BackdropFilter(
                                          filter: ImageFilter.blur(
                                            sigmaX: 14,
                                            sigmaY: 14,
                                          ),
                                          child: Container(
                                            padding: const EdgeInsets.all(16),
                                            decoration: BoxDecoration(
                                              color: AppColors.white
                                                  .withOpacity(0.78),
                                              borderRadius:
                                                  BorderRadius.circular(26),
                                              border: Border.all(
                                                color: AppColors.border
                                                    .withOpacity(0.65),
                                              ),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: AppColors.primary
                                                      .withAlpha(28),
                                                  blurRadius: 34,
                                                  offset: const Offset(0, 14),
                                                ),
                                              ],
                                            ),
                                            child: _formColumn(auth),
                                          ),
                                        ),
                                      ),
                              ),
                              if (!web) const Spacer(),

                              if (!web)
                                FadeSlideIn(
                                  delay: Duration(milliseconds: 360),
                                  child: Text(
                                    'PHINTECH SCHOOL  •  LEARN. GROW. SUCCEED.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: muted,
                                      fontSize: 9,
                                      letterSpacing: 1,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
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

  /// Web form column: heading + plain form, sized to content.
  Widget _webForm(AuthController auth) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FadeSlideIn(
          delay: Duration(milliseconds: 200),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Welcome Back!',
                style: TextStyle(
                  fontSize: 30,
                  height: 1.12,
                  fontWeight: FontWeight.w900,
                  color: dark,
                  letterSpacing: -.7,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Learn with confidence. Grow with purpose.',
                style: TextStyle(color: muted, fontSize: 13.5),
              ),
            ],
          ),
        ),
        const SizedBox(height: 26),
        _formColumn(auth),
      ],
    );
  }

  Widget _formColumn(AuthController auth) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Sign in to your account',
          style: TextStyle(
            color: dark,
            fontSize: 20,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Choose your role to continue.',
          style: TextStyle(color: muted, fontSize: 13),
        ),

        const SizedBox(height: 14),

        // Student / Teacher / Admin selector
        Obx(
          () => Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: AppColors.dark ? AppColors.surfaceMuted : bg,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                _role(
                  'Student',
                  Icons.school_rounded,
                  auth.selectedRole.value == UserRole.student,
                  () => auth.changeRole(UserRole.student),
                ),
                _role(
                  'Teacher',
                  Icons.cast_for_education_rounded,
                  auth.selectedRole.value == UserRole.teacher,
                  () => auth.changeRole(UserRole.teacher),
                ),
                _role(
                  'Admin',
                  Icons.admin_panel_settings_rounded,
                  auth.selectedRole.value == UserRole.admin,
                  () => auth.changeRole(UserRole.admin),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 16),

        _field(
          label: 'Email Address',
          hint: 'Enter your email',
          controller: auth.emailController,
          icon: Icons.alternate_email_rounded,
          keyboardType: TextInputType.emailAddress,
          autofillHints: const [AutofillHints.email],
        ),

        const SizedBox(height: 12),

        Obx(
          () => _field(
            label: 'Password',
            hint: 'Enter your password',
            controller: auth.passwordController,
            icon: Icons.lock_outline_rounded,
            obscureText: auth.hidePassword.value,
            autofillHints: const [AutofillHints.password],
            suffix: IconButton(
              onPressed: auth.changePasswordVisibility,
              icon: Icon(
                auth.hidePassword.value
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                color: muted,
                size: 21,
              ),
            ),
          ),
        ),

        const SizedBox(height: 14),

        Obx(() => _loginButton(auth)),

        const SizedBox(height: 16),

        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.admin_panel_settings_rounded, size: 15, color: muted),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                'Accounts are created by the school admin. '
                'Please contact the school office.',
                textAlign: TextAlign.center,
                style: TextStyle(color: muted, fontSize: 12),
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Clean filled field: one TextField, clear border, simple icon.
  /// No shadows, no layered containers, no helper/error area —
  /// nothing that can render as a stray strip on web.
  static Widget _field({
    required String label,
    required String hint,
    required TextEditingController controller,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    bool obscureText = false,
    List<String>? autofillHints,
    Widget? suffix,
  }) {
    OutlineInputBorder border(Color color, [double width = 1]) {
      return OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: color, width: width),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.2,
            color: dark,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          obscureText: obscureText,
          autofillHints: autofillHints,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: dark,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: muted, fontWeight: FontWeight.w500),
            prefixIcon: Icon(icon, color: teal, size: 20),
            suffixIcon: suffix,
            filled: true,
            fillColor: AppColors.dark ? AppColors.inputFill : bg,
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 17,
            ),
            border: border(AppColors.border),
            enabledBorder: border(AppColors.border),
            focusedBorder: border(teal, 1.6),
          ),
        ),
      ],
    );
  }

  /// Clean gradient login button: single container, no gloss,
  /// no shimmer overlay, no shadow.
  static Widget _loginButton(AuthController auth) {
    final loading = auth.isLoading.value;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: loading ? null : auth.login,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          height: 54,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: const LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [Color(0xFF0E7C86), Color(0xFF1D4ED8), Color(0xFF0369A1)],
            ),
          ),
          child: Center(
            child: loading
                ? const SizedBox(
                    height: 22,
                    width: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.4,
                      color: Colors.white,
                    ),
                  )
                : Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${auth.roleName} Login',
                            maxLines: 1,
                            softWrap: false,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.2,
                            ),
                          ),
                          const SizedBox(width: 9),
                          const Icon(
                            Icons.arrow_forward_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                        ],
                      ),
                    ),
                  ),
          ),
        ),
      ),
    );
  }

  static Widget _aurora(double size, Color color, double opacity) {
    return Container(
      height: size,
      width: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [color.withOpacity(opacity), color.withOpacity(0.0)],
        ),
      ),
    );
  }

  static Widget _role(
    String title,
    IconData icon,
    bool selected,
    VoidCallback onTap,
  ) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          padding: const EdgeInsets.symmetric(vertical: 13),
          decoration: BoxDecoration(
            gradient: selected
                ? LinearGradient(colors: [teal, tealLight])
                : null,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: selected ? Colors.white : muted),
              const SizedBox(width: 7),
              Flexible(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: selected ? Colors.white : muted,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
