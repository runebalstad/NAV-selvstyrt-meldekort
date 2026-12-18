#!/bin/bash
# Installerer NAV-meldekort-automatikk for din bruker:
#   bin/     -> ~/.local/bin
#   agent/   -> ~/.local/state/nav-meldekort/AGENT_PROMPT.md
#   systemd/ -> ~/.config/systemd/user + aktiverer timeren
# Detekterer distro (fra /etc/os-release) og gir pakketips for manglende verktøy.
set -euo pipefail
SRC="$(cd "$(dirname "$0")" && pwd)"

# Distro-deteksjon
DISTRO_ID="ukjent"
DISTRO_LIKE=""
if [ -r /etc/os-release ]; then
  # shellcheck disable=SC1091
  . /etc/os-release
  DISTRO_ID="${ID:-ukjent}"
  DISTRO_LIKE="${ID_LIKE:-}"
fi
DISTRO_NAME="${PRETTY_NAME:-$DISTRO_ID}"

install_kdeconnect_hint() {
  case "$DISTRO_ID $DISTRO_LIKE" in
    *arch*) echo "sudo pacman -S --needed kdeconnect" ;;
    *debian* | *ubuntu*) echo "sudo apt install kdeconnect" ;;
    *fedora* | *rhel* | *centos*) echo "sudo dnf install kdeconnect" ;;
    *suse*) echo "sudo zypper install kdeconnect-kde" ;;
    *) echo "installer kdeconnect med distroens pakkeverktøy" ;;
  esac
}

mkdir -p "$HOME/.local/bin" "$HOME/.local/state/nav-meldekort" "$HOME/.config/systemd/user"

# Ta sikkerhetskopi før en eksisterende, tilpasset prompt overskrives.
# Tidsstemplet backup overskrives aldri, så ingen tilpassing går tapt ved
# gjentatte installasjoner.
PROMPT_DEST="$HOME/.local/state/nav-meldekort/AGENT_PROMPT.md"
if [ -f "$PROMPT_DEST" ]; then
  PROMPT_BAK="$PROMPT_DEST.$(date +%Y%m%d-%H%M%S).bak"
  cp "$PROMPT_DEST" "$PROMPT_BAK"
  echo "Din tilpassede AGENT_PROMPT.md er sikkerhetskopiert til $(basename "$PROMPT_BAK") før oppdatering."
fi

install -m 755 "$SRC/bin/nav-meldekort-agent.sh" "$HOME/.local/bin/"
install -m 755 "$SRC/bin/nav-meldekort-check.sh" "$HOME/.local/bin/"
install -m 755 "$SRC/bin/nav-meldekort-fire.sh" "$HOME/.local/bin/"
install -m 644 "$SRC/agent/AGENT_PROMPT.md" "$PROMPT_DEST"
install -m 644 "$SRC/systemd/nav-meldekort-check.service" "$HOME/.config/systemd/user/"
install -m 644 "$SRC/systemd/nav-meldekort-check.timer" "$HOME/.config/systemd/user/"

systemctl --user daemon-reload
systemctl --user enable --now nav-meldekort-check.timer

# Pakketips for valgfrie/bærende verktøy som mangler
HINTS=""
if ! command -v kdeconnect-cli >/dev/null 2>&1; then
  HINTS+="  - kdeconnect (valgfritt, Android-telefon): $(install_kdeconnect_hint)"$'\n'
fi
if ! command -v omarchy >/dev/null 2>&1 && ! command -v notify-send >/dev/null 2>&1; then
  case "$DISTRO_ID $DISTRO_LIKE" in
    *arch*) HINTS+="  - libnotify (skrivebordsvarsel): sudo pacman -S --needed libnotify"$'\n' ;;
    *debian* | *ubuntu*) HINTS+="  - libnotify (skrivebordsvarsel): sudo apt install libnotify-bin"$'\n' ;;
    *fedora* | *rhel* | *centos*) HINTS+="  - libnotify (skrivebordsvarsel): sudo dnf install libnotify"$'\n' ;;
    *) HINTS+="  - libnotify (skrivebordsvarsel): installer med distroens pakkeverktøy"$'\n' ;;
  esac
fi
if ! command -v pi >/dev/null 2>&1 && ! command -v claude >/dev/null 2>&1 &&
  ! command -v codex >/dev/null 2>&1 && ! command -v opencode >/dev/null 2>&1 &&
  ! command -v gemini >/dev/null 2>&1 && [ -z "${NAV_MELDEKORT_AGENT_CMD:-}" ]; then
  HINTS+="  - kodeagent: curl -fsSL https://pi.dev/install.sh | sh  (eller sett NAV_MELDEKORT_AGENT_CMD)"$'\n'
fi

echo "Installert på $DISTRO_NAME."
if [ -n "$HINTS" ]; then
  echo
  echo "Verktøy som mangler (kun tips – automasjonen fungerer uten):"
  printf '%s' "$HINTS"
fi
echo
echo "Neste steg:"
echo "  1. Sett dine standard-svar i ~/.local/state/nav-meldekort/AGENT_PROMPT.md"
echo "  2. Sett første frist: echo \"$(date +%F)\" > ~/.local/state/nav-meldekort/next-due"
echo "     (eller send inn meldekortet én gang og la agenten skrive datoen fra kvitteringen)"
echo "  3. Valgfritt – meldekort-siden på telefonen automatisk: skriptene leser en konfigfil"
echo "     som fungerer både for systemd-timeren og manuelle kjøringer:"
echo "       ~/.local/state/nav-meldekort/env  med linjer som:"
echo "         KDECONNECT_DEVICE_ID=<id fra: kdeconnect-cli -l>"
echo "         NTFY_TOPIC=<topic>   # iOS/Android via ntfy-appen; selvhostet: NTFY_SERVER=<url>"
echo "  4. Skal timeren kjøre på et annet tidspunkt enn 09:00? Bruk drop-in override som"
echo "     overlever oppdateringer:  systemctl --user edit nav-meldekort-check.timer"
echo "  5. Test flyten mot mocken først: se test/ i repoet"
