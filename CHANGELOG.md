# Changelog

Alle wichtigen Änderungen an diesem Projekt werden in dieser Datei dokumentiert.

Das Format basiert auf [Keep a Changelog](https://keepachangelog.com/de/1.0.0/),
und dieses Projekt folgt [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [2.0.0] - 2025-07-22

### Hinzugefügt
- **Domain-spezifische Analyse**: Skript fragt nach der zu prüfenden Domain
- **Intelligente Parameter-Prüfung**: Alle Postfix-Parameter werden gegen die eingegebene Domain validiert
- **Konkrete Empfehlungen**: Spezifische Konfigurationsvorschläge basierend auf der Domain
- **Status-Symbole**: Klare Kennzeichnung mit ✔, ⚠, ✖, ℹ für bessere Übersicht
- **DNS-Validierung**: Überprüfung der MX-Records für die eingegebene Domain (optional)
- **Service-Management-Check**: Prüfung ob Postfix automatisch beim Boot startet
- **Variable-Resolution**: Auflösung von Postfix-Variablen wie `$mydomain` und `$myhostname`
- **Domain-Format-Validierung**: Grundlegende Syntax-Prüfung der eingegebenen Domain
- **Test-Empfehlung**: Konkreter Mail-Test-Befehl mit der spezifischen Domain

### Geändert
- **Erweiterte Ausgabe**: Strukturierte Abschnitte mit klaren Überschriften
- **Verbesserte Fehlerbehandlung**: Bessere Behandlung fehlender Konfigurationsdateien
- **Detailliertere Syntax-Checks**: Filtert unwichtige Warnungen heraus
- **Präzisere Empfehlungen**: Domain-spezifische statt generische Vorschläge

### Verbessert
- **Benutzerfreundlichkeit**: Interaktive Domain-Eingabe
- **Ausgabe-Klarheit**: Bessere Strukturierung der Ergebnisse
- **Praktischer Nutzen**: Direkter Bezug zur tatsächlich verwendeten Domain

## [1.0.0] - 2025-07-22

### Hinzugefügt
- **Grundlegende Konfigurationsprüfung**: Überprüfung der Postfix-Hauptkonfigurationsdateien
- **Syntax-Validierung**: Ausführung von `postfix check` zur Syntax-Prüfung
- **Parameter-Anzeige**: Ausgabe wichtiger Postfix-Konfigurationsparameter
- **Service-Status**: Überprüfung ob Postfix-Service läuft
- **MIT-Lizenz**: Open-Source-Veröffentlichung
- **README**: Umfassende Dokumentation mit Installationsanleitung
- **Basis-Funktionalität**: 
  - Prüfung von `/etc/postfix/main.cf` und `/etc/postfix/master.cf`
  - Anzeige von `myhostname`, `mydomain`, `myorigin`, `mydestination`, `relayhost`, `inet_interfaces`, `smtpd_recipient_restrictions`
  - Systemd-Service-Status-Check

### Technische Details
- **Bash-Skript**: Kompatibel mit Standard-Linux-Umgebungen
- **Root-Berechtigung**: Benötigt sudo/root für vollständige Funktionalität
- **Abhängigkeiten**: Nur Standard-Tools (postfix, systemctl)

---

## Legende

- **Hinzugefügt** für neue Funktionen
- **Geändert** für Änderungen bestehender Funktionalität  
- **Veraltet** für bald zu entfernende Funktionen
- **Entfernt** für entfernte Funktionen
- **Behoben** für Bugfixes
- **Sicherheit** für sicherheitsrelevante Änderungen
- **Verbessert** für Performance- und Usability-Verbesserungen
