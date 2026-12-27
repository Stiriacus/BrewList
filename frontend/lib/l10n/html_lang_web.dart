import 'package:web/web.dart' as web;

void setDocumentLanguage(String languageCode) {
  web.document.documentElement?.setAttribute('lang', languageCode);
}
