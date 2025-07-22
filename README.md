# Postfix Configuration Checker

Ein intelligentes Bash-Skript zur **domain-spezifischen** Überprüfung der Postfix-Konfiguration auf Linux-Systemen.

## Beschreibung

Dieses erweiterte Skript führt eine umfassende, domain-spezifische Analyse der Postfix-Mail-Server-Konfiguration durch. Es **fragt nach Ihrer Domain** und überprüft dann gezielt, ob alle Konfigurationsparameter perfekt zu Ihrer Domain passen.

### Neue Funktionen:

- **Domain-Eingabe**: Fragt nach Ihrer spezifischen Domain
- **Intelligente Analyse**: Überprüft alle Parameter gegen Ihre Domain
- **Konkrete Empfehlungen**: Zeigt exakte Konfigurationsvorschläge
- **DNS-Validierung**: Überprüft MX-Records (falls `dig` verfügbar)
- **Service-Management**: Prüft Autostart-Konfiguration

## Was wird überprüft:

### ✅ Konfigurationsdateien
- Existenz von `main.cf` und `master.cf`
- Syntax-Validierung mit `postfix check`

### 🎯 Domain-spezifische Parameter
- **myhostname**: Passt zur eingegebenen Domain?
- **mydomain**: Stimmt exakt mit Ihrer Domain überein?
- **myorigin**: Korrekte Absender-Konfiguration?
- **mydestination**: Enthält Ihre Domain für lokale Zustellung?
- **inet_interfaces**: Richtig für Mail-Server konfiguriert?
- **relayhost**: Externe SMTP-Konfiguration erkannt

### 🔍 System-Checks
- Service-Status (läuft/gestoppt)
- Autostart-Konfiguration
- DNS MX-Record Validierung

## Installation

```bash
curl -O https://raw.githubusercontent.com/sambila/postfix-config-checker/main/check_postfix_config.sh
chmod +x check_postfix_config.sh
```

## Verwendung

```bash
# Als Root oder mit sudo ausführen
sudo ./check_postfix_config.sh
```

Das Skript fragt Sie nach Ihrer Domain (z.B. `example.com`) und analysiert dann die gesamte Konfiguration darauf.

## Beispiel-Session

```
=== Postfix Domain-spezifische Konfigurations-Analyse ===

Bitte geben Sie Ihre Domain ein (z.B. example.com): meinedomain.de
→ Analysiere Konfiguration für Domain: meinedomain.de

--- Konfigurationsdateien ---
✔ Hauptkonfiguration (/etc/postfix/main.cf) gefunden
✔ Master-Konfiguration (/etc/postfix/master.cf) gefunden

--- Syntax-Validierung ---
✔ Keine Syntax-Fehler gefunden

--- Domain-spezifische Konfigurationsprüfung ---
✔ myhostname (mail.meinedomain.de) passt zur Domain
✔ mydomain (meinedomain.de) stimmt mit Ihrer Domain überein  
✔ myorigin ($mydomain → meinedomain.de) ist korrekt
⚠ mydestination (localhost) enthält NICHT meinedomain.de
  → Empfehlung: mydestination = $myhostname, localhost.meinedomain.de, localhost, meinedomain.de
✔ inet_interfaces = all (Mail-Server Konfiguration)
ℹ Kein relayhost gesetzt (direkter Mail-Versand)

--- Service-Status ---
✔ Postfix-Service läuft
⚠ Postfix startet NICHT automatisch beim Boot
  → Befehl: sudo systemctl enable postfix

--- DNS-Validierung (falls verfügbar) ---
✔ MX-Record für meinedomain.de gefunden:
    10 mail.meinedomain.de.

--- Zusammenfassung ---
Domain: meinedomain.de
Status: Prüfung abgeschlossen
Hinweis: Testen Sie die Konfiguration mit 'echo test | mail -s Test user@meinedomain.de'
```

## Status-Symbole

- **✔** - Alles korrekt konfiguriert
- **⚠** - Warnung: Sollte angepasst werden
- **✖** - Fehler: Muss korrigiert werden  
- **ℹ** - Information: Zur Kenntnis

## Empfohlene Fixes

Das Skript gibt konkrete Konfigurationsempfehlungen wie:

```bash
# Beispiel-Ausgabe bei Problemen:
⚠ mydomain (falsche.domain) stimmt NICHT mit ihredomain.com überein
  → Empfehlung: mydomain = ihredomain.com

✖ myhostname nicht gesetzt  
  → Empfehlung: myhostname = mail.ihredomain.com
```

## Systemanforderungen

- **Linux** mit systemd
- **Postfix** installiert
- **Root-Berechtigung** für vollständige Analyse
- **dig-Tool** optional für DNS-Checks

## Warum domain-spezifisch?

Viele Postfix-Probleme entstehen durch inkonsistente Domain-Konfiguration. Dieses Skript:

1. **Erkennt Mismatch** zwischen eingegebener und konfigurierter Domain
2. **Zeigt konkrete Lösungen** statt allgemeiner Tipps
3. **Validiert DNS-Setup** für die spezifische Domain
4. **Gibt exakte Kommandos** für Korrekturen

## Lizenz

MIT License - siehe [LICENSE](LICENSE) für Details.

## Beitragen

Verbesserungsvorschläge sind willkommen! Bitte erstelle einen Pull Request oder öffne ein Issue.
