BrewList
========

Linux / macOS:   ./start.sh
Windows:         start.bat
Open / Öffnen:   http://localhost:8080

EN  Settings (port, password, API key): copy env.example to .env and edit it.
    Your data is in the folder pb_data. To update, stop BrewList, back up
    pb_data, unpack the new version and move pb_data and .env into it.
    macOS blocks unsigned downloads. Allow it once with:
    xattr -dr com.apple.quarantine .

DE  Einstellungen (Port, Passwort, API-Schlüssel): env.example nach .env
    kopieren und anpassen. Deine Daten liegen im Ordner pb_data. Zum
    Aktualisieren BrewList beenden, pb_data sichern, die neue Version
    entpacken und pb_data und .env dorthin verschieben.
    macOS sperrt unsignierte Downloads. Einmalig freigeben mit:
    xattr -dr com.apple.quarantine .

Contains PocketBase (MIT license, see LICENSE-PocketBase.md).
https://github.com/Stiriacus/BrewList
