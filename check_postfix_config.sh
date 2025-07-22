#!/bin/bash
# Datei: check_postfix_config.sh
# Erweiterte Postfix-Konfigurationsprüfung mit Domain-spezifischer Analyse

CONFIG_FILE="/etc/postfix/main.cf"
MASTER_FILE="/etc/postfix/master.cf"

echo "=== Postfix Domain-spezifische Konfigurations-Analyse ==="
echo

# Domain-Eingabe
read -p "Bitte geben Sie Ihre Domain ein (z.B. example.com): " USER_DOMAIN
if [[ -z "$USER_DOMAIN" ]]; then
    echo "✖ Keine Domain angegeben. Abbruch."
    exit 1
fi

# Domain-Format validieren
if ! [[ "$USER_DOMAIN" =~ ^[a-zA-Z0-9][a-zA-Z0-9-]*[a-zA-Z0-9]*\.[a-zA-Z]{2,}$ ]]; then
    echo "⚠ Warnung: Domain-Format scheint ungültig zu sein."
fi

echo "→ Analysiere Konfiguration für Domain: $USER_DOMAIN"
echo

# 1. Existenz der Konfigurationsdateien prüfen
echo "--- Konfigurationsdateien ---"
if [[ -f "$CONFIG_FILE" ]]; then
    echo "✔ Hauptkonfiguration ($CONFIG_FILE) gefunden"
else
    echo "✖ Hauptkonfiguration ($CONFIG_FILE) NICHT gefunden!"
    exit 1
fi

if [[ -f "$MASTER_FILE" ]]; then
    echo "✔ Master-Konfiguration ($MASTER_FILE) gefunden"
else
    echo "✖ Master-Konfiguration ($MASTER_FILE) NICHT gefunden!"
fi
echo

# 2. Syntax-Check
echo "--- Syntax-Validierung ---"
syntax_output=$(postfix check 2>&1)
if [[ $? -eq 0 && -z "$syntax_output" ]]; then
    echo "✔ Keine Syntax-Fehler gefunden"
else
    echo "⚠ Syntax-Ausgabe:"
    echo "$syntax_output" | grep -v "unused parameter" || echo "Unbekannte Syntax-Probleme"
fi
echo

# 3. Domain-spezifische Parameter prüfen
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
        echo "  → Empfehlung: mail.$USER_DOMAIN oder smtp.$USER_DOMAIN"
    fi
else
    echo "✖ myhostname nicht gesetzt"
    echo "  → Empfehlung: myhostname = mail.$USER_DOMAIN"
fi

# mydomain prüfen
if [[ -n "$mydomain" ]]; then
    if [[ "$mydomain" == "$USER_DOMAIN" ]]; then
        echo "✔ mydomain ($mydomain) stimmt mit Ihrer Domain überein"
    else
        echo "⚠ mydomain ($mydomain) stimmt NICHT mit $USER_DOMAIN überein"
        echo "  → Empfehlung: mydomain = $USER_DOMAIN"
    fi
else
    echo "✖ mydomain nicht gesetzt"
    echo "  → Empfehlung: mydomain = $USER_DOMAIN"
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
        echo "  → Empfehlung: myorigin = \$mydomain"
    fi
else
    echo "✖ myorigin nicht gesetzt"
    echo "  → Empfehlung: myorigin = \$mydomain"
fi

# mydestination prüfen
if [[ -n "$mydestination" ]]; then
    if [[ "$mydestination" == *"$USER_DOMAIN"* ]]; then
        echo "✔ mydestination enthält Ihre Domain"
    else
        echo "⚠ mydestination ($mydestination) enthält NICHT $USER_DOMAIN"
        echo "  → Empfehlung: mydestination = \$myhostname, localhost.$USER_DOMAIN, localhost, $USER_DOMAIN"
    fi
else
    echo "✖ mydestination nicht gesetzt"
    echo "  → Empfehlung: mydestination = \$myhostname, localhost.\$mydomain, localhost, \$mydomain"
fi

# inet_interfaces prüfen
if [[ -n "$inet_interfaces" ]]; then
    if [[ "$inet_interfaces" == "all" ]]; then
        echo "✔ inet_interfaces = all (Mail-Server Konfiguration)"
    elif [[ "$inet_interfaces" == "loopback-only" ]]; then
        echo "⚠ inet_interfaces = loopback-only (nur lokale Mail)"
        echo "  → Hinweis: Für externen Mail-Verkehr auf 'all' setzen"
    else
        echo "ℹ inet_interfaces = $inet_interfaces (spezifische Interfaces)"
    fi
else
    echo "⚠ inet_interfaces nicht explizit gesetzt (Standard: localhost)"
    echo "  → Empfehlung: inet_interfaces = all"
fi

# relayhost prüfen
if [[ -n "$relayhost" && "$relayhost" != "" ]]; then
    echo "ℹ relayhost = $relayhost (verwendet externen SMTP-Relay)"
else
    echo "ℹ Kein relayhost gesetzt (direkter Mail-Versand)"
fi

echo

# 4. Service-Status
echo "--- Service-Status ---"
if systemctl is-active --quiet postfix; then
    echo "✔ Postfix-Service läuft"
    if systemctl is-enabled --quiet postfix; then
        echo "✔ Postfix startet automatisch beim Boot"
    else
        echo "⚠ Postfix startet NICHT automatisch beim Boot"
        echo "  → Befehl: sudo systemctl enable postfix"
    fi
else
    echo "✖ Postfix-Service läuft NICHT"
    echo "  → Befehl: sudo systemctl start postfix"
fi
echo

# 5. DNS-Check (optional, wenn dig verfügbar)
echo "--- DNS-Validierung (falls verfügbar) ---"
if command -v dig >/dev/null 2>&1; then
    mx_record=$(dig +short MX "$USER_DOMAIN" 2>/dev/null)
    if [[ -n "$mx_record" ]]; then
        echo "✔ MX-Record für $USER_DOMAIN gefunden:"
        echo "$mx_record" | sed 's/^/    /'
    else
        echo "⚠ Kein MX-Record für $USER_DOMAIN gefunden"
        echo "  → Prüfen Sie Ihre DNS-Konfiguration"
    fi
else
    echo "ℹ dig-Tool nicht verfügbar - DNS-Check übersprungen"
fi

echo
echo "--- Zusammenfassung ---"
echo "Domain: $USER_DOMAIN"
echo "Status: Prüfung abgeschlossen"
echo "Hinweis: Testen Sie die Konfiguration mit 'echo test | mail -s Test user@$USER_DOMAIN'"
echo
echo "=== Ende der Domain-spezifischen Analyse ==="
