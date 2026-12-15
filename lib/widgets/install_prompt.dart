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
