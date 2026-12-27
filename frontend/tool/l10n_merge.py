#!/usr/bin/env python3
"""Führt die ARB-Bausteine aus lib/l10n/parts/*_{de,en}.arb zu
lib/l10n/app_de.arb und app_en.arb zusammen und prüft sie.

Jeder Bereich der App (z. B. coffees, brews) hat einen eigenen Baustein, damit
mehrere Personen parallel übersetzen können. Danach `flutter gen-l10n`.
"""
import glob, json, os, re, sys
from collections import OrderedDict

root = os.path.join(os.path.dirname(__file__), '..', 'lib', 'l10n')
errors = []
merged = {'de': OrderedDict([('@@locale', 'de')]), 'en': OrderedDict([('@@locale', 'en')])}
origin = {}
for lang in ('de', 'en'):
    for f in sorted(glob.glob(os.path.join(root, 'parts', f'*_{lang}.arb'))):
        try:
            data = json.load(open(f, encoding='utf-8'), object_pairs_hook=OrderedDict)
        except Exception as e:
            errors.append(f'{f}: ungültiges JSON: {e}')
            continue
        for k, v in data.items():
            if k.startswith('@@'):
                continue
            if k in merged[lang]:
                errors.append(f'{os.path.basename(f)}: Schlüssel "{k}" doppelt (schon in {origin.get((lang, k))})')
                continue
            merged[lang][k] = v
            origin[(lang, k)] = os.path.basename(f)

keys = lambda lang: {k for k in merged[lang] if not k.startswith('@')}
for k in sorted(keys('de') - keys('en')):
    errors.append(f'"{k}" fehlt in Englisch ({origin[("de", k)]})')
for k in sorted(keys('en') - keys('de')):
    errors.append(f'"{k}" fehlt in Deutsch ({origin[("en", k)]})')

ph = re.compile(r'\{(\w+)\}')
icu_re = re.compile(r'\{(\w+),\s*(?:plural|select)')
for k in sorted(keys('de') & keys('en')):
    de, en = merged['de'][k], merged['en'][k]
    meta = set(merged['de'].get('@' + k, {}).get('placeholders', {}))
    de_vars = set(ph.findall(de)) | set(icu_re.findall(de))
    en_vars = set(ph.findall(en)) | set(icu_re.findall(en))
    if de_vars - meta:
        errors.append(f'"{k}": Platzhalter {sorted(de_vars - meta)} fehlen in "@{k}".placeholders')
    if de_vars != en_vars:
        errors.append(f'"{k}": Platzhalter unterscheiden sich (de {sorted(de_vars)}, en {sorted(en_vars)})')

if errors:
    print('\n'.join(errors), file=sys.stderr)
    sys.exit(1)
for lang in ('de', 'en'):
    with open(os.path.join(root, f'app_{lang}.arb'), 'w', encoding='utf-8') as fh:
        json.dump(merged[lang], fh, ensure_ascii=False, indent=2)
        fh.write('\n')
print(f'{len(keys("de"))} Texte zusammengeführt')
