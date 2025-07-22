#!/bin/bash
# Datei: check_postfix_config.sh
# Erweiterte Postfix-Konfigurationsprüfung mit Voraussetzungs-Check und Domain-spezifischer Analyse

CONFIG_FILE="/etc/postfix/main.cf"
MASTER_FILE="/etc/postfix/master.cf"
ISSUES_FOUND=0
WARNINGS_FOUND=0

echo "=== Postfix Domain-spezifische Konfigurations-Analyse ==="
echo

# Funktionen für bessere Lesbarkeit
check_command() {
    if command -v "$1" >/dev/null 2>&1; then
        echo "✔ $1 verfügbar"
        return 0
    else
        echo "✖ $1 NICHT verfügbar"
        return 1
    fi
}

show_fix() {
    echo "  🔧 Fix: $1"
}

# 1. Systemvoraussetzungen prüfen
echo "--- System-Voraussetzungen-Check ---"

# Root-Berechtigung prüfen
if [[ $EUID -eq 0 ]]; then
    echo "✔ Root-Berechtigung vorhanden"
else
    echo "⚠ Läuft nicht als Root - einige Prüfungen könnten eingeschränkt sein"
    show_fix "sudo ./check_postfix_config.sh"
    ((WARNINGS_FOUND++))
fi

# Postfix installiert?
if check_command "postfix"; then
    echo "✔ Postfix ist installiert"
else
    echo "✖ Postfix ist NICHT installiert!"
    show_fix "Ubuntu/Debian: sudo apt install postfix"
    show_fix "CentOS/RHEL: sudo yum install postfix"
    show_fix "Fedora: sudo dnf install postfix"
    ((ISSUES_FOUND++))
fi

# Postconf verfügbar?
if ! check_command "postconf"; then
    echo "✖ postconf-Tool nicht verfügbar"
    show_fix "Postfix-Paket neu installieren oder reparieren"
    ((ISSUES_FOUND++))
fi

# Systemctl verfügbar?
if ! check_command "systemctl"; then
    echo "⚠ systemctl nicht verfügbar - Service-Checks eingeschränkt"
    show_fix "System auf systemd-basierte Distribution aktualisieren"
    ((WARNINGS_FOUND++))
fi

# Optionale Tools
echo "→ Optionale Tools:"
if check_command "dig"; then
    echo "✔ dig verfügbar - DNS-Checks möglich"
else
    echo "ℹ dig nicht verfügbar - DNS-Checks werden übersprungen"
    show_fix "Ubuntu/Debian: sudo apt install dnsutils"
    show_fix "CentOS/RHEL: sudo yum install bind-utils"
fi

if check_command "mail"; then
    echo "✔ mail-Kommando verfügbar - Test-Mails möglich"
else
    echo "ℹ mail-Kommando nicht verfügbar"
    show_fix "Ubuntu/Debian: sudo apt install mailutils"
    show_fix "CentOS/RHEL: sudo yum install mailx"
fi

echo

# Konfigurationsdateien vor Domain-Eingabe prüfen
echo "--- Grundlegende Konfigurationsdateien ---"
config_ok=true

if [[ ! -f "$CONFIG_FILE" ]]; then
    echo "✖ Hauptkonfiguration ($CONFIG_FILE) NICHT gefunden!"
    show_fix "sudo postfix set-permissions (falls Postfix installiert)"
    show_fix "Postfix neu installieren wenn weiterhin fehlend"
    ((ISSUES_FOUND++))
    config_ok=false
else
    echo "✔ Hauptkonfiguration ($CONFIG_FILE) gefunden"
fi

if [[ ! -f "$MASTER_FILE" ]]; then
    echo "✖ Master-Konfiguration ($MASTER_FILE) NICHT gefunden!"
    show_fix "sudo postfix set-permissions"
    ((ISSUES_FOUND++))
    config_ok=false
else
    echo "✔ Master-Konfiguration ($MASTER_FILE) gefunden"
fi

echo

# Entscheidung: Weiter oder abbrechen?
if [[ $ISSUES_FOUND -gt 0 ]]; then
    echo "❌ $ISSUES_FOUND kritische Probleme gefunden!"
    echo
    echo "EMPFEHLUNG: Beheben Sie zunächst die oben genannten Probleme."
    echo "Danach führen Sie das Skript erneut aus."
    echo
    read -p "Trotzdem fortfahren? (j/N): " continue_anyway
    if [[ ! "$continue_anyway" =~ ^[jJyY]$ ]]; then
        echo "Abbruch. Beheben Sie die Probleme und starten Sie neu."
        exit 1
    fi
    echo "→ Fortfahren trotz Problemen..."
    echo
elif [[ $WARNINGS_FOUND -gt 0 ]]; then
    echo "⚠ $WARNINGS_FOUND Warnungen gefunden - Analyse ist möglich aber evtl. eingeschränkt."
    echo
fi

# Domain-Eingabe
echo "--- Domain-Konfiguration ---"
read -p "Bitte geben Sie Ihre Domain ein (z.B. example.com): " USER_DOMAIN
if [[ -z "$USER_DOMAIN" ]]; then
    echo "✖ Keine Domain angegeben. Abbruch."
    exit 1
fi

# Domain-Format validieren
if ! [[ "$USER_DOMAIN" =~ ^[a-zA-Z0-9][a-zA-Z0-9-]*[a-zA-Z0-9]*\.[a-zA-Z]{2,}$ ]]; then
    echo "⚠ Warnung: Domain-Format scheint ungültig zu sein."
    read -p "Trotzdem fortfahren? (j/N): " continue_domain
    if [[ ! "$continue_domain" =~ ^[jJyY]$ ]]; then
        echo "Bitte geben Sie eine gültige Domain ein und starten Sie neu."
        exit 1
    fi
fi

echo "✔ Analysiere Konfiguration für Domain: $USER_DOMAIN"
echo

# Nur wenn Postfix verfügbar - Syntax-Check
if command -v postfix >/dev/null 2>&1; then
    echo "--- Syntax-Validierung ---"
    syntax_output=$(postfix check 2>&1)
    if [[ $? -eq 0 && -z "$syntax_output" ]]; then
        echo "✔ Keine Syntax-Fehler gefunden"
    else
        echo "⚠ Syntax-Ausgabe:"
        echo "$syntax_output" | grep -v "unused parameter" || echo "Unbekannte Syntax-Probleme"
        show_fix "sudo postfix reload nach Konfigurationsänderungen"
    fi
    echo
fi

# Domain-spezifische Parameter prüfen (nur wenn postconf verfügbar)
if command -v postconf >/dev/null 2>&1; then
    echo "--- Domain-spezifische Konfigurationsprüfung ---"

    # Aktuelle Parameter auslesen
    myhostname=$(postconf -h myhostname 2>/dev/null)
    mydomain=$(postconf -h mydomain 2>/dev/null)
    myorigin=$(postconf -h myorigin 2>/dev/null)
    mydestination=$(postconf -h mydestination 2>/dev/null)
    relayhost=$(postconf -h relayhost 2>/dev/null)
    inet_interfaces=$(postconf -h inet_interfaces 2>/dev/null)

    # myhostname prüfen
    if [[ -n "$myhostname" ]]; then
        if [[ "$myhostname" == *"$USER_DOMAIN"* ]]; then
            echo "✔ myhostname ($myhostname) passt zur Domain"
        else
            echo "⚠ myhostname ($myhostname) passt NICHT zur Domain $USER_DOMAIN"
            show_fix "sudo postconf -e 'myhostname = mail.$USER_DOMAIN'"
        fi
    else
        echo "✖ myhostname nicht gesetzt"
        show_fix "sudo postconf -e 'myhostname = mail.$USER_DOMAIN'"
    fi

    # mydomain prüfen
    if [[ -n "$mydomain" ]]; then
        if [[ "$mydomain" == "$USER_DOMAIN" ]]; then
            echo "✔ mydomain ($mydomain) stimmt mit Ihrer Domain überein"
        else
            echo "⚠ mydomain ($mydomain) stimmt NICHT mit $USER_DOMAIN überein"
            show_fix "sudo postconf -e 'mydomain = $USER_DOMAIN'"
        fi
    else
        echo "✖ mydomain nicht gesetzt"
        show_fix "sudo postconf -e 'mydomain = $USER_DOMAIN'"
    fi

    # myorigin prüfen
    if [[ -n "$myorigin" ]]; then
        # Variablen auflösen
        resolved_origin="$myorigin"
        [[ "$myorigin" == '$mydomain' ]] && resolved_origin="$mydomain"
        [[ "$myorigin" == '$myhostname' ]] && resolved_origin="$myhostname"
        
        if [[ "$resolved_origin" == "$USER_DOMAIN" || "$resolved_origin" == *"$USER_DOMAIN"* ]]; then
            echo "✔ myorigin ($myorigin → $resolved_origin) ist korrekt"
        else
            echo "⚠ myorigin ($myorigin → $resolved_origin) sollte $USER_DOMAIN enthalten"
            show_fix "sudo postconf -e 'myorigin = \$mydomain'"
        fi
    else
        echo "✖ myorigin nicht gesetzt"
        show_fix "sudo postconf -e 'myorigin = \$mydomain'"
    fi

    # mydestination prüfen
    if [[ -n "$mydestination" ]]; then
        if [[ "$mydestination" == *"$USER_DOMAIN"* ]]; then
            echo "✔ mydestination enthält Ihre Domain"
        else
            echo "⚠ mydestination ($mydestination) enthält NICHT $USER_DOMAIN"
            show_fix "sudo postconf -e 'mydestination = \$myhostname, localhost.\$mydomain, localhost, \$mydomain'"
        fi
    else
        echo "✖ mydestination nicht gesetzt"
        show_fix "sudo postconf -e 'mydestination = \$myhostname, localhost.\$mydomain, localhost, \$mydomain'"
    fi

    # inet_interfaces prüfen
    if [[ -n "$inet_interfaces" ]]; then
        if [[ "$inet_interfaces" == "all" ]]; then
            echo "✔ inet_interfaces = all (Mail-Server Konfiguration)"
        elif [[ "$inet_interfaces" == "loopback-only" ]]; then
            echo "⚠ inet_interfaces = loopback-only (nur lokale Mail)"
            show_fix "sudo postconf -e 'inet_interfaces = all'"
            echo "    Achtung: Firewall-Ports 25, 587, 993 öffnen"
        else
            echo "ℹ inet_interfaces = $inet_interfaces (spezifische Interfaces)"
        fi
    else
        echo "⚠ inet_interfaces nicht explizit gesetzt (Standard: localhost)"
        show_fix "sudo postconf -e 'inet_interfaces = all'"
    fi

    # relayhost prüfen
    if [[ -n "$relayhost" && "$relayhost" != "" ]]; then
        echo "ℹ relayhost = $relayhost (verwendet externen SMTP-Relay)"
    else
        echo "ℹ Kein relayhost gesetzt (direkter Mail-Versand)"
        echo "  → Benötigt MX-Record und offene Ports für eingehende Mail"
    fi

    echo
fi

# Service-Status (nur wenn systemctl verfügbar)
if command -v systemctl >/dev/null 2>&1; then
    echo "--- Service-Status ---"
    if systemctl is-active --quiet postfix 2>/dev/null; then
        echo "✔ Postfix-Service läuft"
        if systemctl is-enabled --quiet postfix 2>/dev/null; then
            echo "✔ Postfix startet automatisch beim Boot"
        else
            echo "⚠ Postfix startet NICHT automatisch beim Boot"
            show_fix "sudo systemctl enable postfix"
        fi
    else
        echo "✖ Postfix-Service läuft NICHT"
        show_fix "sudo systemctl start postfix"
        show_fix "sudo systemctl enable postfix"
    fi
    echo
fi

# DNS-Check (optional, wenn dig verfügbar)
if command -v dig >/dev/null 2>&1; then
    echo "--- DNS-Validierung ---"
    mx_record=$(dig +short MX "$USER_DOMAIN" 2>/dev/null)
    if [[ -n "$mx_record" ]]; then
        echo "✔ MX-Record für $USER_DOMAIN gefunden:"
        echo "$mx_record" | sed 's/^/    /'
    else
        echo "⚠ Kein MX-Record für $USER_DOMAIN gefunden"
        show_fix "DNS-Provider: MX-Record erstellen (z.B. 10 mail.$USER_DOMAIN)"
        show_fix "A-Record für mail.$USER_DOMAIN auf Server-IP erstellen"
    fi
    echo
fi

# Finale Zusammenfassung und Empfehlungen
echo "--- Zusammenfassung und nächste Schritte ---"
echo "Domain: $USER_DOMAIN"
echo "Status: Prüfung abgeschlossen"
echo

if command -v postconf >/dev/null 2>&1; then
    echo "🔄 Nach Konfigurationsänderungen:"
    show_fix "sudo postfix reload"
    echo
fi

if command -v mail >/dev/null 2>&1; then
    echo "📧 Konfiguration testen:"
    show_fix "echo 'Test' | mail -s 'Postfix Test' user@$USER_DOMAIN"
    echo
fi

echo "📋 Log-Dateien überwachen:"
show_fix "sudo tail -f /var/log/mail.log"
show_fix "sudo tail -f /var/log/postfix.log"

echo
echo "=== Ende der Domain-spezifischen Analyse ==="
