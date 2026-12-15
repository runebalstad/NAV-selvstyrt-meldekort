#!/bin/bash
# TEST-versjon av agent.sh – delegerer til produksjonsskriptet med test-miljø.
# Holder agent-deteksjon og terminalvalg på ett sted (bin/nav-meldekort-agent.sh).
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
STATE_DIR="${NAV_MELDEKORT_TEST_DIR:-$HOME/.local/state/nav-meldekort/test}"
mkdir -p "$STATE_DIR"

# Sørg for at test-prompten ligger i state-katalogen (oppdateres hvis repo-kopien er nyere)
if [ ! -f "$STATE_DIR/AGENT_PROMPT.md" ] || [ "$SCRIPT_DIR/AGENT_PROMPT.md" -nt "$STATE_DIR/AGENT_PROMPT.md" ]; then
  cp "$SCRIPT_DIR/AGENT_PROMPT.md" "$STATE_DIR/AGENT_PROMPT.md"
fi

export NAV_MELDEKORT_STATE_DIR="$STATE_DIR"
export NAV_MELDEKORT_PROMPT_EXTRA="${NAV_MELDEKORT_PROMPT_EXTRA:-Dette er en TEST mot en lokal mock-side – ingenting sendes til Nav.}"

exec "$SCRIPT_DIR/../bin/nav-meldekort-agent.sh"
