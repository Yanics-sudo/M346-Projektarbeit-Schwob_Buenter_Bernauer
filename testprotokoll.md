# Testprotokoll

Mit diesen Tests haben wir geprüft, ob unsere Nextcloud-Umgebung nach dem Ausführen von [`deploy_nextcloud.sh`](deploy_nextcloud.sh) funktioniert und sicher ist.

Zurück zur [Anleitung im README](README.md)

## Inhaltsverzeichnis

- [Testumgebung](#testumgebung)
- [Übersicht](#übersicht)
- [Test 1: Skript ohne Fehler ausführen](#test-1-skript-ohne-fehler-ausführen)
- [Test 2: HTTPS-Verbindung](#test-2-https-verbindung)
- [Test 3: Installationsassistent](#test-3-installationsassistent)
- [Test 4: Verbindung zur Datenbank](#test-4-verbindung-zur-datenbank)
- [Test 5: Anmeldung in Nextcloud](#test-5-anmeldung-in-nextcloud)
- [Test 6: Daten übertragen](#test-6-daten-übertragen)
- [Test 7: Gruppencall](#test-7-gruppencall)
- [Test 8: Zugriff auf Dateien ohne Login](#test-8-zugriff-auf-dateien-ohne-login)
- [Massnahmen](#massnahmen)
- [Gesamtfazit](#gesamtfazit)

## Testumgebung

Wir haben zweimal getestet. Nach dem ersten Durchgang haben wir das Skript korrigiert und danach alle Tests wiederholt. Die Screenshots stammen aus dem zweiten Durchgang.

| Angabe | Durchgang 1 | Durchgang 2 |
|---|---|---|
| Testdatum | 16.12.2026 | 16.12.2026 |
| Uhrzeit | Nachmittag | ca. 22:35 bis 23:00 Uhr |
| Testperson | Joel Bernauer | Janis Bünter |
| Skript | Vor der Korrektur | Korrigiert mit `AllowOverride All` |
| Browser | Brave (hauptsächlich), Edge und Chrome | Firefox |

*Tabelle 1: Die beiden Testdurchgänge.*

Beide Durchgänge liefen im AWS Academy Learner Lab mit zwei EC2-Instanzen (Ubuntu 24.04). Das Skript wurde in Ubuntu (WSL) gestartet.

## Übersicht

| Nr. | Test | Durchgang 1 | Durchgang 2 |
|---|---|---|---|
| 1 | Skript ohne Fehler ausführen | Gelungen | Gelungen |
| 2 | HTTPS-Verbindung | Gelungen | Gelungen |
| 3 | Installationsassistent | Gelungen | Gelungen |
| 4 | Verbindung zur Datenbank | Gelungen | Gelungen |
| 5 | Anmeldung in Nextcloud | Gelungen | Gelungen |
| 6 | Daten übertragen | Gelungen | Gelungen |
| 7 | Gruppencall | Gelungen | Gelungen |
| 8 | Zugriff auf Dateien ohne Login | Nicht gelungen | Gelungen |

*Tabelle 2: Alle Tests mit Resultat.*

## Test 1: Skript ohne Fehler ausführen

**Resultat:** Gelungen

**Ziel:** Prüfen, ob das Skript die ganze Umgebung ohne Eingriff aufbaut.

**Vorgehen:**

1. Learner Lab starten und die AWS-Tokens anzeigen.
2. `./deploy_nextcloud.sh` in Ubuntu (WSL) ausführen.
3. Tokens und Region eingeben, Key-Pair leer lassen.

**Erwartet:** Das Skript läuft ohne Fehlermeldung bis `[5/5] Bereit!` und gibt IP-Adressen und Zugangsdaten aus.

**Tatsächlich:** Das Skript lief in beiden Durchgängen bis zum Schluss durch und hat die Zugangsdaten in der Konsole ausgegeben.

**Fazit:** Die Umgebung lässt sich mit einem einzigen Skript aufbauen. Keine Massnahme nötig.

![Alle fünf Schritte des Skripts sind abgeschlossen.](Bilder/test-1.png)

*Abbildung 1: Alle fünf Schritte des Skripts sind abgeschlossen.*

## Test 2: HTTPS-Verbindung

**Resultat:** Gelungen

**Ziel:** Prüfen, ob Nextcloud verschlüsselt erreichbar ist.

**Vorgehen:**

1. Die ausgegebene HTTPS-Adresse im Browser öffnen.
2. Die Zertifikatswarnung bestätigen.

**Erwartet:** Nach der Zertifikatswarnung erscheint Nextcloud.

**Tatsächlich:** Nextcloud ist über `https://` erreichbar. Die Warnung erschien, weil das Zertifikat selbst signiert ist.

**Fazit:** Die Verbindung funktioniert. Für einen echten Betrieb braucht es ein offizielles Zertifikat (Massnahme M2).

![Firefox warnt vor dem selbst signierten Zertifikat.](Bilder/test-2.png)

*Abbildung 2: Firefox warnt vor dem selbst signierten Zertifikat.*

## Test 3: Installationsassistent

**Resultat:** Gelungen

**Ziel:** Prüfen, ob der Assistent direkt unter der öffentlichen IP erscheint und nicht erst in einem Unterordner.

**Vorgehen:**

1. Die öffentliche IP ohne weiteren Pfad im Browser öffnen.

**Erwartet:** Der Assistent erscheint direkt unter der IP.

**Tatsächlich:** Der Assistent erschien beim Aufruf der öffentlichen IP.

**Fazit:** Apache zeigt direkt auf den Nextcloud-Ordner, wie im Auftrag verlangt. Keine Massnahme nötig.

![Der Installationsassistent direkt unter der öffentlichen IP.](Bilder/test-3.png)

*Abbildung 3: Der Installationsassistent direkt unter der öffentlichen IP.*

## Test 4: Verbindung zur Datenbank

**Resultat:** Gelungen

**Ziel:** Prüfen, ob der Webserver die Datenbank auf dem separaten Server erreicht.

**Vorgehen:**

1. Admin-Konto wählen.
2. Benutzer, Passwort und Datenbankname aus der Konsole eintragen.
3. Als Host die private IP des Datenbankservers eintragen.
4. Die Installation starten.

**Erwartet:** Nextcloud nimmt die Angaben an und schliesst die Installation ab.

**Tatsächlich:** Die Installation mit den Angaben aus der Konsole wurde abgeschlossen. Ohne Verbindung zur Datenbank wäre das nicht möglich.

**Fazit:** Die Verbindung zwischen den beiden Servern funktioniert über die private IP. Keine Massnahme nötig.

![Angaben zur Datenbank mit der privaten IP als Host.](Bilder/test-4.png)

*Abbildung 4: Angaben zur Datenbank mit der privaten IP als Host.*

## Test 5: Anmeldung in Nextcloud

**Resultat:** Gelungen

**Ziel:** Prüfen, ob man sich nach der Installation anmelden kann.

**Vorgehen:**

1. Die Anmeldeseite öffnen.
2. Mit dem im Assistenten erstellten Admin-Konto anmelden.

**Erwartet:** Die Anmeldung klappt, und die Oberfläche wird geladen.

**Tatsächlich:** Die Anmeldung hat funktioniert, und die Oberfläche wurde geladen.

**Fazit:** Das Admin-Konto wurde richtig angelegt. Keine Massnahme nötig.

![Das Dashboard nach der Anmeldung.](Bilder/test-5.png)

*Abbildung 5: Das Dashboard nach der Anmeldung.*

## Test 6: Daten übertragen

**Resultat:** Gelungen

**Ziel:** Prüfen, ob Nextcloud Dateien speichern und wieder anzeigen kann.

**Vorgehen:**

1. Die Testdatei `test.txt` hochladen.
2. Prüfen, ob sie in der Dateiliste erscheint.

**Erwartet:** Die Datei wird ohne Fehler hochgeladen und ist danach verfügbar.

**Tatsächlich:** Die Datei wurde übertragen und erschien in der Dateiliste.

**Fazit:** Die Hauptfunktion von Nextcloud funktioniert. Keine Massnahme nötig.

![Die hochgeladene Datei test.txt in der Dateiliste.](Bilder/test-6.png)

*Abbildung 6: Die hochgeladene Datei `test.txt` in der Dateiliste.*

## Test 7: Gruppencall

**Resultat:** Gelungen

**Ziel:** Prüfen, ob mehrere Konten gleichzeitig am gleichen Call teilnehmen können.

**Vorgehen:**

1. In Nextcloud Talk einen Call starten.
2. Mit einem weiteren Konto dem gleichen Call beitreten.

**Erwartet:** Alle Konten sind gleichzeitig im Call.

**Tatsächlich:** Im ersten Durchgang nahmen mehrere Personen teil. Im zweiten Durchgang hat die Testperson den Call mit zwei eigenen Konten (`root` und `joel`) nachgestellt. Beide waren gleichzeitig im Call.

**Fazit:** Calls funktionieren. Talk weist darauf hin, dass ohne High-performance Backend Verbindungsprobleme und hohe Last möglich sind (Massnahme M3).

![Beide Konten sind gleichzeitig im Call.](Bilder/test-7.png)

*Abbildung 7: Beide Konten sind gleichzeitig im Call.*

## Test 8: Zugriff auf Dateien ohne Login

**Resultat:** Nach der Korrektur gelungen

**Ziel:** Prüfen, ob hochgeladene Dateien ohne Anmeldung geschützt sind.

**Vorgehen:**

1. Die Testdatei `test.txt` hochladen.
2. Ein privates Browserfenster öffnen.
3. `https://<IP>/data/<Benutzer>/files/test.txt` aufrufen.
4. Als Gegenprobe `https://<IP>/data/nextcloud.log` aufrufen. Diese Datei legt Nextcloud immer selbst an.

**Erwartet:** Der Zugriff wird verweigert, und der Inhalt ist nicht sichtbar.

**Tatsächlich:**

- Durchgang 1: Die Datei war ohne Login abrufbar.
- Durchgang 2: Bei beiden Adressen erscheint «Seite nicht gefunden». Der Inhalt ist nicht sichtbar.

**Fazit:** Im ersten Durchgang beachtete Apache die Schutzdatei `.htaccess` von Nextcloud nicht. Mit `AllowOverride All` im Skript ist die Sicherheitslücke geschlossen (Massnahme M1).

![Die Testdatei ist nicht direkt abrufbar.](Bilder/test-8a.png)

*Abbildung 8: Die Testdatei ist nicht direkt abrufbar.*

![Auch die Protokolldatei von Nextcloud ist gesperrt.](Bilder/test-8b.png)

*Abbildung 9: Auch die Protokolldatei von Nextcloud ist gesperrt.*

## Massnahmen

| Nr. | Problem | Massnahme | Status |
|---|---|---|---|
| M1 | Dateien waren ohne Login abrufbar (Test 8) | `AllowOverride All` für `/var/www/nextcloud/` in Apache setzen und Test 8 wiederholen | Umgesetzt und geprüft |
| M2 | Browser warnt vor dem Zertifikat (Test 2) | Eigene Domain und ein offizielles Zertifikat einrichten, zum Beispiel von Let's Encrypt | Nicht umgesetzt, für die Testumgebung nicht nötig |
| M3 | Talk läuft ohne High-performance Backend (Test 7) | Backend für grössere Calls einrichten | Nicht umgesetzt, für die Testumgebung nicht nötig |

*Tabelle 3: Massnahmen aus den Tests.*

## Gesamtfazit

Im ersten Durchgang sind sieben von acht Tests gelungen. Test 8 zeigte eine Sicherheitslücke: Hochgeladene Dateien waren ohne Login abrufbar.

Nach der Korrektur des Skripts sind im zweiten Durchgang alle acht Tests gelungen. Das Skript baut eine funktionierende Nextcloud mit separater Datenbank auf, und das Datenverzeichnis ist geschützt. Vor einem echten Betrieb müsste noch ein offizielles Zertifikat eingerichtet werden (M2).
