import 'dart:js_interop';

/// Defined in `web/index.html`; shows/hides the install button
/// subject to mobile width, a captured `beforeinstallprompt`,
/// and the app not being installed yet.
@JS('phintechSetInstallAllowed')
external void _phintechSetInstallAllowed(JSBoolean allowed);

void setInstallPromptAllowed(bool allowed) {
  _phintechSetInstallAllowed(allowed.toJS);
}
