# M346-Projektarbeit-Schwob_Buenter_Bernauer
Dieses Repository enthält die Konfigurationsdateien, Automatisierungsskripte sowie die Dokumentation für unser Projekt im **Modul 346 (Cloudlösungen konzipieren und realisieren)** am GBSSG

Wir setzen **Nextcloud** über das Archiv auf, also **ohne Docker** und **ohne Web Installer**. Das Ganze läuft als Infrastructure as Code (IaC), damit man es in der Cloud sauber und reproduzierbar hochziehen kann. Der Webserver und die Datenbank laufen auf getrennten Servern, und die DB ist nur über eine interne IP erreichbar.

Um das Projekt fehlerfrei Inbetriebzunehmen folgende Schritte der Reihenfolge nach ausführen:
1. https://awsacademy.instructure.com/login/canvas öffnen und sich mit dem User Account anmelden
2. Auf dem Dashboard das AWS Academy Learner Lab öffnen, Modules anklicken, dort Launch AWS Academy Learner Lab öffnen.
3. Start Lab drücken und warten bis die LED bei AWS Grün ist.
4. Bei AWS Details, Cloud Acces, AWS CLI: show anklicken und die Key's kopieren
