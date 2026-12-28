import 'dart:ui' show Color;

import 'html_lang_stub.dart' if (dart.library.js_interop) 'html_lang_web.dart' as impl;

/// Setzt `<html lang="…">`, damit Screenreader und Browser-Übersetzung die
/// richtige Sprache erkennen. Außerhalb des Browsers (Tests) ohne Wirkung.
void setDocumentLanguage(String languageCode) => impl.setDocumentLanguage(languageCode);

/// Passt Browser-Leiste (`theme-color`), Seitenhintergrund und `color-scheme`
/// an die aktive Palette an, damit beim Laden und Scrollen nichts aufblitzt.
void setDocumentColors(Color background, {required bool dark}) {
  final argb = background.toARGB32();
  final hex = '#${(argb & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';
  impl.setDocumentColors(hex, dark: dark);
}
