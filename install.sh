#!/bin/bash
# Installerer NAV-meldekort-automatikk for din bruker:
#   bin/     -> ~/.local/bin
#   agent/   -> ~/.local/state/nav-meldekort/AGENT_PROMPT.md
#   systemd/ -> ~/.config/systemd/user + aktiverer timeren
set -euo pipefail
SRC="$(cd "$(dirname "$0")" && pwd)"

mkdir -p "$HOME/.local/bin" "$HOME/.local/state/nav-meldekort" "$HOME/.config/systemd/user"

install -m 755 "$SRC/bin/nav-meldekort-agent.sh"  "$HOME/.local/bin/"
install -m 755 "$SRC/bin/nav-meldekort-check.sh"  "$HOME/.local/bin/"
install -m 755 "$SRC/bin/nav-meldekort-fire.sh"   "$HOME/.local/bin/"
install -m 644 "$SRC/agent/AGENT_PROMPT.md"       "$HOME/.local/state/nav-meldekort/AGENT_PROMPT.md"
install -m 644 "$SRC/systemd/nav-meldekort-check.service" "$HOME/.config/systemd/user/"
install -m 644 "$SRC/systemd/nav-meldekort-check.timer"   "$HOME/.config/systemd/user/"

systemctl --user daemon-reload
systemctl --user enable --now nav-meldekort-check.timer

echo
echo "Installert. Neste steg:"
echo "  1. Sett dine standard-svar i ~/.local/state/nav-meldekort/AGENT_PROMPT.md"
echo "  2. Sett første frist: echo \"$(date +%F)\" > ~/.local/state/nav-meldekort/next-due"
echo "     (eller send inn meldekortet én gang og la agenten skrive datoen fra kvitteringen)"
echo "  3. Valgfritt: export KDECONNECT_DEVICE_ID=<id> for telefon-åpning"
echo "  4. Test flyten mot mocken først: se test/ i repoet"
