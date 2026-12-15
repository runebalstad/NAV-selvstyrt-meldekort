# NAV-meldekort-automatikk

Automatisk utfylling og innsending av [meldekort](https://www.nav.no/felles-meldekort/send-meldekort) og [arbeidssøkerbekreftelse](https://www.nav.no/arbeidssoekerregisteret/bekreftelse) på nav.no, drevet av en kodeagent (pi) som styrer din egen Chrome via `mcp__browse`.

En systemd-timer sjekker daglig om meldekortet er forfalt. Når fristen er nådd, varsles du og agenten starter – fyller ut skjemaet med dine standard-svar, og **spør deg om godkjenning før noe sendes inn**. Innlogging med BankID gjør du selv; agenten fyller bare ut og sender etter din bekreftelse.

> **Ansvarsfraskrivelse:** Dette er et personlig hjelpeverktøy. Du er selv ansvarlig for at meldekortet er korrekt og for å verifisere kvitteringen. Agenten spør alltid før innsending – les oppsummeringen den viser deg.

## Slik fungerer det

```
systemd-timer (09:00 daglig, Persistent=true)
        │
        ▼
nav-meldekort-check.sh     leser ~/.local/state/nav-meldekort/next-due
        │  forfalt?
        ▼
nav-meldekort-fire.sh      skrivebordsvarsel + (valgfritt) åpner nav.no på telefonen
        │
        ▼
nav-meldekort-agent.sh     starter pi-agent med AGENT_PROMPT.md
        │
        ▼
pi-agent                   styrer Chrome via mcp__browse:
                           1. åpner nav.no, VENTER på din BankID-innlogging
                           2. fyller ut de 4 spørsmålene med standard-svar
                           3. dagsutfylling (standard: ingen dager)
                           4. viser oppsummering og SPØR deg før «Send»
                           5. leser «Neste meldekort kan sendes inn fra …»
                              fra kvitteringen → skriver til next-due
                           6. gjentar for arbeidssøkerbekreftelsen
```

`next-due`-filen er hjertet i logikken: etter hver innsending skriver agenten datoen fra kvitteringen dit, så neste meldekort ikke fyres av før den er nådd.

## Krav

- Linux (laget på [Omarchy](https://omarchy.org), se tilpasning nedenfor)
- [pi coding agent](https://github.com/earendil-works/pi) – krever Node.js 22.19 eller nyere:

  ```bash
  curl -fsSL https://pi.dev/install.sh | sh
  ```

  (Alternativt: `npm install -g --ignore-scripts @earendil-works/pi-coding-agent`)

- [browse](https://github.com/anomalyco/browse) – nettleserstyring av din egen Chrome via `mcp__browse`-verktøyene:

  ```bash
  curl -fsSL https://opencode.ai/browse/install | bash
  ```

  Installeren registrerer `mcp__browse` i `~/.pi/agent/mcp.json` og leder deg gjennom Chrome-utvidelsen og parkoblingen. Du bruker din egen Chrome-profil, så innlogginger og utvidelser er allerede på plass – slik kan agenten låse BankID-innloggingen over til deg.

- Chrome/Chromium
- `systemd` (user units)
- Valgfritt: `kdeconnect-cli` for å åpne meldekort-siden på telefonen automatisk

Omarchy-spesifikt: `omarchy agent prompt` (åpner terminalvindu med agenten) og `omarchy notification send` (varsel med klikkbar handling). Kjører du noe annet, bytt til f.eks. `notify-send` og din egen måte å starte agenten på – se kommentarene i skriptene.

## Kom i gang

```bash
git clone https://github.com/ballrune/NAV-selvstyrt-meldekort.git
cd NAV-selvstyrt-meldekort
./install.sh
```

`install.sh` gjør:

1. Kopierer `bin/*` til `~/.local/bin/`
2. Oppretter `~/.local/state/nav-meldekort/` og kopierer `agent/AGENT_PROMPT.md` dit
3. Kopierer systemd-unitene til `~/.config/systemd/user/` og aktiverer timeren

Etterpå gjenstår tre ting:

**1. Sett dine standard-svar** i `~/.local/state/nav-meldekort/AGENT_PROMPT.md`. Medfølgende standard er:

| Spørsmål | Standard-svar |
|---|---|
| Har du vært i arbeid de siste 14 dagene? | **Nei** |
| Har du gjennomført avtalt aktivitet eller deltatt på kurs/utdanning? | **Nei** |
| Har du vært forhindret (syk)? | **Nei** |
| Har du hatt ferie eller fravær? | **Nei** |
| Dagsutfylling (steg 2) | **Ingen dager hukes av** |
| Arbeidssøkerbekreftelse: arbeid i perioden / fortsatt registrert | **Nei** / **Ja** |

**2. Sett første frist.** Send inn meldekortet manuelt én gang (eller la agenten gjøre det), og legg datoen fra kvitteringen i frist-filen:

```bash
echo "$(date +%F)" > ~/.local/state/nav-meldekort/next-due   # midlertidig, for å teste flyten
```

Agenten skriver neste frist dit automatisk etter hver innsending.

**3. (Valgfritt) telefon-åpning.** Eksporter enhets-ID-en din i `~/.bashrc`/`~/.zshrc`:

```bash
export KDECONNECT_DEVICE_ID="<id fra: kdeconnect-cli -l>"
```

Er den tom hopper fire-skriptet bare over telefon-delen.

## Daglig drift

- Timeren kjører 09:00 hver dag (`Persistent=true`, så den tar igjen missede kjøringer, f.eks. etter at PC-en har vært av).
- Ikke forfalt? Skriptet logger bare «ikke forfalt» til `~/.local/state/nav-meldekort/check.log` og avslutter.
- Forfalt? Varsel på skrivebordet (+ siden åpnes på telefonen hvis satt opp), og agenten starter i eget terminalvindu.
- Agenten venter på at du logger inn med BankID, fyller ut, viser oppsummering og **spør «Send inn?»** før den sender.
- Etter innsending oppdateres `next-due` fra kvitteringen, og arbeidssøkerbekreftelsen sendes (med samme godkjenningsflyt).

## Test mot lokal mock

Før du stoler på automasjonen mot den ekte nav.no: bruk mock-siden i `test/`. Den etterligner Navs DOM-struktur (fieldset/legend/label, flertrinnsflyt, utloggingsdialog) og krever ingen innlogging.

```bash
cd test
./start-mock.sh        # http://127.0.0.1:8765
./nav-meldekort-test-agent.sh   # kjører agent-flyten mot mocken
./stop-mock.sh
```

Test-versjonen har egen state-katalog (`~/.local/state/nav-meldekort/test/`), så den roerer ikke produksjonsfristen. `test/nav-meldekort-test-check.sh` og `-fire.sh` gjenspeiler produksjonsskriptene.

## Filstruktur

```
├── install.sh                      # installerer til ~/.local/{bin,state} og systemd user
├── agent/
│   └── AGENT_PROMPT.md             # agentens instruks + dine standard-svar (rediger denne)
├── bin/
│   ├── nav-meldekort-check.sh      # daglig frist-sjekk (kjøres av timeren)
│   ├── nav-meldekort-fire.sh       # varsel + starter agenten når forfalt
│   └── nav-meldekort-agent.sh      # starter pi-agenten med prompten
├── systemd/
│   ├── nav-meldekort-check.service
│   └── nav-meldekort-check.timer   # 09:00 daglig, Persistent=true
└── test/
    ├── AGENT_PROMPT.md             # test-versjon av prompten (mot mock)
    ├── meldekort.html              # mock av Navs meldekortskjema
    ├── bekreftelse.html            # mock av arbeidssøkerbekreftelsen
    ├── start-mock.sh / stop-mock.sh
    └── nav-meldekort-test-{agent,check,fire}.sh
```

## Tilpasning

- **Endre standard-svar:** rediger ` Standardsvarene`-delen i `~/.local/state/nav-meldekort/AGENT_PROMPT.md`. Agenten leser den ved hver kjøring.
- **Endre sjekktidspunkt:** rediger `OnCalendar` i `nav-meldekort-check.timer` og kjør `systemctl --user daemon-reload`.
- **Annen agent/terminal:** bytt `omarchy agent prompt` i `bin/nav-meldekort-agent.sh` mot måten du starter pi (eller en annen agent) med prompten din på.
- **Miljøvariabler:** `NAV_MELDEKORT_STATE_DIR`, `KDECONNECT_DEVICE_ID`, `NAV_MELDEKORT_TEST_URL` – se toppen av skriptene.

## Sikkerhet

- Ingen passord eller økter lagres. BankID-innloggingen gjør du selv i din egen Chrome.
- Agenten sender aldri noe uten at du har svart ja på «Send inn?»-spørsmålet.
- Alt kjører lokalt: state-filer, logger og mock-server er bare på din maskin.
