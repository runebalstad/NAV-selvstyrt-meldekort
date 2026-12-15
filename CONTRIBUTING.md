# Bidra

Takk for at du vurderer å bidra! Dette er et personlig prosjekt, men feilrapporter, forslag og pull requests er velkomne.

## Før du bidrar

- **Test mot mocken.** Kjør flyten i `test/` (`./start-mock.sh`, deretter `./nav-meldekort-test-agent.sh`) og bekreft at alt fungerer mot mock-sidene før du foreslår endringer som påvirker skjema-håndteringen.
- **Les `SECURITY.md`** hvis funnet ditt er et sikkerhetsproblem – rapporter da privat via «Report a vulnerability» under Security-fanen, ikke i et offentlig issue.

## Rapportere feil

Åpne et issue med:

1. Hva du forventet, og hva som skjedde
2. Logg fra `~/.local/state/nav-meldekort/check.log` (fjern eventuelle personlige opplysninger)
3. Relevante filer og commit

## Pull requests

- Hold PR-er små og konsentrert om én endring.
- Beskriv hva som endres og hvorfor i PR-teksten.
- **Godkjenningsporten skal aldri fjernes eller omgås:** agenten skal alltid vise oppsummering og vente på eksplisitt «ja» før noe sendes til Nav. Endringer som svekker dette avvises.
- Nye skript skal:
  - starte med `set -euo pipefail` (eller `set -uo pipefail` der bakgrunnsjobber tillater feil)
  - tilby miljøvariabler i stedet for hardkodede verdier (se `NAV_MELDEKORT_STATE_DIR`, `KDECONNECT_DEVICE_ID`)
  - passere `bash -n <fil>` uten feil
- Ingen personlige opplysninger i kode, dokumentasjon, commits eller issues: navn, enhets-ID, IP-adresser eller ytelser skal ikke ligge i repoet.
- Dokumentasjon skrives på norsk (bokmål), med en dash (–) i stedet for em dash (—).

## Testing

- Endringer i agent-instruksene (`agent/AGENT_PROMPT.md`, `test/AGENT_PROMPT.md`) testes mot mocken i `test/`.
- Skriptendringer sjekkes med `bash -n`, og flyten hel-testes via mocken.
- Endringer som påvirker systemd-timeren verifiseres med `systemctl --user list-timers nav-meldekort-check.timer` og en manuell `systemctl --user start nav-meldekort-check.service` mot `test/next-due`.

## Ansvar

Bidragsytere er selv ansvarlige for å teste endringene sine. Brukeren er alltid selv ansvarlig for at meldekortet er korrekt og for å verifisere kvitteringen på nav.no.
