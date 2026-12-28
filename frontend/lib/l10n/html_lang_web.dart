import 'package:web/web.dart' as web;

void setDocumentLanguage(String languageCode) {
  web.document.documentElement?.setAttribute('lang', languageCode);
}

void setDocumentColors(String hex, {required bool dark}) {
  final root = web.document.documentElement as web.HTMLElement?;
  root?.style.setProperty('color-scheme', dark ? 'dark' : 'light');
  web.document.body?.style.setProperty('background-color', hex);
  final meta = web.document.querySelector('meta[name="theme-color"]');
  meta?.setAttribute('content', hex);
}
