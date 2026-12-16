# Erklärung des Skripts `deploy_nextcloud.sh`

Das Skript baut unsere Nextcloud-Umgebung in AWS automatisch auf. Es erstellt zwei Server: einen Webserver mit Nextcloud und einen separaten Datenbankserver. Am Ende zeigt es die Adresse und die Zugangsdaten an.

Zurück zur [Anleitung im README](README.md) | [Zum Skript](deploy_nextcloud.sh)

## Inhaltsverzeichnis

- [Ablauf als Pseudocode](#ablauf-als-pseudocode)
- [Wichtige Begriffe](#wichtige-begriffe)
- [1. Eingaben einlesen](#1-eingaben-einlesen)
- [2. Namen und Passwörter festlegen](#2-namen-und-passwörter-festlegen)
- [3. Hilfsfunktionen](#3-hilfsfunktionen)
- [4. Betriebssystem und Netzwerk suchen](#4-betriebssystem-und-netzwerk-suchen)
- [5. Firewall-Regeln erstellen](#5-firewall-regeln-erstellen)
- [6. Datenbankserver starten](#6-datenbankserver-starten)
- [7. Webserver starten](#7-webserver-starten)
- [8. Warten, bis alles bereit ist](#8-warten-bis-alles-bereit-ist)
- [9. Zugangsdaten ausgeben](#9-zugangsdaten-ausgeben)
- [Bekannte Einschränkungen](#bekannte-einschränkungen)

## Ablauf als Pseudocode

```text
START
    Bei einem Fehler: Skript abbrechen

    AWS-Zugangsdaten, Region und Key-Pair einlesen
    Namen festlegen und zufällige Passwörter erzeugen

    Neustes Ubuntu-24.04-Image suchen
    Standard-Netzwerk (VPC) suchen

    Firewall für Webserver und Datenbank erstellen
        Webserver: Ports 22, 80 und 443 für alle öffnen
        Datenbank: Port 3306 nur für den Webserver öffnen

    Datenbankserver starten
        MariaDB installieren, Datenbank und Benutzer anlegen
    Private IP des Datenbankservers abfragen

    Webserver starten
        Apache und PHP installieren, Nextcloud herunterladen
    Öffentliche IP des Webservers abfragen

    SOLANGE AWS die Server noch prüft
        Animation anzeigen

    SOLANGE die Webseite nicht antwortet UND die Wartezeit nicht abgelaufen ist
        Alle 3 Sekunden erneut versuchen

    Adresse und Zugangsdaten ausgeben
ENDE
```

## Wichtige Begriffe

| Begriff | Bedeutung |
|---|---|
| AWS CLI | Programm, mit dem man AWS über die Kommandozeile steuert (Befehle mit `aws ...`) |
| EC2-Instanz | Virtueller Server in der AWS-Cloud |
| AMI | Vorlage mit dem Betriebssystem, aus der ein Server erstellt wird |
| VPC | Privates Netzwerk in AWS, in dem unsere Server laufen |
| Security Group | Firewall, die festlegt, wer auf welchen Port zugreifen darf |
| Cloud-Init | Anleitung, die ein neuer Server beim ersten Start selbst ausführt |

## 1. Eingaben einlesen

*Zeilen 1 bis 18*

`set -e` sorgt dafür, dass das Skript bei einem Fehler abbricht und nicht einfach weiterläuft.

Danach fragt das Skript mit `read` nach den drei AWS-Zugangsdaten, der Region und einem Key-Pair. Wer bei der Region nur Enter drückt, erhält automatisch `us-east-1`. Das Key-Pair braucht es nur für einen SSH-Zugriff und darf leer bleiben.

Mit `export` werden die Zugangsdaten an die AWS CLI weitergegeben. Das Skript speichert sie nicht in einer Datei.

## 2. Namen und Passwörter festlegen

*Zeilen 20 bis 31*

`RUN_ID` enthält die aktuelle Zeit als Zahl. Sie wird an die Namen der Security Groups angehängt, damit man das Skript mehrmals ausführen kann, ohne dass ein Name doppelt vorkommt.

Die Passwörter bestehen aus einem festen Anfang, zum Beispiel `NcPass_`, und 14 zufälligen Zeichen. So steht kein Passwort fest im Code, und jede Ausführung erhält neue.

## 3. Hilfsfunktionen

*Zeilen 33 bis 80*

Diese Funktionen werden hier nur definiert und erst später in Schritt 8 benutzt.

- **`spinner_while_running`** zeigt eine drehende Animation, solange ein Befehl im Hintergrund läuft. Danach erscheint ein grünes Häkchen.
- **`wait_for_nextcloud_ready`** ruft die Webseite alle paar Sekunden über HTTPS und HTTP auf. Enthält die Antwort ein passendes Wort, zum Beispiel `nextcloud`, gilt die Seite als bereit. Die Wartezeit ist auf 420 Sekunden eingestellt.

## 4. Betriebssystem und Netzwerk suchen

*Zeilen 82 bis 93*

Das Skript sucht das neuste offizielle Image von Ubuntu 24.04 und speichert dessen ID in `AMI_ID`. Danach sucht es das Standard-Netzwerk des AWS-Kontos und speichert dessen ID in `VPC_ID`.

## 5. Firewall-Regeln erstellen

*Zeilen 95 bis 114, Anzeige `[1/5]`*

Das Skript erstellt zwei Security Groups und öffnet nur die benötigten Ports:

| Server | Port | Zweck | Zugriff von |
|---|---|---|---|
| Webserver | 22 | SSH | überall |
| Webserver | 80 | HTTP | überall |
| Webserver | 443 | HTTPS | überall |
| Datenbank | 3306 | MariaDB | nur Webserver |

Bei der Datenbank ist keine IP-Adresse eingetragen, sondern die Security Group des Webservers. Dadurch kommt niemand direkt aus dem Internet auf die Datenbank.

## 6. Datenbankserver starten

*Zeilen 116 bis 152, Anzeige `[2/5]`*

Das Skript schreibt zuerst eine Cloud-Init-Datei. Darin steht, was der neue Server beim ersten Start tun soll:

1. MariaDB installieren.
2. Verbindungen von anderen Servern erlauben (`bind-address = 0.0.0.0`). Die Firewall lässt trotzdem nur den Webserver durch.
3. Ein Passwort für den Datenbank-Administrator `root` setzen.
4. Die Datenbank `nextcloud_db` erstellen.
5. Den Benutzer `nc_user` erstellen und ihm Rechte auf diese Datenbank geben.

Danach startet das Skript den Server mit `aws ec2 run-instances` und gibt ihm die Datei mit. Sobald er läuft, fragt es die private IP ab. Diese braucht man später im Installationsassistenten.

## 7. Webserver starten

*Zeilen 154 bis 202, Anzeige `[3/5]`*

Auch der Webserver erhält eine Cloud-Init-Datei. Er führt diese Schritte aus:

1. Apache, PHP 8.3 und die nötigen PHP-Erweiterungen installieren.
2. Das Nextcloud-Archiv herunterladen und nach `/var/www/` entpacken.
3. Die Dateien dem Benutzer `www-data` geben, unter dem Apache läuft.
4. Den Startordner von Apache auf `/var/www/nextcloud/` ändern. Deshalb erscheint Nextcloud direkt unter der IP und nicht unter `/nextcloud`.
5. HTTPS mit einem selbst signierten Zertifikat einschalten.
6. Apache neu starten.

Nach dem Startbefehl löscht das Skript beide temporären Cloud-Init-Dateien vom eigenen Computer, weil darin Passwörter stehen. Danach fragt es die öffentliche IP des Webservers ab.

## 8. Warten, bis alles bereit ist

*Zeilen 204 bis 209, Anzeige `[4/5]`*

Ein gestarteter Server ist noch nicht fertig eingerichtet. Das Skript wartet deshalb zweimal:

1. bis AWS meldet, dass beide Server die Statusprüfung bestanden haben,
2. bis die Webseite antwortet.

Das `&` am Zeilenende startet den Befehl im Hintergrund, damit gleichzeitig die Animation laufen kann.

## 9. Zugangsdaten ausgeben

*Zeilen 211 bis 230, Anzeige `[5/5]`*

Zum Schluss zeigt das Skript alles an, was man für die Einrichtung braucht:

| Ausgabe | Wofür man sie braucht |
|---|---|
| Web-URL | Nextcloud im Browser öffnen |
| DB Private IP | Datenbank-Host im Assistenten |
| Datenbankname, DB-Benutzer, DB-Passwort | Datenbankverbindung im Assistenten |
| Nextcloud Admin, Admin-Passwort | Vorschlag für das Admin-Konto |
| DB Root-Passwort | Verwaltung der Datenbank, im Assistenten nicht nötig |
| Instanz-IDs | Server in AWS wiederfinden |

Das Admin-Konto existiert zu diesem Zeitpunkt noch nicht. Man legt es im Installationsassistenten selbst an und kann dafür die vorgeschlagenen Daten verwenden.

## Bekannte Einschränkungen

- **Dateien ohne Login abrufbar:** Apache beachtet die Schutzdatei `.htaccess` von Nextcloud nicht. Hochgeladene Dateien sind deshalb über `/data/` erreichbar. Die Lösung wäre `AllowOverride All` in der Apache-Konfiguration.
- **Abbruch beim Warten:** Schlägt das Warten in Schritt 8 fehl, beendet `set -e` das Skript sofort. Die Zugangsdaten werden dann nicht angezeigt, die Server laufen aber weiter.
- **Zertifikatswarnung:** Das Zertifikat ist selbst signiert, deshalb warnt der Browser beim ersten Aufruf.
- **Kein automatisches Aufräumen:** Die Server und Security Groups muss man nach dem Testen selbst in AWS löschen.
