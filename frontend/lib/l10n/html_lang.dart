import 'html_lang_stub.dart' if (dart.library.js_interop) 'html_lang_web.dart' as impl;

/// Setzt `<html lang="…">`, damit Screenreader und Browser-Übersetzung die
/// richtige Sprache erkennen. Außerhalb des Browsers (Tests) ohne Wirkung.
void setDocumentLanguage(String languageCode) => impl.setDocumentLanguage(languageCode);
