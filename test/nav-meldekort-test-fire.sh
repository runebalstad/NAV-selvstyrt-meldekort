#!/bin/bash
# TEST-versjon av fire.sh: varsler, åpner mock-siden (valgfritt på telefonen), starter test-agent.
set -uo pipefail
DIR="${NAV_MELDEKORT_TEST_DIR:-$HOME/.local/state/nav-meldekort/test}"
DEVICE_ID="${KDECONNECT_DEVICE_ID:-}"   # valgfritt: mocken må da være tilgjengelig fra telefonen
TEST_URL="${NAV_MELDEKORT_TEST_URL:-http://127.0.0.1:8765/meldekort.html}"
TEST_AGENT="$DIR/nav-meldekort-test-agent.sh"

if [ -n "$DEVICE_ID" ]; then
  kdeconnect-cli -d "$DEVICE_ID" --share "$TEST_URL" >/dev/null 2>&1 || true
fi

omarchy notification send -g 󰢌 -u normal \
  "TEST: Nav-meldekort-automatikk" \
  "Dette er en test mot en lokal mock-side. Agenten starter nå." \
  --action "Start test-agent" "$TEST_AGENT" >/dev/null 2>&1 || true

nohup "$TEST_AGENT" >/dev/null 2>&1 & disown
