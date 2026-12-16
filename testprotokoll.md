# Testprotokoll

Mit diesen Tests haben wir geprüft, ob unsere Nextcloud-Umgebung nach dem Ausführen von `deploy_nextcloud.sh` funktioniert.

Testdatum: 16.12.2026

Testperson: Joel Bernauer

Umgebung: AWS Academy Learner Lab, Skript in Ubuntu (WSL) gestartet

Browser: Brave (hauptsächlich), Edge und Chrome

## Test 1: Skript ohne Fehler ausführen

$\color{green}{\textbf{Gelungen}}$

Das Skript lief bis zum Schluss durch und hat die Zugangsdaten in der Konsole ausgegeben.

## Test 2: HTTPS-Verbindung

$\color{green}{\textbf{Gelungen}}$

Nextcloud ist über `https://` erreichbar. Die Zertifikatswarnung im Browser ist normal, weil das Zertifikat selbst signiert ist.

## Test 3: Installationsassistent

$\color{green}{\textbf{Gelungen}}$

Der Assistent erschien beim Aufruf der öffentlichen IP und die Installation konnte abgeschlossen werden.

## Test 4: Verbindung zur Datenbank

$\color{green}{\textbf{Gelungen}}$

Nextcloud konnte mit den Angaben aus der Konsole eingerichtet werden. Ohne Verbindung zur Datenbank wäre das nicht möglich.

## Test 5: Anmeldung in Nextcloud

$\color{green}{\textbf{Gelungen}}$

Die Anmeldung hat funktioniert und die Oberfläche wurde geladen.

## Test 6: Daten übertragen

$\color{green}{\textbf{Gelungen}}$

Dateien konnten übertragen werden und waren danach in Nextcloud verfügbar.

## Test 7: Gruppencall

$\color{green}{\textbf{Gelungen}}$

Mehrere Personen konnten gleichzeitig am gleichen Call teilnehmen.

## Test 8: Zugriff auf Dateien ohne Login

$\color{red}{\textbf{Nicht gelungen}}$
## Fazit

Sieben von acht Tests sind gelungen. Das Skript stellt eine funktionierende Nextcloud mit separater Datenbank bereit. Vor einem echten Betrieb müssten noch die Sicherheitslücke aus Test 8 behoben und ein offizielles Zertifikat eingerichtet werden.
EOF
