#!/bin/bash
# Dagens meldekort er forfalt: varsle på PC, valgfritt åpne siden på telefonen, start agent.
set -uo pipefail

AGENT="${NAV_MELDEKORT_AGENT:-$HOME/.local/bin/nav-meldekort-agent.sh}"
MELDEKORT_URL="https://www.nav.no/felles-meldekort/send-meldekort"
DEVICE_ID="${KDECONNECT_DEVICE_ID:-}"

# 1) Valgfritt: åpne meldekort-siden på telefonen over KDE Connect
if [ -n "$DEVICE_ID" ]; then
  kdeconnect-cli -d "$DEVICE_ID" --share "$MELDEKORT_URL" >/dev/null 2>&1 || true
fi

# 2) Skrivebordsvarsel med klikkbar handling (Omarchy; bytt til notify-send etter behov)
omarchy notification send -g 󰢌 -u normal \
  "Nav-meldekort klar til innsending" \
  "Meldekort + arbeidssøkerbekreftelse skal sendes. Agenten starter og venter på innlogging og din godkjenning." \
  --action "Start automatikk" "$AGENT" >/dev/null 2>&1 || true

# 3) Start agenten frakoblet (åpner terminal, fyller ut skjema, ber om BankID-innlogging)
nohup "$AGENT" >/dev/null 2>&1 & disown
