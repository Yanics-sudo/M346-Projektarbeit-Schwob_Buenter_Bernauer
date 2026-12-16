# M346-Projektarbeit-Schwob_Buenter_Bernauer

Diese Projektarbeit wurde im Modul 346 von Yanic Schwob, Janis Bünter und Joel Bernauer durchgeführt.
Dieses Repository enthält die Konfigurationsdateien, Automatisierungsskripte sowie die Dokumentation für unser Projekt im Modul 346 (Cloudlösungen konzipieren und realisieren)

Wir setzen Nextcloud über das Archiv auf. Das Ganze läuft als Infrastructure as Code (IaC), damit man es in der Cloud sauber und reproduzierbar hochziehen kann. Der Webserver und die Datenbank laufen auf getrennten Servern, und die DB ist nur über eine interne IP erreichbar.

## Anleitung zur Inbetriebnahme

### AWS CLI Tokens kopieren aus dem AWS Learner Lab
Um das Projekt fehlerfrei in Betrieb zu nehmen folgende Schritte der Reihenfolge nach ausführen:

1. https://awsacademy.instructure.com/login/canvas öffnen und sich mit dem User Account anmelden
2. Auf dem Dashboard das AWS Academy Learner Lab öffnen, Modules anklicken, dort Launch AWS Academy Learner Lab öffnen.
3. Start Lab drücken und warten bis die LED bei AWS Grün ist.
4. Bei AWS Details, Cloud Access, AWS CLI: show anklicken
5. AWS Tokens einzeln kopieren

### Skript in Linux oder Windows mit WSL Ubuntu in Betrieb nehmen
1. WSL starten und das Repository klonen (`git clone <REPOSITORY-URL>` und in den Ordner wechseln) oder den Inhalt des Skriptes `deploy_nextcloud.sh` einfügen.
2. Falls keine Rechte zum Ausführen -> `chmod +x deploy_nextcloud.sh`
3. Skript mit `./deploy_nextcloud.sh` starten und die drei Tokens nacheinander in die Konsole kopieren
4. Region einstellen (`us-east-1`) und Key-Pairs mit Enter überspringen

Danach läuft das Skript durch und gibt am Ende alle IPs, User und Passwörter aus.

### Nextcloud im Browser einrichten
1. Die ausgegebene Web-URL (`https://<WEB_PUBLIC_IP>`) im Browser öffnen und die Zertifikatswarnung bestätigen.
2. Im Installationsassistenten Admin-Benutzer und Passwort festlegen und unten bei **Speicher & Datenbank** auf **MySQL/MariaDB** wechseln.
3. Die ausgegebenen Datenbank-Daten (`nextcloud_db`, `nc_user`, DB-Passwort sowie die **DB Private IP** als Host) eintragen und die Installation abschliessen.

Viel Spass mit Nextcloud
