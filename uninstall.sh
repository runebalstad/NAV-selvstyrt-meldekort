#!/bin/bash
# Avinstallerer NAV-meldekort-automatikk:
#   - deaktiverer og fjerner systemd-timeren
#   - fjerner skriptene fra ~/.local/bin
# State-filer og miljøvariabler beholdes, med mindre du kjører med --purge.
set -euo pipefail

systemctl --user disable --now nav-meldekort-check.timer 2>/dev/null || true

rm -f "$HOME/.local/bin/nav-meldekort-agent.sh" \
      "$HOME/.local/bin/nav-meldekort-check.sh" \
      "$HOME/.local/bin/nav-meldekort-fire.sh"
rm -f "$HOME/.config/systemd/user/nav-meldekort-check.service" \
      "$HOME/.config/systemd/user/nav-meldekort-check.timer"
systemctl --user daemon-reload

echo "Timer deaktivert; skript og systemd-enheter fjernet."

if [ "${1:-}" = "--purge" ]; then
  rm -rf "$HOME/.local/state/nav-meldekort"
  echo "State-katalog (inkludert konfigfil env med telefon-variabler) fjernet."
else
  echo "Beholdt (slett selv, eller kjør på nytt med --purge):"
  echo "  ~/.local/state/nav-meldekort/  (next-due, check.log, prompt, env-konfig, test/)"
fi
