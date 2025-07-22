#!/bin/bash
# Datei: check_postfix_config.sh
# Kurzer Bash-Skript-Report zur Überprüfung der Postfix-Konfiguration

CONFIG_FILE="/etc/postfix/main.cf"
MASTER_FILE="/etc/postfix/master.cf"

echo "=== Postfix Konfigurations-Report ==="
echo

# 1. Existenz der Konfigurationsdateien prüfen
if [[ -f "$CONFIG_FILE" ]]; then
    echo "✔ Hauptkonfiguration ($CONFIG_FILE) gefunden."
else
    echo "✖ Hauptkonfiguration ($CONFIG_FILE) NICHT gefunden!"
fi

if [[ -f "$MASTER_FILE" ]]; then
    echo "✔ Master-Konfiguration ($MASTER_FILE) gefunden."
else
    echo "✖ Master-Konfiguration ($MASTER_FILE) NICHT gefunden!"
fi

echo

# 2. Syntax-Check
echo "→ Syntax-Check:"
postfix check 2>&1 | grep -v "unused parameter" || echo "Keine Fehler gefunden."
echo

# 3. Wichtige Parameter prüfen
echo "→ Wichtige Parameter:"
for param in myhostname mydomain myorigin mydestination relayhost inet_interfaces smtpd_recipient_restrictions; do
    value=$(postconf -h "$param" 2>/dev/null)
    if [[ -n "$value" ]]; then
        printf "  %-35s %s\n" "$param:" "$value"
    else
        printf "  %-35s %s\n" "$param:" "Nicht gesetzt"
    fi
done

echo

# 4. Status von Postfix-Dienst
echo "→ Postfix Dienststatus:"
if systemctl is-active --quiet postfix; then
    echo "✔ Postfix läuft."
else
    echo "✖ Postfix läuft NICHT."
fi

echo
echo "=== Ende des Reports ==="
