# Pseudo Code Erklärung des deploy_nextcloud.sh

Das Skript beginnt mit dem Einlesen der Tokens für den AWS Zugang.

Danach erstellt es alle Variablen für User und Passwort. Die Passwörter generiert er jedes Mal neu.

Kurz darauf definiert es eine Funktion für eine Animation, danach eine Funktion, die auf das fertigstellen des Nextcloud Servers wartet, bevor die Login Daten im Terminal ausgegeben werden.

Nun werden die Sicherheitsgruppen, Portregeln und EC2 Instanzen erstellt.
Danach kommen die Cloud-Init Dateien als Text, die temporär in /tmp/nc_db_cloud_init.yaml gespeichert werden. Nach Vollendung des Skriptes werden diese wieder gelöscht.
Danach startet es die beiden Instanzen. Schlussendlich gibt es die Userdaten, Links und IPs aus. Diese werden für die Installation gebraucht.