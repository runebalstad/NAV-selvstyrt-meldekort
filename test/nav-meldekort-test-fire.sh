#!/bin/bash
# TEST-versjon av fire.sh: varsler, åpner mock-siden på telefonen (valgfritt), starter test-agent.
# Samme distro-uavhengige varsel- og telefon-logikk som produksjonsskriptet.
set -uo pipefail

DIR="${NAV_MELDEKORT_TEST_DIR:-$HOME/.local/state/nav-meldekort/test}"
TEST_AGENT="$DIR/nav-meldekort-test-agent.sh"
TEST_URL="${NAV_MELDEKORT_TEST_URL:-http://127.0.0.1:8765/meldekort.html}"
TITLE="TEST: Nav-meldekort-automatikk"
BODY="Dette er en test mot en lokal mock-side. Agenten starter nå."

# 1) Skrivebordsvarsel med klikkbar handling der det støttes
if command -v omarchy >/dev/null 2>&1; then
  omarchy notification send -g 󰢌 -u normal "$TITLE" "$BODY" --action "Start test-agent" "$TEST_AGENT" >/dev/null 2>&1 || true
elif command -v notify-send >/dev/null 2>&1; then
  notify-send -a nav-meldekort -u normal "$TITLE" "$BODY" >/dev/null 2>&1 || true
fi

# 2) Åpne mock-siden på telefonen
#    Android: KDE Connect (krever at mock-serveren er tilgjengelig fra telefonen)
if [ -n "${KDECONNECT_DEVICE_ID:-}" ] && command -v kdeconnect-cli >/dev/null 2>&1; then
  kdeconnect-cli -d "$KDECONNECT_DEVICE_ID" --share "$TEST_URL" >/dev/null 2>&1 || true
fi

#    iOS og Android: ntfy-varsling med klikkbart link
if [ -n "${NTFY_TOPIC:-}" ] && command -v curl >/dev/null 2>&1; then
  NTFY_SERVER="${NTFY_SERVER:-https://ntfy.sh}"
  curl -fsS -X POST "$NTFY_SERVER" \
    -H "Title: $TITLE" \
    -H "Click: $TEST_URL" \
    -H "Tags: test_tube" \
    -H "Priority: high" \
    -d "$BODY" >/dev/null 2>&1 || true
fi

# 3) Start test-agenten frakoblet
nohup "$TEST_AGENT" >/dev/null 2>&1 & disown
