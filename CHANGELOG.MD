# Changelog

Alle nevneverdige endringer i prosjektet dokumenteres i denne filen.

## 0.1.0 – 2026-12-15

Første publiserte versjon.

### Lagt til

- Automatisk utfylling og innsending av meldekort og arbeidssøkerbekreftelse på nav.no med kodeagent (pi + `mcp__browse`), med godkjenningsport – agenten sender aldri uten eksplisitt «ja» fra brukeren
- `agent/AGENT_PROMPT.md` med standard-svar: aktivitet → «Nei», ingen dager hukes av i dagsutfyllingen
- Daglig frist-sjekk med systemd-timer (`bin/nav-meldekort-check.sh`, `bin/nav-meldekort-fire.sh`, `bin/nav-meldekort-agent.sh`) som leser `next-due` og starter automasjonen når meldekortet er forfalt
- `install.sh` for installasjon i én kommando (`~/.local/bin`, state-katalog og systemd user units)
- Lokal mock av Navs skjemaer og tilhørende test-flyt i `test/` (inkl. test-skript for check/fire/agent)
