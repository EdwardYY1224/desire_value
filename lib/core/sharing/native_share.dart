import 'native_share_stub.dart'
    if (dart.library.js_interop) 'native_share_web.dart' as impl;

Future<bool> shareText({
  required String title,
  required String text,
  String? url,
}) {
  return impl.shareText(title: title, text: text, url: url);
}
