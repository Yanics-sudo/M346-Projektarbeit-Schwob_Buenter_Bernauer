# M346-Projektarbeit-Schwob_Buenter_Bernauer

Diese Projektarbeit wurde im Modul 346 von Yanic Schwob, Janis Bünter und Joel Bernauer durchgeführt.

Dieses Repository enthält die Konfigurationsdateien, Automatisierungsskripte sowie die Dokumentation für unser Projekt im **Modul 346 (Cloudlösungen konzipieren und realisieren)**


Wir setzen **Nextcloud** über das Archiv auf. Das Ganze läuft als Infrastructure as Code (IaC), damit man es in der Cloud sauber und reproduzierbar hochziehen kann. Der Webserver und die Datenbank laufen auf getrennten Servern, und die DB ist nur über eine interne IP erreichbar.


# Anleitung zu Inbetriebnahme
**AWS CLI Tokens kopieren aus dem AWS Learner Lab**
Um das Projekt fehlerfrei Inbetriebzunehmen folgende Schritte der Reihenfolge nach ausführen:
1. https://awsacademy.instructure.com/login/canvas öffnen und sich mit dem User Account anmelden
2. Auf dem Dashboard das AWS Academy Learner Lab öffnen, Modules anklicken, dort Launch AWS Academy Learner Lab öffnen.
3. Start Lab drücken und warten bis die LED bei AWS Grün ist.
4. Bei AWS Details, Cloud Access, AWS CLI: show anklicken
5. AWC Tokens einzel kopieren

**Skript in Linux oder Windows mit WSL Ubuntu Inbetriebnehmen**

6. WSL starten und Inhalt des Skriptes deploy_full_nextcloud.sh einfügen.
7. Falls keine Rechte zum ausführen -> chmod +x deploy_nextcloud.sh
8. Tokens nacheinander in die Konsole kopieren
9. Region einstellen (us-east-1) und Key-Pairs überspringen

Danach läuft das Skript durch und gibt am Ende alle IPs, User und Passwort aus.

10. Viel Spass mit Nextcloud
