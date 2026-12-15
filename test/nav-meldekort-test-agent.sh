#!/bin/bash
# TEST-versjon av agent.sh – kjører mot lokal mock.
set -euo pipefail
STATE_DIR="${NAV_MELDEKORT_TEST_DIR:-$HOME/.local/state/nav-meldekort/test}"
PROMPT="Les $STATE_DIR/AGENT_PROMPT.md og følg den steg for steg. Dette er en TEST mot en lokal mock-side – ingenting sendes til Nav."

# Uten --inline: åpner eget terminalvindu og returnerer umiddelbart
exec omarchy agent prompt "$PROMPT"
