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
- [Test 9: Datenbank von aussen gesperrt](#test-9-datenbank-von-aussen-gesperrt)
- [Massnahmen](#massnahmen)
- [Gesamtfazit](#gesamtfazit)

## Testumgebung

| Angabe | Wert |
|---|---|
| Testdatum | 16.12.2026 |
| Testperson | Joel Bernauer |
| Umgebung | AWS Academy Learner Lab, zwei EC2-Instanzen mit Ubuntu 24.04 |
| Skript gestartet in | Ubuntu (WSL) |
| Browser | Brave (hauptsächlich), Edge und Chrome |

## Übersicht

| Nr. | Test | Resultat |
|---|---|---|
| 1 | Skript ohne Fehler ausführen | Gelungen |
| 2 | HTTPS-Verbindung | Gelungen |
| 3 | Installationsassistent | Gelungen |
| 4 | Verbindung zur Datenbank | Gelungen |
| 5 | Anmeldung in Nextcloud | Gelungen |
| 6 | Daten übertragen | Gelungen |
| 7 | Gruppencall | Gelungen |
| 8 | Zugriff auf Dateien ohne Login | Nicht gelungen |
| 9 | Datenbank von aussen gesperrt | Offen |

*Tabelle 1: Alle Tests mit Resultat.*

## Test 1: Skript ohne Fehler ausführen

**Resultat:** Gelungen

**Ziel:** Prüfen, ob das Skript die ganze Umgebung ohne Eingriff aufbaut.

**Vorgehen:**

1. Learner Lab starten und die AWS-Tokens anzeigen.
2. `./deploy_nextcloud.sh` in Ubuntu (WSL) ausführen.
3. Tokens und Region eingeben, Key-Pair leer lassen.

**Erwartet:** Das Skript läuft ohne Fehlermeldung bis `[5/5] Bereit!` und gibt IP-Adressen und Zugangsdaten aus.

**Tatsächlich:** Das Skript lief bis zum Schluss durch und hat die Zugangsdaten in der Konsole ausgegeben.

**Fazit:** Die Umgebung lässt sich mit einem einzigen Skript aufbauen. Keine Massnahme nötig.

## Test 2: HTTPS-Verbindung

**Resultat:** Gelungen

**Ziel:** Prüfen, ob Nextcloud verschlüsselt erreichbar ist.

**Vorgehen:**

1. Die ausgegebene HTTPS-Adresse im Browser öffnen.
2. Die Zertifikatswarnung bestätigen.

**Erwartet:** Nach der Zertifikatswarnung erscheint Nextcloud.

**Tatsächlich:** Nextcloud ist über `https://` erreichbar. Die Warnung erschien, weil das Zertifikat selbst signiert ist.

**Fazit:** Die Verbindung funktioniert. Für einen echten Betrieb braucht es ein offizielles Zertifikat (Massnahme M2).

## Test 3: Installationsassistent

**Resultat:** Gelungen

**Ziel:** Prüfen, ob der Assistent direkt unter der öffentlichen IP erscheint und nicht erst in einem Unterordner.

**Vorgehen:**

1. Die öffentliche IP ohne weiteren Pfad im Browser öffnen.
2. Admin-Konto und Datenbank-Angaben eintragen.
3. Die Installation starten.

**Erwartet:** Der Assistent erscheint direkt unter der IP, und die Installation wird abgeschlossen.

**Tatsächlich:** Der Assistent erschien beim Aufruf der öffentlichen IP, und die Installation konnte abgeschlossen werden.

**Fazit:** Apache zeigt direkt auf den Nextcloud-Ordner, wie im Auftrag verlangt. Keine Massnahme nötig.

## Test 4: Verbindung zur Datenbank

**Resultat:** Gelungen

**Ziel:** Prüfen, ob der Webserver die Datenbank auf dem separaten Server erreicht.

**Vorgehen:**

1. Im Assistenten MySQL/MariaDB wählen.
2. Benutzer, Passwort und Datenbankname aus der Konsole eintragen.
3. Als Host die private IP des Datenbankservers eintragen.

**Erwartet:** Nextcloud nimmt die Angaben an und richtet die Datenbank ein.

**Tatsächlich:** Nextcloud konnte mit den Angaben aus der Konsole eingerichtet werden. Ohne Verbindung zur Datenbank wäre das nicht möglich.

**Fazit:** Die Verbindung zwischen den beiden Servern funktioniert. Keine Massnahme nötig.

## Test 5: Anmeldung in Nextcloud

**Resultat:** Gelungen

**Ziel:** Prüfen, ob man sich nach der Installation anmelden kann.

**Vorgehen:**

1. Die Anmeldeseite öffnen.
2. Mit dem im Assistenten erstellten Admin-Konto anmelden.

**Erwartet:** Die Anmeldung klappt, und die Oberfläche wird geladen.

**Tatsächlich:** Die Anmeldung hat funktioniert, und die Oberfläche wurde geladen.

**Fazit:** Das Admin-Konto wurde richtig angelegt. Keine Massnahme nötig.

## Test 6: Daten übertragen

**Resultat:** Gelungen

**Ziel:** Prüfen, ob Nextcloud Dateien speichern und wieder anzeigen kann.

**Vorgehen:**

1. Eine Testdatei hochladen.
2. Prüfen, ob sie in der Dateiliste erscheint und sich öffnen lässt.

**Erwartet:** Die Datei wird ohne Fehler hochgeladen und ist danach verfügbar.

**Tatsächlich:** Dateien konnten übertragen werden und waren danach in Nextcloud verfügbar.

**Fazit:** Die Hauptfunktion von Nextcloud funktioniert. Keine Massnahme nötig.

## Test 7: Gruppencall

**Resultat:** Gelungen

**Ziel:** Prüfen, ob mehrere Personen die Umgebung gleichzeitig nutzen können.

**Vorgehen:**

1. In Nextcloud einen Call starten.
2. Weitere Personen treten dem gleichen Call bei.

**Erwartet:** Alle Personen sind gleichzeitig im Call.

**Tatsächlich:** Mehrere Personen konnten gleichzeitig am gleichen Call teilnehmen.

**Fazit:** Die Umgebung funktioniert auch mit mehreren Personen. Keine Massnahme nötig.

## Test 8: Zugriff auf Dateien ohne Login

**Resultat:** Nicht gelungen

**Ziel:** Prüfen, ob hochgeladene Dateien ohne Anmeldung geschützt sind.

**Vorgehen:**

1. Eine ungefährliche Testdatei hochladen.
2. Ein privates Browserfenster öffnen, damit man nicht angemeldet ist.
3. `https://<IP>/data/<Benutzer>/files/<Datei>` aufrufen.

**Erwartet:** Der Zugriff wird verweigert, und der Inhalt ist nicht sichtbar.

**Tatsächlich:** Der Schutz hat nicht funktioniert: Die Datei war ohne Login abrufbar.

**Fazit:** Das ist eine Sicherheitslücke. Apache beachtet die Schutzdatei `.htaccess` von Nextcloud nicht, weil `AllowOverride All` in der Konfiguration fehlt. Bis zur Behebung dürfen nur Testdateien hochgeladen werden (Massnahme M1).

## Test 9: Datenbank von aussen gesperrt

**Resultat:** Offen

**Ziel:** Prüfen, ob die Datenbank wirklich nur intern erreichbar ist.

**Vorgehen:**

1. In der AWS-Konsole die öffentliche IP des Datenbankservers nachschauen.
2. Vom eigenen Computer aus `nc -zv -w 5 <öffentliche-DB-IP> 3306` ausführen.

**Erwartet:** Es kommt keine Verbindung zustande (Timeout), weil nur der Webserver auf Port 3306 zugreifen darf.

**Tatsächlich:** **TODO:** Test durchführen und Resultat eintragen.

**Fazit:** **TODO:** Fazit nach dem Test eintragen.

## Massnahmen

| Nr. | Problem | Massnahme | Status |
|---|---|---|---|
| M1 | Dateien sind ohne Login abrufbar (Test 8) | `AllowOverride All` für `/var/www/nextcloud/` in Apache setzen und Test 8 wiederholen | Nicht umgesetzt |
| M2 | Browser warnt vor dem Zertifikat (Test 2) | Eigene Domain und ein offizielles Zertifikat einrichten, zum Beispiel von Let's Encrypt | Nicht umgesetzt, für die Testumgebung nicht nötig |

*Tabelle 2: Massnahmen aus den Tests.*

## Gesamtfazit

Von den acht durchgeführten Tests sind sieben gelungen. Das Skript baut eine funktionierende Nextcloud mit separater Datenbank auf, und Installation, Anmeldung, Datei-Upload und Gruppencall funktionieren.

Test 8 hat eine Sicherheitslücke gezeigt: Hochgeladene Dateien sind ohne Login abrufbar. Die Umgebung eignet sich deshalb zum Testen, aber noch nicht für echte Daten. Vor einem echten Betrieb müssten die Massnahmen M1 und M2 umgesetzt werden.

Test 9 ist noch offen.
