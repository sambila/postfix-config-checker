# Postfix Configuration Checker

Ein einfaches Bash-Skript zur schnellen Überprüfung der Postfix-Konfiguration auf Linux-Systemen.

## Beschreibung

Dieses Skript führt eine grundlegende Diagnose der Postfix-Mail-Server-Konfiguration durch und erstellt einen übersichtlichen Report. Es überprüft:

- **Konfigurationsdateien**: Existenz von `main.cf` und `master.cf`
- **Syntax-Validierung**: Führt `postfix check` aus
- **Wichtige Parameter**: Zeigt zentrale Konfigurationswerte an
- **Service-Status**: Überprüft, ob Postfix aktiv läuft

## Installation

1. Skript herunterladen:
   ```bash
   curl -O https://raw.githubusercontent.com/sambila/postfix-config-checker/main/check_postfix_config.sh
   ```

2. Ausführbar machen:
   ```bash
   chmod +x check_postfix_config.sh
   ```

## Verwendung

```bash
# Als Root oder mit sudo ausführen (für vollständige Diagnose)
sudo ./check_postfix_config.sh
```

### Beispiel-Output

```
=== Postfix Konfigurations-Report ===

✔ Hauptkonfiguration (/etc/postfix/main.cf) gefunden.
✔ Master-Konfiguration (/etc/postfix/master.cf) gefunden.

→ Syntax-Check:
Keine Fehler gefunden.

→ Wichtige Parameter:
  myhostname:                         mail.example.com
  mydomain:                          example.com
  myorigin:                          $mydomain
  mydestination:                     $myhostname, localhost
  relayhost:                         [smtp.provider.com]:587
  inet_interfaces:                   all
  smtpd_recipient_restrictions:      permit_mynetworks, reject

→ Postfix Dienststatus:
✔ Postfix läuft.

=== Ende des Reports ===
```

## Systemanforderungen

- **Betriebssystem**: Linux mit systemd
- **Software**: Postfix installiert
- **Berechtigungen**: Root-Zugriff für vollständige Funktionalität

## Überprüfte Parameter

Das Skript zeigt folgende Postfix-Parameter an:

- `myhostname` - Hostname des Mail-Servers
- `mydomain` - Domain des Mail-Servers
- `myorigin` - Absender-Domain für ausgehende Mails
- `mydestination` - Domains für lokale Zustellung
- `relayhost` - SMTP-Relay für ausgehende Mails
- `inet_interfaces` - Netzwerk-Interfaces
- `smtpd_recipient_restrictions` - Empfänger-Beschränkungen

## Lizenz

MIT License - siehe [LICENSE](LICENSE) für Details.

## Beitragen

Beiträge sind willkommen! Bitte erstelle einen Pull Request oder öffne ein Issue.
