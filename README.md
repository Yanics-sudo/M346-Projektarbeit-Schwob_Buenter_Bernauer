# M346-Projektarbeit-Schwob_Buenter_Bernauer
## Inhaltsverzeichnis
[Deploy Skript](deploy_nextcloud.sh)
[Erklärung des Skriptes](pseudo.code.md)

Dieses Repository enthält die Konfigurationsdateien, Automatisierungsskripte sowie die Dokumentation für unser Projekt im **Modul 346 (Cloudlösungen konzipieren und realisieren)**
In dieser Datei befinden sich die grobe Infrastruktur, die Anleitung zur Ausführung der Skripte und Testfälle. Für eine genaue Erklärung des deploy_nextcloud.sh Skriptes.

Wir setzen **Nextcloud** über das Archiv auf.  Das Ganze läuft als Infrastructure as Code (IaC), damit man es in der Cloud sauber und reproduzierbar hochziehen kann. Der Webserver und die Datenbank laufen auf getrennten Servern, und die DB ist nur über eine interne IP erreichbar.

Um das Projekt fehlerfrei Inbetriebzunehmen folgende Schritte der Reihenfolge nach ausführen:
1. https://awsacademy.instructure.com/login/canvas öffnen und sich mit dem User Account anmelden
2. Auf dem Dashboard das AWS Academy Learner Lab öffnen, Modules anklicken, dort Launch AWS Academy Learner Lab öffnen.
3. Start Lab drücken und warten bis die LED bei AWS Grün ist.
4. Bei AWS Details, Cloud Access, AWS CLI: show anklicken

## Voraussetzungen
Mögliche Voraussetzungen sind Zugriff auf eine Ubuntu CLI, egal ob WSL oder in einer VM. 
AWS-Lab mit Zugriff auf die Access-Keys
Github Befehl installiert.

## Ausführung Skript
Das Skript ist geschrieben in Bash für Ubuntu. Wir haben für dieses Projekt WSL (Windows Subsystem for Linux) gebraucht. Damit hat man eine Ubuntu CLI integriert in Windows ohne eine VM. 

Dort fügt man den Inhalt des Skriptes in eine .sh Datei ein, hier "deploy_nextcloud.sh".
Alternativ kann man das Repository von unserem öffentlichen Account klonen.
git clone https://github.com/Yanics-sudo/M346-Projektarbeit-Schwob_Buenter_Bernauer.git
Bitte beachten Sie, dass Sie dafür git installiert haben müssen.

Stellen Sie sicher, dass Sie Rechte zum Ausführen haben. -> chmod +x deploy_nextcloud.sh
Wenn Sie die Datei durch ./deploy_nextcloud.sh ausführen, fragt es nach den Keys des AWS-Labs. Diese können Sie in Schritt 4. oben finden. Beim Hineinkopieren, stellen Sie sicher, dass Sie nur die Zeichen nach dem "=" bis zum Ende des Keys hineinkopieren.
Zum Beispiel: Access_ID:
aws_access_key_id=ASIATCUXNA4FHHOV6NXA
Sie kopieren hier: ASIATCUXNA4FHHOV6NXA in das Skript hinein.
Danach fragt es nach der Region, hier us-east-1 und evtl. key-pairs.

Das Skript läuft Schritt für Schritt durch und zeigt währenddessen an, bei welchem Schritt es ist.
Am Ende des Skriptes werden die IP, der Link und die Nutzerdaten im Terminal ausgegeben. Mit einem Klick auf den Link kommt man direkt zur Seite, wo man die Daten eintragen kann.