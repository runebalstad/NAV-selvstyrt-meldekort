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

- Linux (laget på [Omarchy](https://omarchy.org), men skriptene fungerer på enhver systemd-distro: de detekterer selv hvilke verktøy som finnes – omarchy → generiske alternativer – og `install.sh` gir pakketips tilpasset distroen)
- En kodeagent som kan styre nettleseren din via [browse](https://github.com/anomalyco/browse)-MCP: [pi](https://github.com/earendil-works/pi), [Claude Code](https://github.com/anthropics/claude-code), [Codex](https://github.com/openai/codex), [OpenCode](https://github.com/anomalyco/opencode) eller [Cursor](https://cursor.com). Oppstartsskriptet detekterer agenten automatisk; tving en egen med `NAV_MELDEKORT_AGENT_CMD`.

  Den medfølgende prompten er skrevet for pi – trenger du da:

  ```bash
  curl -fsSL https://pi.dev/install.sh | sh                # pi (krever Node.js 22.19+)
  curl -fsSL https://opencode.ai/browse/install | bash     # browse-MCP + Chrome-utvidelse
  ```

  Installeren registrerer `mcp__browse` i `~/.pi/agent/mcp.json` og leder deg gjennom Chrome-utvidelsen og parkoblingen. Du bruker din egen Chrome-profil, så innlogginger og utvidelser er allerede på plass – slik kan agenten låse BankID-innloggingen over til deg.

- Chrome/Chromium
- `systemd` (user units)
- Valgfritt – meldekort-siden åpnes automatisk på telefonen:
  - **Android:** [KDE Connect](https://kdeconnect.kde.org/) – `export KDECONNECT_DEVICE_ID=<id fra: kdeconnect-cli -l>`
  - **iOS og Android:** [ntfy](https://ntfy.sh)-appen – abonner på et tilfeldig topic-navn (f.eks. `openssl rand -hex 16`) og `export NTFY_TOPIC=<topic>`; trykk på varselet åpner meldekort-siden (selvhostet server: `NTFY_SERVER=<url>`). Topic-navnet fungerer som passord – alle som kjenner det kan lese varslene.

På Omarchy brukes `omarchy agent prompt` og `omarchy notification send` automatisk. Uten Omarchy velger skriptene selv en terminal (kitty/alacritty/foot/gnome-terminal/konsole/xterm) og `notify-send` for varselet – ingen endringer nødvendig.

## Kom i gang

```bash
git clone https://github.com/runebalstad/NAV-selvstyrt-meldekort.git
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

**3. (Valgfritt) telefon-åpning.** Skriptene leser en valgfri konfigfil som fungerer både for systemd-timeren og manuelle kjøringer (systemd arver ikke `~/.zshrc`/`~/.bashrc`):

```conf
# ~/.local/state/nav-meldekort/env
KDECONNECT_DEVICE_ID=<id fra: kdeconnect-cli -l>
NTFY_TOPIC=<topic>   # iOS/Android via ntfy-appen; selvhostet server: NTFY_SERVER=<url>
```

Filplasseringen kan overstyres med `NAV_MELDEKORT_CONFIG`. Er variablene tomme, hopper fire-skriptet bare over telefon-delen.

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

- **Endre standard-svar:** rediger `Standardsvarene`-delen i `~/.local/state/nav-meldekort/AGENT_PROMPT.md`. Agenten leser den ved hver kjøring.
- **Endre sjekktidspunkt:** kjør `systemctl --user edit nav-meldekort-check.timer` og endre `OnCalendar` i drop-in-filen (den overlever oppdateringer av repoet), etterfulgt av `systemctl --user daemon-reload`.
- **Annen agent/terminal:** skriptene detekterer pi, Claude Code, Codex, OpenCode og Gemini automatisk; vil du styre det selv, sett `NAV_MELDEKORT_AGENT_CMD` (f.eks. `"claude"` eller `"pi --model x"`) og evt. `NAV_MELDEKORT_TERMINAL` (kitty, alacritty, foot, gnome-terminal, konsole, xterm).
- **Miljøvariabler:** `NAV_MELDEKORT_STATE_DIR`, `NAV_MELDEKORT_CONFIG` (konfigfil), `NAV_MELDEKORT_AGENT_CMD` (tving agent, f.eks. `claude` eller `pi --model x`), `NAV_MELDEKORT_TERMINAL`, `NAV_MELDEKORT_PROMPT_EXTRA`, `NAV_MELDEKORT_URL`, `NAV_MELDEKORT_FIRE`, `KDECONNECT_DEVICE_ID`, `NTFY_TOPIC`, `NTFY_SERVER`, `NAV_MELDEKORT_TEST_URL` – se toppen av skriptene.

## Avinstallering

Kjør `./uninstall.sh` fra repoet – den deaktiverer timeren og fjerner skript og systemd-enheter. State-filer (inkludert eventuell konfigfil `env` med telefon-variabler) beholdes som standard; kjør `./uninstall.sh --purge` for å slette også `~/.local/state/nav-meldekort/`.

Vil du gjøre det manuelt:

```bash
systemctl --user disable --now nav-meldekort-check.timer
rm ~/.local/bin/nav-meldekort-{agent,check,fire}.sh
rm ~/.config/systemd/user/nav-meldekort-check.{service,timer}
systemctl --user daemon-reload
```

## Sikkerhet

- Ingen passord eller økter lagres. BankID-innloggingen gjør du selv i din egen Chrome.
- Agenten sender aldri noe uten at du har svart ja på «Send inn?»-spørsmålet.
- Alt kjører lokalt: state-filer, logger og mock-server er bare på din maskin.
- ntfy-varsler er lesbare for alle som kjenner topic-navnet – velg et tilfeldig navn, eller self-host med `NTFY_SERVER`.
