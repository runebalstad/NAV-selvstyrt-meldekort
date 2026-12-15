#!/bin/bash
# TEST-versjon av check.sh: leser test/next-due og fyrer test-flyten når datoen er nådd.
set -euo pipefail
DIR="${NAV_MELDEKORT_TEST_DIR:-$HOME/.local/state/nav-meldekort/test}"
DUE_FILE="$DIR/next-due"
LOG="$DIR/check.log"

echo "$(date '+%Y-%m-%d %H:%M:%S') TEST-check" >>"$LOG"
[ -f "$DUE_FILE" ] || exit 0
due=$(tr -d '[:space:]' <"$DUE_FILE")
[[ "$due" =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}$ ]] || exit 0
today=$(date +%Y-%m-%d)
if [[ "$today" < "$due" ]]; then
  echo "  ikke forfalt (neste: $due)" >>"$LOG"
  exit 0
fi
echo "  FORFALT – fyrer av TEST-automatikk" >>"$LOG"
exec "$DIR/nav-meldekort-test-fire.sh"
