# Python-API-Test

English: [README.en.md](README.en.md)

Der Python-API-Test ist ein Plugin für
[Neutrino](https://github.com/tuxbox-neutrino/neutrino), die Software,
die auf vielen Linux-Set-Top-Boxen läuft. Neutrino lässt
Python-Skripte Menüs und Fenster zeigen, Einstellungen lesen, Dateien
herunterladen und mehr. Diese Aufrufe sind seine Python-API. Das
Plugin macht die meisten davon einmal und schreibt auf, welcher
geantwortet hat und welcher gescheitert ist, samt Fehler. So erfährst
du, ob die Python-API auf einer Box funktioniert: etwa nachdem du die
Software für sie gebaut hast oder bevor du ein eigenes Plugin
schreibst.

## Das brauchst du

- Eine Box, deren Neutrino Python-Plugins ausführt. Die Images aus der
  [Build-Umgebung](https://github.com/tuxbox-neutrino/build-environment)
  des Projekts tun das; ein Image ist die vollständige Software einer
  Box. Ein Neutrino, das du selbst baust, braucht die configure-Option
  `--enable-python`; ohne sie steht das Plugin in der Liste, und der
  Start tut nichts.

## Installieren

### Mit der Paketverwaltung

Für eine Box, deren Image Pakete anbietet; die Images aus der oben
genannten Build-Umgebung tun das. Das Paket heißt `apitest`. Die
Images für die Boxen enthalten es nicht; du installierst es, wenn du
es brauchst.

Am Fernseher öffnest du das Hauptmenü und gehst zu **Service** →
**Software-Aktualisierung** → **Paketverwaltung**. Wähle `apitest` und
installiere es.

Oder vom Rechner aus, über SSH, das dir eine Kommandozeile auf der Box
gibt. Dieser Befehl holt die Liste der verfügbaren Pakete
(`opkg update`) und installiert dann das Paket und die Pakete, von
denen es abhängt (`opkg install`):

```bash
ssh root@<box-ip> "opkg update && opkg install apitest"
```

Gib die Befehle dieser Seite in einem Terminal auf deinem Rechner ein.
Jedes `<…>` darin steht für einen Wert von dir. Ersetze es als Ganzes,
auch die beiden spitzen Klammern: Mit `<box-ip>`, der Adresse der Box
in deinem Netz, wird aus `ssh root@<box-ip>` zum Beispiel
`ssh root@192.168.1.20`. Neutrino zeigt die Adresse im Hauptmenü unter
**Einstellungen** → **Netzwerk**.

Die Befehle sind für eine Shell wie bash geschrieben, die übliche in
einem Linux-Terminal. Ein `\` am Zeilenende setzt den Befehl in der
nächsten Zeile fort. PowerShell und die Eingabeaufforderung von Windows
kennen das nicht; dort haben wir die Befehle nicht ausprobiert.

`root` ist das Administratorkonto der Box. Die Images aus der
Build-Umgebung setzen dafür kein Passwort; ssh fragt also nur danach,
wenn du eines gesetzt hast. Beim ersten Verbinden fragt ssh, ob du der
Box vertraust; tippe `yes` und drücke Enter.

### Von Hand

Für eine Box ohne Pakete. Du brauchst `git` und ein SSH-Programm mit
`scp` auf deinem Rechner; `<box-ip>` und die Anmeldung als `root` sind
unter [Mit der Paketverwaltung](#mit-der-paketverwaltung) erklärt.

1. Hole dieses Repository auf deinen Rechner:

   ```bash
   git clone https://github.com/tuxbox-neutrino/plugin-python-apitest.git
   cd plugin-python-apitest
   ```

2. Kopiere das Plugin in ein Verzeichnis, das Neutrino nach Plugins
   durchsucht. Der erste Teil des Befehls legt das Verzeichnis an,
   falls es fehlt, der zweite kopiert die Dateien:

   ```bash
   ssh root@<box-ip> mkdir -p <plugin-verzeichnis> && \
       scp -r plugin/* root@<box-ip>:<plugin-verzeichnis>/
   ```

   `<plugin-verzeichnis>` ist `/etc/neutrino/plugins` auf den Images aus
   der oben genannten Build-Umgebung. Ein anders gebautes Neutrino
   durchsucht meist `/var/tuxbox/plugins`.

3. Am Fernseher öffnest du das Hauptmenü und wählst **Service** →
   **Plugins neu laden**.

### Prüfen

Das Hauptmenü hat den Eintrag **Plugins**. Seine Liste enthält die
Plugins jeder Art, und das Plugin steht dort als „API test“. Mit
englischen Menüs heißt der Eintrag **Lua Plugins**. Fehlt das Plugin,
öffne das Hauptmenü und wähle **Service** → **Plugins neu laden**.

## Benutzen

Das Plugin ordnet seine Aufrufe in 16 Bereiche. Du kannst sie aus dem
Menü der Box starten oder vom Rechner aus. Die Texte des Plugins und
des Berichts sind englisch.

### Aus dem Menü

Starte das Plugin aus der Liste, die unter [Prüfen](#prüfen) genannt
ist. Es zeigt eine Liste mit einem Eintrag für jeden Bereich. Wähle
einen Eintrag, um diesen Bereich laufen zu lassen. Danach zeigt ein
Fenster, wie viele Aufrufe bisher geantwortet haben, welche
gescheitert sind und wo der Bericht liegt.

Unter den Bereichen stehen zwei weitere Einträge:

- **run the ones that need nobody** lässt nacheinander die sieben
  Bereiche laufen, die nichts anzeigen und auf keine Taste warten.
- **show the report** zeigt das Fenster noch einmal, für alles, was
  seit dem Start des Plugins gelaufen ist.

### Vom Rechner aus

`pyclient` ist ein Programm, das zu Neutrino gehört. Es führt ein
Python-Skript im laufenden Neutrino aus und gibt aus, was das Skript
zurückgibt. So gestartet zeigt das Plugin keine Liste. Es lässt die
Bereiche laufen, die du nennst, und gibt den Bericht aus:

```bash
ssh root@<box-ip> pyclient \
    /usr/share/tuxbox/neutrino/plugins/apitest.py quiet
```

`quiet` steht für die sieben Bereiche, die niemanden an der Box
brauchen; das Plugin nimmt sie auch, wenn du nichts nennst. Für andere
Bereiche setzt du ihre Namen aus der Tabelle unten an die Stelle von
`quiet`, mit einem Leerzeichen dazwischen, zum Beispiel
`hint hourglass window`. Bei einem Namen, den es nicht kennt, lässt das
Plugin nichts laufen und gibt die Namen aus, die es kennt. Hast du das
Plugin von Hand installiert, heißt das Skript
`<plugin-verzeichnis>/apitest.py`.

### Die Bereiche

Die erste Spalte ist der Name, den du `pyclient` gibst. Die Liste auf
der Box zeigt die Bereiche in derselben Reihenfolge. Drei davon haben
dort einen längeren Namen: `constants` heißt „the constants“, `widgets`
„cwindow, ctext, cpicture, header, signalbox“ und `window` „window, the
box's own drawing“.

| Bereich | Was er aufruft | Auf dem Schirm |
|---|---|---|
| `constants` | die Tabellen der Konstanten, etwa Tastencodes, Farben und Pfade | nichts |
| `misc` | Version, Textsuche, Lautstärke, Stummschaltung | nichts |
| `configfile` | schreibt eine Einstellungsdatei und liest sie wieder | nichts |
| `filehelpers` | legt Dateien an, kopiert, verlinkt und entfernt sie | nichts |
| `curl` | kodiert Adressen, lädt vom Webserver der Box selbst herunter | nichts |
| `video` | Neutrinos Modus, die Kennung einer Kanaladresse, Bild an | nichts |
| `threads` | startet einen zweiten Thread und wartet auf ihn, eine Sekunde | nichts |
| `menu` | ein Menü mit einem Eintrag jeder Art | wartet auf eine Taste |
| `hintbox` | ein Fenster mit einem Hinweis, eine Sekunde lang | endet von selbst |
| `messagebox` | ein Fenster mit zwei Schaltflächen | wartet auf eine Taste |
| `stringinput` | eine Texteingabe | wartet auf eine Taste |
| `hint` | ein Hinweis | endet von selbst |
| `hourglass` | die Sanduhr, eine Sekunde lang | endet von selbst |
| `cprogresswindow` | ein Fortschrittsfenster | endet von selbst |
| `widgets` | ein Fenster mit Text, Bild, Kopfzeile und Signalanzeige | endet von selbst |
| `window` | Zeichnen: Flächen, Linien, Text, Icons, ein gesichertes Stück Schirm | endet von selbst |

`quiet` sind die ersten sieben. Die drei Bereiche, die auf eine Taste
warten, brauchen jemanden an der Fernbedienung, auch wenn du sie vom
Rechner aus startest.

Das Plugin lässt die Aufrufe aus, die die Box stören würden oder etwas
zum Abspielen brauchen: eine Datei abspielen, ein Standbild zeigen,
das laufende Programm anhalten und neu starten, Neutrino eine
Nachricht wie Standby schicken, die Software-Aktualisierung und ein
anderes Skript starten. Auch der Coverflow und einige Aufrufe der
Fenster, Texte, Menüs und Threads werden nicht aufgerufen.

### Der Bericht

So beginnt der Bericht. Er stammt vom PC-Bau, einem Neutrino, das für
einen Desktop-Rechner gebaut ist; eine Box nennt eine andere
Python-Version:

```text
Neutrino Python API test v1.0.0

API version 1.8
Python 3.13.5
91 of 91 calls answered

[constants]
  RC (77 entries)                ok   0, 1, 2
  SCREEN (6 entries)             ok   END_X, END_Y, OFF_X
  FONT (34 entries)              ok   BUTTON_TEXT, CHANNELLIST, CHANNELLIST_DESCR
```

Jede Zeile ist ein Aufruf: sein Name, `ok` oder `FAIL` und was der
Aufruf geantwortet hat. Nach `FAIL` steht stattdessen der Fehler.

Ein Bereich, der nicht weiterkommt, etwa weil Neutrino das Objekt
nicht herausgibt, an dem seine Aufrufe ausprobiert werden, bekommt
eine `FAIL`-Zeile „the area stopped early“. Die Bereiche danach laufen
trotzdem.

`ok` heißt, dass der Aufruf ohne Fehler zurückgekommen ist. Es heißt
nicht, dass die Antwort die erwartete ist; lies also auch die Antwort.
Die Downloads zeigen das: Auf einem Bau, dessen Webserver nicht auf
Port 80 lauscht, etwa dem PC-Bau, kommen sie mit einem Fehlertext
zurück und zählen trotzdem als beantwortet.

Der Bericht des letzten Laufs ist die Datei `/tmp/apitest.log` auf der
Box.

### Was das Plugin ändert

Nichts, was bleibt. Es schreibt seine Testdateien nach `/tmp/apitest`
und den Bericht nach `/tmp/apitest.log`. Lautstärke und Stummschaltung
setzt es auf die Werte, die sie schon haben, und es lädt nur vom
Webserver der Box selbst herunter.

## Wenn etwas nicht klappt

- **Das Plugin steht nicht im Menü, oder der Start tut nichts.** Prüfe
  [Das brauchst du](#das-brauchst-du): Das Neutrino der Box ist
  vielleicht ohne Python gebaut.
- **Die Antwort ist „pyclient: not found“.** Die Box hat kein
  `pyclient`: Ihr Neutrino ist ohne Python gebaut; siehe
  [Das brauchst du](#das-brauchst-du).
- **Die Antwort nennt das Skript und sagt „not found“.** Der Pfad des
  Skripts stimmt nicht; siehe [Vom Rechner aus](#vom-rechner-aus).
- **Eine Zeile des Berichts sagt `FAIL`.** Dann funktioniert dieser
  Aufruf auf deiner Box nicht. Genau das soll das Plugin finden.

Melde ein `FAIL` oder ein Problem mit dem Plugin selbst als *Issue*,
also als öffentliche Meldung im Repository des Plugins auf GitHub:
Öffne
[github.com/tuxbox-neutrino/plugin-python-apitest/issues](https://github.com/tuxbox-neutrino/plugin-python-apitest/issues)
und wähle **New issue**. Dafür brauchst du ein kostenloses
GitHub-Konto; du bekommst es unter
[github.com/signup](https://github.com/signup). Nenne deine Box sowie
Name und Version deines Images und füge den Bericht bei. Name und
Version des Images zeigt Neutrino im Hauptmenü unter **Information** →
**Imageinfo**. Dieser Befehl kopiert den Bericht von der Box auf deinen
Rechner:

```bash
scp root@<box-ip>:/tmp/apitest.log .
```

## Für Entwickler und Paketbauer

| Datei | Was sie ist |
|---|---|
| `plugin/apitest.py` | das Plugin |
| `plugin/apitest.cfg` | die Beschreibung, die Neutrino liest: Name und Typ |
| `plugin/apitest/VERSION` | die Version; sie steht nur hier |

Ein Bereich ist eine Funktion `test_<name>` in `plugin/apitest.py` mit
einer `check(...)`- oder `check_screen(...)`-Zeile für jeden Aufruf
und ein Eintrag in der Liste `AREAS`. Ein Bereich, der nichts anzeigt
und auf keine Taste wartet, steht außerdem in der Liste `QUIET`.

Das Makefile installiert das Plugin in einen Verzeichnisbaum, so wie ein
Paketbau ihn braucht:

```bash
make install DESTDIR=$PWD/dist
```

Das legt die drei Dateien nach
`dist/usr/share/tuxbox/neutrino/plugins/`. `PREFIX` und `PLUGIN_SUBDIR`
wählen einen anderen Pfad, ebenso `PLUGIN_DIR`, das das ganze
Verzeichnis nennt.

`make check` lässt `python3` das Plugin nach der Grammatik von Python
3.10 einlesen, der Version auf den Boxen, und meldet Syntaxfehler. Es
führt das Plugin nicht aus; das läuft nur in Neutrino.

Jeder Push nach `master`, der mehr als `.github/` ändert, erhöht die
letzte Zahl in `plugin/apitest/VERSION`. Das erledigt der Workflow
„Plugin Version Bump“ mit einem eigenen Commit; hole ihn deshalb mit
`git pull`, bevor du wieder pushst. Den Workflow „Package Plugin“
startest du von Hand; er setzt den Tag für die Version und legt ein
Archiv der Quellen bei seinem Lauf ab.

Die Images bauen das Paket mit dem Rezept `apitest_git.bb` in
[meta-neutrino](https://github.com/tuxbox-neutrino/meta-neutrino/tree/master/recipes-neutrino/neutrino-plugins-python).

## Autoren und Lizenz

TangoCash hat das Plugin im November 2026 geschrieben, im
Neutrino-Quellbaum eines kompatiblen Forks. Am 23. November 2026 hat
Sven Hoefer (vanhofen) es in die Plugin-Sammlung dieses Forks
verschoben und dort geändert. Das Tuxbox-Projekt hat den Aufruf mit
Argumenten über `pyclient` und die Versionsnummer ergänzt.

Das Plugin ist aus dieser Plugin-Sammlung übernommen; die Commits
nennen ihre Quelle in der Commit-Message (`Origin commit data`). Die
Historie dieses Repositorys beginnt mit dem Umzug in die Sammlung. Die
Commits davor stehen im Neutrino-Baum des Forks.

Weder TangoCash noch vanhofen hat eine Copyright-Zeile in die Datei
gesetzt. Wir haben für beide je eine ergänzt, mit Autor und Jahr aus
den Commits, über der Zeile für den Teil, den das Tuxbox-Projekt
ergänzt hat:

```
Copyright (C) 2026 TangoCash
Copyright (C) 2026 Sven Hoefer (vanhofen)
Copyright (C) 2026 Tuxbox-Project (call with arguments, version)
```

Dieses Repository gibt das Plugin unter der GNU General Public
License, Version 2 oder, nach deiner Wahl, jeder späteren Version
(GPL-2.0-or-later) weiter, siehe `LICENSE`. So kommen wir auf diese
Lizenz:

- Der Kopf von `plugin/apitest.py` trägt diesen Vermerk seit der
  ersten Fassung vom 2. November 2026, und er lautet heute noch Wort
  für Wort gleich:

  ```
  This program is free software; you can redistribute it and/or
  modify it under the terms of the GNU General Public License
  as published by the Free Software Foundation; either version 2
  of the License, or (at your option) any later version.
  ```

- TangoCash hat ihn gesetzt, und jede spätere Änderung ist an einer
  Datei entstanden, die ihn trug; wir sehen deshalb alle unter diesem
  Vermerk.
- Der Neutrino-Baum des Forks, wo das Plugin begann, und seine
  Plugin-Sammlung haben auf ihrer obersten Ebene je eine Datei
  `COPYING` mit der GNU General Public License, Version 2. Diese
  Dateien enthalten, wie unser `LICENSE`, den Text der Version 2.
  Dieser Text lässt zu, dass der Vermerk eines Programms „or any later
  version“ ergänzt; der Vermerk in `plugin/apitest.py` tut das,
  deshalb folgen wir ihm.
- Der Teil, den das Tuxbox-Projekt ergänzt hat, steht unter derselben
  Lizenz.

Das ist unsere Lesart der Datei und ihrer Geschichte, keine Aussage
der Autoren. Wenn du zu den Autoren gehörst und deine Copyright-Zeile
geändert oder entfernt haben möchtest oder die Lizenz anders siehst,
eröffne bitte ein Issue.
