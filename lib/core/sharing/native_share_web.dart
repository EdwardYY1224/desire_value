import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:web/web.dart' as web;

Future<bool> shareText({
  required String title,
  required String text,
  String? url,
}) async {
  final navigator = web.window.navigator;
  if (!(navigator as JSObject).has('share')) {
    return false;
  }

  final data = url == null
      ? web.ShareData(title: title, text: text)
      : web.ShareData(title: title, text: text, url: url);

  try {
    await navigator.share(data).toDart;
    return true;
  } catch (_) {
    return false;
  }
}
