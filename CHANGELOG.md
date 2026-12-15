# Changelog

Alle nevneverdige endringer i prosjektet dokumenteres i denne filen.

## Uutgitt

### Lagt til

- Agent-deteksjon: oppstartsskriptet finner pi, Claude Code, Codex, OpenCode eller Gemini automatisk; egen agent tvinges med `NAV_MELDEKORT_AGENT_CMD`, terminal med `NAV_MELDEKORT_TERMINAL`
- Meldekort-siden kan åpnes automatisk på telefonen: Android via KDE Connect (`KDECONNECT_DEVICE_ID`) og iOS/Android via ntfy med klikkbart link (`NTFY_TOPIC`, selvhostet server via `NTFY_SERVER`)
- `uninstall.sh` for ren avinstallering (`--purge` fjerner også state-filer og environment.d-fil)

### Endret

- Skriptene er distro-uavhengige: omarchy-verktøy brukes når de finnes, ellers generiske alternativer (notify-send); `install.sh` detekterer distro fra `/etc/os-release` og gir pakketips (Arch, Debian, Fedora, openSUSE)
- `check.log` inkluderer distro-navnet i hver linje

### Fikset

- **ntfy-varsling postet til server-roten uten topic** – kallet feiler stille (skjult av `|| true`); endepunktet er nå `<server>/<topic>`
- **Dobbelt oppstart av agenten** låses nå med `flock` på `agent.lock`, og varsel-handlingen (som startet en andre instans) er fjernet – agenten startes kun automatisk
- **Godkjenningsport på arbeidssøkerbekreftelsen** manglet i `agent/AGENT_PROMPT.md` og `test/AGENT_PROMPT.md` – begge krever nå eksplisitt ja før «Send inn» der også
- **Dato-validering:** agenten får beskjed om å verifisere `YYYY-MM-DD` og fremtidig dato før den skriver `next-due`; `check.sh` logger tydelig ved ugyldig format i stedet for å avslutte stille
- Test-agenten kopierer selv `test/AGENT_PROMPT.md` til state-katalogen, og deler nå agent-deteksjon med produksjonsskriptet i stedet for å duplisere det
- `kdeconnect-cli`-syntaksen i `agent/AGENT_PROMPT.md` bruker `-d "$KDECONNECT_DEVICE_ID"` som fire-skriptet, ikke `-n <enhetsnavn>`
- Skrivefeil i SECURITY.md, CODE_OF_CONDUCT.md og README.md
- Konsistent filnavn-casing: alle Markdown-filer bruker nå små bokstaver (`.md`)
- `install.sh` tar sikkerhetskopi av din tilpassede `AGENT_PROMPT.md` (`.bak`) i stedet for å overskrive den stille ved reinstallasjon
- Miljøvariabler dokumenteres nå via konfigfil (`~/.local/state/nav-meldekort/env`), som systemd-timeren faktisk leser – shell-rc-filer arves ikke av systemd
- Ubrukt variabel fjernet fra mock-siden (`test/meldekort.html`); README viser `systemctl --user edit nav-meldekort-check.timer` for å endre kjøretidspunkt uten at oppdateringer overskriver det

## 0.1.0 – 2026-12-15

Første publiserte versjon.

### Lagt til

- Automatisk utfylling og innsending av meldekort og arbeidssøkerbekreftelse på nav.no med kodeagent (pi + `mcp__browse`), med godkjenningsport – agenten sender aldri uten eksplisitt «ja» fra brukeren
- `agent/AGENT_PROMPT.md` med standard-svar: aktivitet → «Nei», ingen dager hukes av i dagsutfyllingen
- Daglig frist-sjekk med systemd-timer (`bin/nav-meldekort-check.sh`, `bin/nav-meldekort-fire.sh`, `bin/nav-meldekort-agent.sh`) som leser `next-due` og starter automasjonen når meldekortet er forfalt
- `install.sh` for installasjon i én kommando (`~/.local/bin`, state-katalog og systemd user units)
- Lokal mock av Navs skjemaer og tilhørende test-flyt i `test/` (inkl. test-skript for check/fire/agent)
