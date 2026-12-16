bool get isWebNotificationSupported => false;

Future<bool> requestWebNotificationPermission() async => false;

bool showWebNotification({
  required String title,
  required String body,
}) =>
    false;
