# M346-Projektarbeit-Schwob_Buenter_Bernauer
## Inhaltsverzeichnis
- [Idee, Sinn und Zweck](#idee-sinn-und-zweck)
- [Aufgabenverteilung](#aufgabenverteilung)
- [Voraussetzungen](#voraussetzungen)
- [Installation WSL](#installation-wsl)
- [Installation AWS-CLI](#installation-aws-cli)
- [Installation Git (Optional)](#installation-git-optional)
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

Dieses Repository enthält die Konfigurationsdateien, Automatisierungsskripte sowie die Dokumentation für unser Projekt im **Modul 346 (Cloudlösungen konzipieren und realisieren)**
In dieser Datei befinden sich die grobe Infrastruktur, die Anleitung zur Ausführung der Skripte und Testfälle. Für eine genaue Erklärung des deploy_nextcloud.sh Skriptes.

Wir setzen Nextcloud über das Archiv auf. Das Ganze läuft als Infrastructure as Code (IaC), damit man es in der Cloud sauber und reproduzierbar hochziehen kann. Der Webserver und die Datenbank laufen auf getrennten Servern, und die DB ist nur über eine interne IP erreichbar.

## Idee, Sinn und Zweck
Der Sinn und Zweck dieses Projekts ist es, ein Skript zu bauen und zu dokumentieren, welches automatisiert eine Erstkonfiguration aufsetzt. Sie ist auf Reproduzierbarkeit ausgelegt.

Der Auftrag bzw. die Idee war es, eine Archiv Version von Nextcloud und einen Datenbank Server auf zwei separaten EC2-Instanzen zu installieren, diese korrekt zu konfigurieren und die nötigen Daten auszugeben, damit man nur noch die Installation per Web-Interface machen muss.

Wir haben uns also entschieden, das Skript mit 2 Cloud-Init Dateien integriert zu bauen, damit man die Cloud-Init Dateien nicht zusätzlich herunterladen muss. 

Hier folgt der grobe Skript Ablauf:
- Es erstellt 2 EC2-Instanzen
- Es speichert die beiden Cloud-Init Dateien lokal unter ```/tmp/nc_db_cloud_init.yaml``` und ```/tmp/nc_web_cloud_init.yaml```
- Es erstellt die nötigen Port-Regeln und Sicherheitsgruppen
- Es startet die beiden EC2-Instanzen mit den Cloud-Init Dateien
- Es löscht die Cloud-Init Dateien wieder
- Es wartet, bis Nextcloud funktionsbereit ist und gibt die Daten im Terminal aus

## Aufgabenverteilung
| Person | Aufgabe | Geplant | Effektiv |
|---|---|---|---|
| Janis Bünter | Skript (mithilfe von [Google Gemini](https://gemini.google.com)), Schlusskontrolle | 6 h | 8 h |
| Joel Bernauer | [Testfälle und Testprotokoll](testprotokoll.md) | 2 h | 1 h |
| Yanic Schwob | AWS-Lab, Struktur des README | 2 h | 3 h |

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

Die AWS-CLI installiert man durch folgende Befehle auf der Ubuntu CLI:
````bash
curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
unzip awscliv2.zip
sudo ./aws/install
````

Die Vollständigkeit der Installation kann mit ```aws --version``` überprüft werden.

Danach kann man durch ```aws configure``` seinen Account bzw. seine Einstellungen konfigurieren.
Mehr Infos finden Sie auf der offiziellen Dokumentation von AWS: [Dokumentation AWS-CLI](https://aws.amazon.com/de/cli/)

---

### Installation Git (Optional)
Für das einfachere Managen unseres Skriptes empfehlen wir, Git herunterzuladen.
Git kann durch 
````bash
sudo apt install -y git
````

Das überprüfen der Vollständigkeit der Installation kann durch ```git --version``` gewährleistet werden.

Danach muss man seinen Github Account mit dem Git in der Ubuntu CLI verbinden. Das geschieht durch:

````bash
git config --global user.name "Dein Name"
git config --global user.email "deine@email.ch"
````

Danach fragt es nach der Anmeldung per Weboberfläche.

Durch die Installation von Git auf der CLI kann man unser Repository einfach klonen und erweitern oder verändern. 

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

Das Skript kann man durch ```./deploy_nextcloud.sh/``` ausführen.

Es öffnet sich ein Terminal, in dem es als erstes nach den Tokens fragt.
Hier muss man die Tokens aus dem letzten Schritt kopieren.

**Dabei ist wichtig zu beachten, dass das Skript nur die Werte nach dem '=' verlangt. Auf dem Web-Interface wird etwas stehen wie: **
````
[default]
aws_access_key_id=<DEIN_ACCESS_TOKEN>
aws_secret_access_key=<DEIN_SECRET_ACCESS_KEY>
aws_session_token=<DEIN_SESSION_TOKEN>
````

Das Skript verlangt nicht die Definitionswerte, nur die Werte nach dem '=', also <DEIN_ACCESS_TOKEN>, etc.

Danach fragt es nach der Region, Standard bei unserem Lab ist 'us-east-1'. 

Die Keypair Abfrage kann man in unserem Fall leer lassen.

Dass Skript wird schlussendlich ausgeführt.

![Screenshot vom Terminal, Warteanimation während das Skript den Nextcloud Server hochfährt](https://github.com/Yanics-sudo/M346-Projektarbeit-Schwob_Buenter_Bernauer/blob/main/Bilder/warten.png)


In dem Screenshot kann man sehen, wie schlussendlich das Terminal aussieht, sobald das Skript fertig ist.
Hinweis: Das Skript gibt die Login Daten für die Installation erst aus, wenn der Nextcloud Server funktionsfähig ist.

Es folgen die IP, Datenbank User und das Datenbank Passwort.

![Schlussausgabe des Skriptes, zeigt Logindaten an](https://github.com/Yanics-sudo/M346-Projektarbeit-Schwob_Buenter_Bernauer/blob/main/Bilder/ausgabe_skript.png)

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
