/// Controls the PWA "Install Phintech App" button defined in
/// `web/index.html`.
///
/// Fahad's rule: the install option appears only on the splash
/// screen, and only on mobile widths. [SplashView] calls this
/// with `true` when it mounts and `false` when it is disposed,
/// so the button can never linger over login or the dashboards.
/// The web side additionally checks the viewport width itself,
/// so resizing/rotating is handled too.
///
/// On non-web platforms this is a no-op.
library;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:phintech/teachers_app/utils/AppColors/app_colors.dart';

import 'install_prompt_stub.dart'
    if (dart.library.js_interop) 'install_prompt_web.dart' as impl;

/// Allow (`true`) or forbid (`false`) showing the install button.
/// The button still only appears if the browser has offered an
/// install prompt and the app is not already installed.
void setInstallPromptAllowed(bool allowed) =>
    impl.setInstallPromptAllowed(allowed);

/// Whether the install button is currently visible (splash uses
/// this to give the user a moment to tap it).
bool isInstallPromptVisible() => impl.isInstallPromptVisible();

/// Whether the browser install dialog is open right now (splash
/// waits for the user's choice before navigating away).
bool isInstallPromptBusy() => impl.isInstallPromptBusy();

/// Whether the browser has offered an install prompt right now
/// (About Phintech shows its install button only then).
bool isInstallAvailable() => impl.isInstallAvailable();

/// Trigger the browser install dialog (About Phintech button).
bool triggerInstall() => impl.triggerInstall();

/// True when running as the installed app (PWA standalone or
/// native), so About can show an "App installed" state.
bool isAppInstalled() => impl.isAppInstalled();

/// Medium, pretty install button for About Phintech (web).
/// Hidden on native / when no prompt is offered; shows an
/// "App installed" state when already installed.
class InstallAppButton extends StatefulWidget {
  const InstallAppButton({super.key});

  @override
  State<InstallAppButton> createState() => _InstallAppButtonState();
}

class _InstallAppButtonState extends State<InstallAppButton> {
  @override
  Widget build(BuildContext context) {
    if (!kIsWeb) return const SizedBox.shrink();
    if (isAppInstalled()) {
      return Padding(
        padding: const EdgeInsets.only(top: 16),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.check_circle_rounded,
                size: 18, color: AppColors.primary),
            const SizedBox(width: 6),
            Text('App installed',
                style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                    fontWeight: FontWeight.w700)),
          ],
        ),
      );
    }
    if (!isInstallAvailable()) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 18),
      child: SizedBox(
        width: 240,
        height: 52,
        child: FilledButton(
          onPressed: () {
            triggerInstall();
            // Refresh state after the dialog settles.
            Future.delayed(const Duration(seconds: 1), () {
              if (mounted) setState(() {});
            });
          },
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16)),
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.download_rounded, size: 20),
              SizedBox(width: 8),
              Text('Install App',
                  style: TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w800)),
            ],
          ),
        ),
      ),
    );
  }
}
