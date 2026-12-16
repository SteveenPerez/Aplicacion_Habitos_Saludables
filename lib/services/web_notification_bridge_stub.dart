bool get isWebNotificationSupported => false;

String getWebNotificationPermissionStatus() => 'unsupported';

Future<bool> requestWebNotificationPermission() async => false;

bool showWebNotification({
  required String title,
  required String body,
}) =>
    false;

void setWebDocumentLang(String langCode) {}
