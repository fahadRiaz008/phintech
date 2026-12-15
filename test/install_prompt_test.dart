import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The PWA install button must show only on the login screen and
/// only at mobile widths (Fahad's rule). The behaviour lives half
/// in web/index.html (JS gating) and half in LoginView (mount /
/// dispose signals), so this guards both halves against regressing
/// to "button shows on every screen".
void main() {
  test('index.html gates install button on login + mobile width', () {
    final html = File('web/index.html').readAsStringSync();

    // Hidden by default; Flutter explicitly allows it on login.
    expect(html, contains('id="phintech-install" style="display:none'));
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

    // beforeinstallprompt must not show the button by itself.
    final promptHandler = html.substring(
      html.indexOf("addEventListener('beforeinstallprompt'"),
    );
    expect(promptHandler, contains('refreshInstallButton()'));
    expect(promptHandler, isNot(contains("style.display = 'block'")));
  });

  test('LoginView allows install on mount, forbids on dispose', () {
    final dart = File('lib/login/login_view.dart').readAsStringSync();
    expect(dart, contains('setInstallPromptAllowed(true)'));
    expect(dart, contains('setInstallPromptAllowed(false)'));
  });
}
