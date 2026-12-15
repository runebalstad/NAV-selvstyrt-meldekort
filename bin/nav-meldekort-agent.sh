#!/bin/bash
# Starter kodeagenten med NAV-meldekort-instruksene.
# Finner selv en agent (pi, Claude Code, Codex, OpenCode, Gemini) og en terminal,
# eller bruker det du velger via NAV_MELDEKORT_AGENT_CMD / NAV_MELDEKORT_TERMINAL.
set -euo pipefail

STATE_DIR="${NAV_MELDEKORT_STATE_DIR:-$HOME/.local/state/nav-meldekort}"
PROMPT="Les $STATE_DIR/AGENT_PROMPT.md og følg den steg for steg. Send inn dagens meldekort og arbeidssøkerbekreftelse."

# 1) Velg agent – eksplisitt kommando vinner, ellers auto-deteksjon.
#    NAV_MELDEKORT_AGENT_CMD kan inneholde argumenter, f.eks. "pi --model x".
AGENT_CMD="${NAV_MELDEKORT_AGENT_CMD:-}"
if [ -z "$AGENT_CMD" ]; then
  for candidate in pi claude codex opencode gemini; do
    if command -v "$candidate" >/dev/null 2>&1; then
      AGENT_CMD="$candidate"
      break
    fi
  done
fi
if [ -z "$AGENT_CMD" ]; then
  echo "Fant ingen kodeagent (pi, claude, codex, opencode, gemini)." >&2
  echo "Installer pi (https://pi.dev) eller en annen, eller sett NAV_MELDEKORT_AGENT_CMD." >&2
  exit 1
fi
read -r -a AGENT_ARGS <<<"$AGENT_CMD"
AGENT_BIN="${AGENT_ARGS[0]}"

# 2) Start agenten. På Omarchy brukes den innebygde kommandoen når agenten er pi,
#    ellers startes agenten i en funnet terminal-emulator (distro-uavhengig).
if command -v omarchy >/dev/null 2>&1 && [ "$AGENT_BIN" = "pi" ]; then
  exec omarchy agent prompt "$PROMPT"
fi

find_terminal() {
  local t
  for t in kitty alacritty foot gnome-terminal konsole xterm; do
    if command -v "$t" >/dev/null 2>&1; then
      printf '%s' "$t"
      return 0
    fi
  done
  return 1
}

TERM_CMD="${NAV_MELDEKORT_TERMINAL:-}"
if [ -z "$TERM_CMD" ]; then
  TERM_CMD="$(find_terminal || true)"
fi

if [ -n "$TERM_CMD" ]; then
  case "$TERM_CMD" in
    gnome-terminal) exec gnome-terminal -- "${AGENT_ARGS[@]}" "$PROMPT" ;;
    alacritty | konsole | xterm) exec "$TERM_CMD" -e "${AGENT_ARGS[@]}" "$PROMPT" ;;
    *) exec "$TERM_CMD" "${AGENT_ARGS[@]}" "$PROMPT" ;;
  esac
fi

# Ingen terminal-emulator funnet – kjør agenten i denne sesjonen (manuell kjøring).
echo "Ingen terminal-emulator funnet; kjører agenten her." >&2
exec "${AGENT_ARGS[@]}" "$PROMPT"
