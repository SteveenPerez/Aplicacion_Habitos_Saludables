import 'dart:js_interop';
import 'dart:js_interop_unsafe';

@JS('Notification')
extension type _JsNotification._(JSObject _) implements JSObject {
  external factory _JsNotification(String title, _JsNotificationOptions options);

  external static String get permission;
  external static JSPromise<JSString> requestPermission();
}

extension type _JsNotificationOptions._(JSObject _) implements JSObject {
  external factory _JsNotificationOptions({
    String body,
    String icon,
    String tag,
  });
}

bool get isWebNotificationSupported {
  try {
    return globalContext.has('Notification');
  } catch (_) {
    return false;
  }
}

String getWebNotificationPermissionStatus() {
  if (!isWebNotificationSupported) return 'unsupported';
  try {
    return _JsNotification.permission;
  } catch (_) {
    return 'unsupported';
  }
}

Future<bool> requestWebNotificationPermission() async {
  if (!isWebNotificationSupported) return false;
  try {
    final actual = _JsNotification.permission;
    if (actual == 'granted') return true;
    if (actual == 'denied') return false;
    final resultado = await _JsNotification.requestPermission().toDart;
    return resultado.toDart == 'granted';
  } catch (_) {
    return false;
  }
}

bool showWebNotification({
  required String title,
  required String body,
}) {
  if (!isWebNotificationSupported) return false;
  try {
    if (_JsNotification.permission != 'granted') return false;
    _JsNotification(
      title,
      _JsNotificationOptions(
        body: body,
        icon: 'icons/Icon-192.png',
        tag: 'habitos-recordatorio',
      ),
    );
    return true;
  } catch (_) {
    return false;
  }
}

void setWebDocumentLang(String langCode) {
  try {
    final doc = globalContext['document'];
    if (doc != null && doc.isA<JSObject>()) {
      final docObj = doc as JSObject;
      final html = docObj['documentElement'];
      if (html != null && html.isA<JSObject>()) {
        (html as JSObject)['lang'] = langCode.toJS;
      }
    }
  } catch (_) {}
}
