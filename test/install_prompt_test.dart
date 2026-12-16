import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The PWA install button must show only on the splash screen
/// and only at mobile widths (Fahad's rule). The behaviour lives
/// half in web/index.html (JS gating) and half in SplashView
/// (mount / dispose signals), so this guards both halves against
/// regressing to "button shows on login / every screen".
void main() {
  test('index.html gates install button on splash + mobile width', () {
    final html = File('web/index.html').readAsStringSync();

    // Hidden by default; Flutter explicitly allows it on splash.
    expect(html, contains('#phintech-install{display:none'));
    expect(html, contains('window.phintechSetInstallAllowed'));
    expect(html, contains('var installAllowed = false'));

    // Shown only when allowed, mobile width, prompt captured,
    // and not already installed.
    expect(html, contains('window.innerWidth < 1024'));
    expect(
      html,
      contains('installAllowed && mobile && deferredInstallPrompt'),
    );
    expect(html, contains('appinstalled'));

    // Medium pretty button + About-dialog JS APIs.
    expect(html, contains('width:min(78vw,264px)'));
    expect(html, contains('window.phintechInstallAvailable'));
    expect(html, contains('window.phintechTriggerInstall'));
    expect(html, contains('window.phintechIsInstalled'));

    // No HTML loading splash at all: plain teal background only,
    // so only the original Flutter SplashView is ever seen.
    expect(html, isNot(contains('phintech-loader')));
    expect(html, isNot(contains('PHINTECH')));
    expect(html, isNot(contains(r'\u2022')));
    expect(html, contains('linear-gradient(135deg,#0E7C86,#155E75)'));
    expect(html, contains('viewport-fit=cover'));
    expect(html, contains('Install App'));
    expect(html, contains('Add Phintech to home screen'));
    expect(html, contains('icons/Icon-192.png'));

    // Splash can wait for the install dialog choice.
    expect(html, contains('window.phintechInstallVisible'));
    expect(html, contains('window.phintechInstallBusy'));
    expect(html, contains('userChoice'));

    // beforeinstallprompt must not show the button by itself.
    final promptHandler = html.substring(
      html.indexOf("addEventListener('beforeinstallprompt'"),
    );
    expect(promptHandler, contains('refreshInstallButton()'));
    expect(promptHandler, isNot(contains("style.display = 'flex'")));
  });

  test('SplashView allows install on mount, forbids on dispose', () {
    final dart = File('lib/login/splash_view.dart').readAsStringSync();
    expect(dart, contains('setInstallPromptAllowed(true)'));
    expect(dart, contains('setInstallPromptAllowed(false)'));
    // Splash gives the user time and waits for the dialog choice.
    expect(dart, contains('isInstallPromptVisible()'));
    expect(dart, contains('isInstallPromptBusy()'));
  });

  test('LoginView has no install button wiring', () {
    final dart = File('lib/login/login_view.dart').readAsStringSync();
    expect(dart, isNot(contains('install_prompt')));
    expect(dart, isNot(contains('setInstallPromptAllowed')));
  });
  test('About Phintech has the install button', () {
    final auth =
        File('lib/students_app/Controllers/auth_controller.dart')
            .readAsStringSync();
    expect(auth, contains('InstallAppButton'));
    final prompt = File('lib/widgets/install_prompt.dart').readAsStringSync();
    expect(prompt, contains('App installed'));
    expect(prompt, contains('width: 240'));
  });
}
