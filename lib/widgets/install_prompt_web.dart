import 'dart:js_interop';

/// Defined in `web/index.html`; shows/hides the install button
/// subject to mobile width, a captured `beforeinstallprompt`,
/// and the app not being installed yet.
@JS('phintechSetInstallAllowed')
external void _phintechSetInstallAllowed(JSBoolean allowed);

@JS('phintechInstallVisible')
external JSBoolean _phintechInstallVisible();

@JS('phintechInstallBusy')
external JSBoolean _phintechInstallBusy();

void setInstallPromptAllowed(bool allowed) {
  _phintechSetInstallAllowed(allowed.toJS);
}

bool isInstallPromptVisible() => _phintechInstallVisible().toDart;

bool isInstallPromptBusy() => _phintechInstallBusy().toDart;

@JS('phintechInstallAvailable')
external JSBoolean _phintechInstallAvailable();

@JS('phintechTriggerInstall')
external JSBoolean _phintechTriggerInstall();

@JS('phintechIsInstalled')
external JSBoolean _phintechIsInstalled();

bool isInstallAvailable() => _phintechInstallAvailable().toDart;

bool triggerInstall() => _phintechTriggerInstall().toDart;

bool isAppInstalled() => _phintechIsInstalled().toDart;
