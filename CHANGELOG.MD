# Changelog

Alle nevneverdige endringer i prosjektet dokumenteres i denne filen.

## Uutgitt

### Lagt til

- Agent-deteksjon: oppstartsskriptet finner pi, Claude Code, Codex, OpenCode eller Gemini automatisk; egen agent tvinges med `NAV_MELDEKORT_AGENT_CMD`, terminal med `NAV_MELDEKORT_TERMINAL`
- Meldekort-siden kan åpnes automatisk på telefonen: Android via KDE Connect (`KDECONNECT_DEVICE_ID`) og iOS/Android via ntfy med klikkbart link (`NTFY_TOPIC`, selvhostet server via `NTFY_SERVER`)

### Endret

- Skriptene er distro-uavhengige: omarchy-verktøy brukes når de finnes, ellers generiske alternativer (notify-send); `install.sh` detekterer distro fra `/etc/os-release` og gir pakketips (Arch, Debian, Fedora, openSUSE)
- `check.log` inkluderer distro-navnet i hver linje

## 0.1.0 – 2026-12-15

Første publiserte versjon.

### Lagt til

- Automatisk utfylling og innsending av meldekort og arbeidssøkerbekreftelse på nav.no med kodeagent (pi + `mcp__browse`), med godkjenningsport – agenten sender aldri uten eksplisitt «ja» fra brukeren
- `agent/AGENT_PROMPT.md` med standard-svar: aktivitet → «Nei», ingen dager hukes av i dagsutfyllingen
- Daglig frist-sjekk med systemd-timer (`bin/nav-meldekort-check.sh`, `bin/nav-meldekort-fire.sh`, `bin/nav-meldekort-agent.sh`) som leser `next-due` og starter automasjonen når meldekortet er forfalt
- `install.sh` for installasjon i én kommando (`~/.local/bin`, state-katalog og systemd user units)
- Lokal mock av Navs skjemaer og tilhørende test-flyt i `test/` (inkl. test-skript for check/fire/agent)
