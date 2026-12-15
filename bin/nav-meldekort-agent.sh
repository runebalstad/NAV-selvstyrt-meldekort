#!/bin/bash
# Starter NAV-meldekort-agenten: åpner skjemaene og fyller ut med standardsvar.
# Kalles av nav-meldekort-fire.sh eller av brukerens varselknapp.
set -euo pipefail

STATE_DIR="${NAV_MELDEKORT_STATE_DIR:-$HOME/.local/state/nav-meldekort}"
PROMPT="Les $STATE_DIR/AGENT_PROMPT.md og følg den steg for steg. Send inn dagens meldekort og arbeidssøkerbekreftelse."

# Uten --inline: åpner eget terminalvindu og returnerer umiddelbart (Omarchy).
# Kjører du noe annet enn Omarchy: bytt ut mot måten du starter pi med prompten på,
# f.eks.  exec foot -e pi -p "$PROMPT"
exec omarchy agent prompt "$PROMPT"
