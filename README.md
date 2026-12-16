# M346-Projektarbeit-Schwob_Buenter_Bernauer
## Inhaltsverzeichnis
- [Idee, Sinn und Zweck](#idee-sinn-und-zweck)
- [Aufgabenverteilung](#aufgabenverteilung)
- [Voraussetzungen](#voraussetzungen)
- [Installation WSL](#installation-wsl)
- [Installation AWS-CLI](#installation-aws-cli)
- [Installation des Skriptes](#installation-des-skriptes)
- [Anleitung zur Inbetriebnahme](#anleitung-zur-inbetriebnahme)
- [Ausführung Skript](#ausführung-skript)
- [Installation Nextcloud](#installation-nextcloud)


## Weitere wichtige Dateien
- [Deploy Skript](deploy_nextcloud.sh)
- [Erklärung des Skriptes](pseudo.code.md)
- [Testfälle und Testprotokolle](testprotokoll.md)
- Alle Bilder sind in ./Bilder abgelegt
  
---

Diese Projektarbeit wurde im Modul 346 von Yanic Schwob, Janis Bünter und Joel Bernauer durchgeführt.
Dieses Repository enthält das Automatisierungsskript sowie die Dokumentation für unser Projekt im Modul 346 (Cloudlösungen konzipieren und realisieren)

Wir setzen Nextcloud über das Archiv auf. Das Ganze läuft als Infrastructure as Code (IaC), damit man es in der Cloud sauber und reproduzierbar hochziehen kann. Der Webserver und die Datenbank laufen auf getrennten Servern, und die DB ist nur über eine interne IP erreichbar.

## Idee, Sinn und Zweck
Der Sinn und Zweck dieses Projekts ist es, ein Skript zu bauen und zu dokumentieren, welches automatisiert eine Erstkonfiguration aufsetzt. Sie ist auf Reproduzierbarkeit ausgelegt.

## Architektur

```mermaid
flowchart LR
    U[Benutzer] -->|HTTP 80 / HTTPS 443| W[Webserver<br>Apache, PHP, Nextcloud]
    W -->|Port 3306, private IP| D[(MariaDB<br>separater Server)]
```

*Abbildung 1: Nur der Webserver darf auf die Datenbank zugreifen.*

| Server | Port | Zugriff von |
|---|---|---|
| Webserver | 22 (SSH), 80 (HTTP), 443 (HTTPS) | überall |
| Datenbank | 3306 (MariaDB) | nur Webserver |

*Tabelle 1: Offene Ports.*

Der Auftrag bzw. die Idee war es, eine Archiv Version von Nextcloud und einen Datenbank Server auf zwei separaten EC2-Instanzen zu installieren, diese korrekt zu konfigurieren und die nötigen Daten auszugeben, damit man nur noch die Installation per Web-Interface machen muss.

Wir haben uns also entschieden, das Skript mit 2 Cloud-Init Dateien integriert zu bauen, damit man die Cloud-Init Dateien nicht zusätzlich herunterladen muss. 

Hier folgt der grobe Skript Ablauf:
1. Sicherheitsgruppen und Port-Regeln erstellen
2. Datenbankserver mit seiner Cloud-Init-Datei starten
3. Webserver mit seiner Cloud-Init-Datei starten
4. Temporäre Cloud-Init-Dateien löschen
5. Warten, bis Nextcloud bereit ist, und die Zugangsdaten ausgeben

## Aufgabenverteilung
| Person | Aufgabe | Geplant | Effektiv |
|---|---|---|---|
| Janis Bünter | Skript (mithilfe von [Google Gemini](https://gemini.google.com)), Schlusskontrolle | 6 h | 8 h |
| Joel Bernauer | [Testfälle und Testprotokoll](testprotokoll.md) | 2 h | 1 h |
| Yanic Schwob | Ausführen und Testen des Skripts mit AWS, Verbesserungsideen am Skript umsetzen, Testen von Nextcloud, Anpassen des README bezüglich Anleitung Inbetriebnahme des Skript, Dokumentation via WSL und GUI, Verwaltung und Erstellen des Git-Labs,  | 5 h | 7 h |

*Tabelle 1: Aufgaben und Zeitaufwand, nachträglich erfasst.*

## Voraussetzungen
Für das reibungslose Ausführen unseres Skriptes empfehlen wir folgende Schritte.

### Installation WSL
WSL (Windows Subsystem for Linux) ermöglicht es, eine Linux Konsole nativ auf Windows auszuführen. Wir nutzen für unser Projekt Ubuntu.

Für die Installation muss man Powershell öffnen und folgenden Befehl eingeben:

````powershell
wsl --install ubuntu
````
Dies installiert die Ubuntu CLI, sie ist per ```wsl``` aufrufbar.

---
### Installation AWS-CLI
Die Installation stellt dem Skript die nötigen Befehle zur Verfügung, um mit dem AWS Lab zu kommunizieren. Sie erleichtern viel Arbeit und ist für Automationszwecke essenziell, da man sonst alles über das Web-UI managen müsste.

Für den nächsten Befehl ist unzip wichtig:

````bash
sudo apt update && sudo apt install -y curl unzip
````

Die AWS-CLI installiert man durch folgende Befehle auf der Ubuntu CLI:
````bash
curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
unzip awscliv2.zip
sudo ./aws/install
````

Die Vollständigkeit der Installation kann mit ```aws --version``` überprüft werden.

Danach kann man seine Einstellungen konfigurieren.
Mehr Infos finden Sie auf der offiziellen Dokumentation von AWS: [Dokumentation AWS-CLI](https://aws.amazon.com/de/cli/)


## Installation des Skriptes
Das Skript kann einfach durch 

````bash
curl -fL "https://raw.githubusercontent.com/Yanics-sudo/M346-Projektarbeit-Schwob_Buenter_Bernauer/main/deploy_nextcloud.sh" -o deploy_nextcloud.sh
````
heruntergeladen werden.

Danach muss man dem Skript Rechte zum Ausführen geben:

````bash
chmod +x deploy_nextcloud.sh
````
## Anleitung zur Inbetriebnahme
### AWS einrichten
Bevor man das Skript ausführen kann, muss man zuerst ein paar wichtige Sachen auf dem AWS Portal fertig stellen. Diese Schritte werden folgend aufgelistet:
- https://awsacademy.instructure.com/login/canvas aufrufen und sich mit seinem Account anmelden
- Über das *Dashboard* das gewünschte Lab öffnen (Hier das AWS Academy Learner Lab)
- Im Lab *Modules* auswählen
- Das Lab per Knopfdruck starten

Sobald das AWS Lab gestartet ist, kann man oben rechts auf *Details* klicken. Dort kann man sich seine AWS Tokens anzeigen lassen.
**Hier ist es wichtig, dass man diese Tokens nicht während des laufenden Betriebs des Labs herausgibt. Besser gar nie, da eine Person mit den AWS Tokens vollen Zugriff auf das Lab und somit alle Instanzen darauf hat**

Diese Tokens werden beim Ausführen des Skriptes gebraucht, da das Skript Zugriff auf das Lab braucht.

## Ausführung Skript
Soweit sollten mindestens folgende Schritte erledigt sein:
- WSL installiert
- AWS-CLI installiert
- Skript heruntergeladen
- AWS Lab gestartet

Das Skript kann man durch ```./deploy_nextcloud.sh``` ausführen.

Das Skript fragt zuerst nach den Tokens.
Hier muss man die Tokens aus dem letzten Schritt kopieren.

**Dabei ist wichtig zu beachten, dass das Skript nur die Werte nach dem '=' verlangt. Auf dem Web-Interface wird etwas stehen wie:**
````
[default]
aws_access_key_id=<DEIN_ACCESS_TOKEN>
aws_secret_access_key=<DEIN_SECRET_ACCESS_KEY>
aws_session_token=<DEIN_SESSION_TOKEN>
````

Das Skript verlangt nicht die Definitionswerte, nur die Werte nach dem '=', also <DEIN_ACCESS_TOKEN>, etc.

Danach fragt es nach der Region, Standard bei unserem Lab ist 'us-east-1'. 

Die Keypair Abfrage kann man in unserem Fall leer lassen.

Während das Skript läuft, zeigt es den aktuellen Schritt an:

![Warteanimation des Skripts](Bilder/warten.png)

*Abbildung 2: Das Skript wartet auf die AWS-Server.*

Sobald Nextcloud bereit ist, erscheinen die IP-Adressen und Zugangsdaten:

![Ausgabe nach dem Start](Bilder/ausgabe_skript.png)

*Abbildung 3: Ausgabe am Ende.*
## Installation Nextcloud
Das Skript ist fertig, nun kann man über die ausgegebene Web-URL (`https://<IP_VON_NEXTCLOUD>`) auf die Nextcloud Einrichtung zugreifen. Hier muss man nur die Daten die am Ende des Skripts im Terminal ausgegeben wurden, hineinkopieren.

| Feld im Assistenten | Was eintragen? |
|---|---|
| Admin-Benutzer und Passwort | Frei wählbar |
| Datenbank | MySQL/MariaDB |
| Datenbank-Benutzer | «DB-Benutzer» aus dem Terminal |
| Datenbank-Passwort | «DB-Passwort» aus dem Terminal |
| Datenbank-Name | «Datenbankname» aus dem Terminal |
| Datenbank-Host | «DB Private IP» aus dem Terminal |

*Tabelle 2: Angaben für den Installationsassistenten.*

## Aufräumen
Nach dem Testen in der AWS-Konsole beide EC2-Instanzen beenden und danach die zwei Security Groups löschen.
