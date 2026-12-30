# Postfix Configuration Checker

Bash-Skript, das die Postfix-Konfiguration eines Linux-Servers gegen eine eingegebene Domain prüft. Es liest `/etc/postfix/main.cf` und `master.cf`, prüft die relevanten Parameter, den Dienststatus und optional die MX-Records und gibt bei Abweichungen konkrete Vorschläge aus.

## Geprüfte Punkte

Konfigurationsdateien:

- `main.cf` und `master.cf` vorhanden
- Syntax über `postfix check`

Domainbezogene Parameter:

- `myhostname` — passt der Hostname zur Domain
- `mydomain` — stimmt der Wert mit der Domain überein
- `myorigin` — Absenderadresse plausibel
- `mydestination` — Domain für lokale Zustellung enthalten
- `inet_interfaces` — Konfiguration für einen Mailserver
- `relayhost` — gesetzt oder nicht

System:

- Läuft der Postfix-Dienst, ist er beim Booten aktiviert
- MX-Record der Domain per `dig`, falls `dig` installiert ist

## Installation

```bash
curl -O https://raw.githubusercontent.com/sambila/postfix-config-checker/main/check_postfix_config.sh
chmod +x check_postfix_config.sh
```

## Verwendung

```bash
sudo ./check_postfix_config.sh
```

Das Skript fragt nach der Domain, zum Beispiel `example.com`, und prüft dann die Konfiguration darauf. Für die vollständige Auswertung (Dateien unter `/etc/postfix`, Dienststatus) wird Root benötigt.

## Beispielausgabe

```
=== Postfix Domain-spezifische Konfigurations-Analyse ===

Bitte geben Sie Ihre Domain ein (z.B. example.com): meinedomain.de
→ Analysiere Konfiguration für Domain: meinedomain.de

--- Domain-spezifische Konfigurationsprüfung ---
✔ myhostname (mail.meinedomain.de) passt zur Domain
✔ mydomain (meinedomain.de) stimmt mit Ihrer Domain überein
⚠ mydestination (localhost) enthält NICHT meinedomain.de
  → Empfehlung: mydestination = $myhostname, localhost.meinedomain.de, localhost, meinedomain.de
⚠ Postfix startet NICHT automatisch beim Boot
  → Befehl: sudo systemctl enable postfix

--- Zusammenfassung ---
Domain: meinedomain.de
Status: Prüfung abgeschlossen
```

Die Zeichen davor: Haken heißt in Ordnung, Warndreieck heißt bitte anpassen, Kreuz heißt Fehler, i heißt Zusatzinfo.

## Voraussetzungen

- Linux mit systemd
- Postfix installiert
- Root-Rechte für die vollständige Analyse
- `dig` optional, nur für die DNS-Prüfung

## Lizenz

MIT, siehe [LICENSE](LICENSE).

## Hinweise

Das Skript ändert nichts an der Konfiguration, es liest nur und gibt Empfehlungen aus. Ein Issue oder Pull Request ist willkommen.
