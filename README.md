# M346-Projektarbeit-Schwob_Buenter_Bernauer
Dieses Repository enthält die Konfigurationsdateien, Automatisierungsskripte sowie die Dokumentation für unser Projekt im **Modul 346 (Cloudlösungen konzipieren und realisieren)** am **GBSSG**

Wir setzen **Nextcloud** über das Archiv auf, also **ohne Docker** und **ohne Web Installer**. Das Ganze läuft als Infrastructure as Code (IaC), damit man es in der Cloud sauber und reproduzierbar hochziehen kann. Der Webserver und die Datenbank laufen auf getrennten Servern, und die DB ist nur über eine interne IP erreichbar.
