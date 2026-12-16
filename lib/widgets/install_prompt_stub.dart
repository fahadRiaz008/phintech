/// Non-web stub: there is no PWA install button to control.
void setInstallPromptAllowed(bool allowed) {}

bool isInstallPromptVisible() => false;

bool isInstallPromptBusy() => false;

bool isInstallAvailable() => false;

bool triggerInstall() => false;

// Native app: already installed by definition.
bool isAppInstalled() => true;
