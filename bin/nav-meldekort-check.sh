#!/bin/bash
# Sjekker daglig om et NAV-meldekort er forfalt (dato i next-due-filen).
set -euo pipefail

# Valgfri konfigfil – leses av alle skript, fungerer både for systemd-timer og manuelle kjøringer
CONFIG_FILE="${NAV_MELDEKORT_CONFIG:-$HOME/.local/state/nav-meldekort/env}"
# shellcheck disable=SC1090
[ -f "$CONFIG_FILE" ] && . "$CONFIG_FILE"

STATE_DIR="${NAV_MELDEKORT_STATE_DIR:-$HOME/.local/state/nav-meldekort}"

DUE_FILE="$STATE_DIR/next-due"
LOG="$STATE_DIR/check.log"

# Distro-navn for loggen (ren informasjon; selve logikken er distro-uavhengig)
DISTRO="ukjent"
if [ -r /etc/os-release ]; then
  # shellcheck disable=SC1091
  . /etc/os-release
  DISTRO="${PRETTY_NAME:-${ID:-ukjent}}"
fi

# Hold loggen i sjakk – trim til de siste 200 linjene før vi skriver
if [ -f "$LOG" ] && [ "$(wc -l <"$LOG")" -gt 500 ]; then
  tail -n 200 "$LOG" >"$LOG.tmp" && mv "$LOG.tmp" "$LOG"
fi

# Konfigfilen kan inneholde enhets-ID og topic-navn – si ifra hvis den er for åpen.
if [ -f "$CONFIG_FILE" ]; then
  perm=$(stat -c %a "$CONFIG_FILE" 2>/dev/null || true)
  case "$perm" in
    600 | 400) ;;
    *) echo "  ADVARSEL: $CONFIG_FILE har modus $perm – bør være 600 (kun les/skriv for deg). Kjør: chmod 600 \"$CONFIG_FILE\"" >>"$LOG" ;;
  esac
fi

echo "$(date '+%Y-%m-%d %H:%M:%S') check ($DISTRO)" >>"$LOG"

[ -f "$DUE_FILE" ] || exit 0
due=$(tr -d '[:space:]' <"$DUE_FILE")
if ! [[ "$due" =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}$ ]]; then
  echo "  UGYLDIG datoformat i next-due («$due») – hopper over. Rett filen eller la agenten skrive den på nytt." >>"$LOG"
  exit 0
fi

today=$(date +%Y-%m-%d)
if [[ "$today" < "$due" ]]; then
  echo "  ikke forfalt (neste: $due)" >>"$LOG"
  exit 0
fi

echo "  FORFALT – fyrer av automatikk" >>"$LOG"
exec "${NAV_MELDEKORT_FIRE:-$HOME/.local/bin/nav-meldekort-fire.sh}"
