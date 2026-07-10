import 'dart:html' as html;
import 'dart:js_util' as js_util;

Future<bool> shareText({
  required String title,
  required String text,
  String? url,
}) async {
  final navigator = html.window.navigator;
  if (!js_util.hasProperty(navigator, 'share')) {
    return false;
  }

  final data = js_util.jsify({
    'title': title,
    'text': text,
    if (url != null) 'url': url,
  });

  try {
    await js_util.promiseToFuture<void>(
      js_util.callMethod(navigator, 'share', [data]),
    );
    return true;
  } catch (_) {
    return false;
  }
}
