#!/bin/bash
# Dagens meldekort er forfalt: varsle på PC, valgfritt åpne siden på telefonen, start agent.
# Distro-uavhengig: omarchy-verktøy brukes hvis de finnes, ellers generiske
# alternativer (notify-send). Telefon-støtte: Android via KDE Connect,
# iOS og Android via ntfy.
set -uo pipefail

# Valgfri konfigfil – leses av alle skript, fungerer både for systemd-timer og manuelle kjøringer
CONFIG_FILE="${NAV_MELDEKORT_CONFIG:-$HOME/.local/state/nav-meldekort/env}"
# shellcheck disable=SC1090
[ -f "$CONFIG_FILE" ] && . "$CONFIG_FILE"

AGENT="${NAV_MELDEKORT_AGENT:-$HOME/.local/bin/nav-meldekort-agent.sh}"
MELDEKORT_URL="${NAV_MELDEKORT_URL:-https://www.nav.no/felles-meldekort/send-meldekort}"
TITLE="Nav-meldekort klar til innsending"
BODY="Meldekort + arbeidssøkerbekreftelse skal sendes. Agenten starter og venter på innlogging og din godkjenning."

# 1) Skrivebordsvarsel. Agenten startes alltid nedenfor, så ingen klikkbar handling her –
#    den ga dobbel oppstart når brukeren klikket.
if command -v omarchy >/dev/null 2>&1; then
  omarchy notification send -g 󰢌 -u normal "$TITLE" "$BODY" >/dev/null 2>&1 || true
elif command -v notify-send >/dev/null 2>&1; then
  notify-send -a nav-meldekort -u normal "$TITLE" "$BODY" >/dev/null 2>&1 || true
fi

# 2) Åpne meldekort-siden på telefonen
#    Android: KDE Connect (lokalt nettverk, krever parkoblet enhet)
if [ -n "${KDECONNECT_DEVICE_ID:-}" ] && command -v kdeconnect-cli >/dev/null 2>&1; then
  kdeconnect-cli -d "$KDECONNECT_DEVICE_ID" --share "$MELDEKORT_URL" >/dev/null 2>&1 || true
fi

#    iOS og Android: ntfy-varsling med klikkbart link ( installer ntfy-appen og
#    abonner på topic-navnet i NTFY_TOPIC; bruk et tilfeldig navn – alle som
#    kjenner det kan lese varslene, eller self-host med NTFY_SERVER).
if [ -n "${NTFY_TOPIC:-}" ] && command -v curl >/dev/null 2>&1; then
  NTFY_SERVER="${NTFY_SERVER:-https://ntfy.sh}"
  # ntfy publiseres til <server>/<topic>
  curl -fsS -X POST "${NTFY_SERVER%/}/$NTFY_TOPIC" \
    -H "Title: $TITLE" \
    -H "Click: $MELDEKORT_URL" \
    -H "Tags: clipboard" \
    -H "Priority: high" \
    -d "$BODY" >/dev/null 2>&1 || true
fi

# 3) Start agenten frakoblet (åpner terminal, fyller ut skjema, ber om innlogging)
nohup "$AGENT" >/dev/null 2>&1 & disown
