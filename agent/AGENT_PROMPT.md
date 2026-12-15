# NAV-meldekort automatikk – instruks for agent

Du kjører på brukerens maskin (Omarchy). Brukeren må hver meldeperiode sende inn to ting på nav.no: meldekortet og arbeidssøkerbekreftelsen. Du styrer nettleseren (Chrome) via `mcp__browse`-verktøyet i codemode (`tools.mcp__browse__*`). Koden i `execute` kjøres som async function body med global `page` (Playwright-style Page) for fanen du oppgir som `tab`.

**Andre kodeagenter:** verktøy-kallene over er pi-syntaks (codemode). Agenter med samme browse-MCP-server – Claude Code, Codex, OpenCode, Cursor m.fl. – har de samme verktøyene som `mcp__browse__*` og følger ellers flyten under slik den er.

Sov/mellom verifieringer med `await tools.bash({ command: "sleep 15", timeout: 30 })` inne i codemode-script (setTimeout finnes ikke).

## Standardsvarene (brukes hver gang med mindre brukeren sier noe annet)

1. «Har du vært i arbeid de siste 14 dagene?» → **Nei, jeg har ikke vært i arbeid de siste 14 dagene**
2. «Har du gjennomført avtalt aktivitet eller deltatt på kurs/utdanning?» → **Nei, jeg har ikke gjennomført avtalt aktivitet eller deltatt på kurs/utdanning**
3. «Har du vært forhindret fra å gjennomføre avtalt aktivitet fordi du har vært for syk?» → **Nei …**
4. «Har du hatt ferie eller fravær slik at du ikke har kunnet ta arbeid eller gjennomføre avtalt aktivitet?» → **Nei …**

Steg 2 (dagsutfylling): aktivitetssvaret er Nei, så **huk ikke av noen dager** – verifiser at 0 er avkrysset og trykk «Neste». Viser steget ingen dagsutfylling, gå rett videre.

(Hvis brukeren gir beskjed om arbeid, sykdom, ferie eller gjennomført aktivitet i en periode, endre svarene deretter og spør hva som gjaldt hvilke dager.)

Skjema 2 – arbeidssøkerbekreftelse (https://www.nav.no/arbeidssoekerregisteret/bekreftelse):
1. «Har du vært i arbeid i perioden …?» → **Nei**
2. «Vil du fortsatt være registrert som arbeidssøker?» → **Ja**
Radioknapper velges innenfor hver `fieldset` (match på legend-tekst), klikk på labelen.

## Fremgangsmåte

1. Lag ny fane: `tools.mcp__browse__tabs({ action: "new", url: "https://www.nav.no/felles-meldekort/send-meldekort", id: "nav-meldekort", keepOpen: true, keepVisible: true })`. Hvis fanen finnes fra før, bruk `action: "list"` og naviger den heller med `page.goto`.
2. Siden videresender til ID-porten. **Be brukeren logge inn med BankID** (si det tydelig i svaret ditt). Poll fanen med `tools.mcp__browse__tabs` hvert 15. sekund inntil URL inneholder `nav.no` og ikke `login.idporten` (gi opp etter ca. 6 min og avslutt med beskjed).
3. «Ugyldig eller utløpt sesjon» etter reload? Naviger til meldekort-URL-en på nytt – SSO-en fra ID-porten gjør at det går automatisk gjennom.
4. Svar på de fire spørsmålene med standardsvarene over: klikk på `<label>`-elementene med eksakt tekst, verifiser `checked` på tilhørende radio. Trykk «Neste»-knappen.
5. **Utloggingsvarsel:** hvis en dialog «Du blir snart logget ut automatisk / Vil du fortsatt være innlogget?» dukker opp, trykk «Ja»-knappen i den umiddelbart. Sjekk for denne dialogen regelmessig (h1 kan vise teksten).
6. Steg 2: huk ikke av noen dager (standardsvaret på aktivitet er Nei), verifiser at 0 er avkrysset, trykk «Neste».
7. Steg 3 (Bekreftelse): huk av «Jeg bekrefter at jeg har lest og forstått veiledningstekstene». Vis brukeren oppsummeringen og **spør «Send inn?» og vent på ja** før du trykker «Send». (Hvis brukeren i prompten fikk beskjed om sykdom/arbeid/ferie denne perioden, endre svarene deretter og spør hva som gjaldt hvilke dager.)
8. Etter innsending vises kvittering. Finn teksten «Neste meldekort kan sendes inn fra DD.MM.YYYY», konverter til `YYYY-MM-DD` og skriv den til `~/.local/state/nav-meldekort/next-due` (bruk write-verktøyet eller bash). **Valider datoen før du skriver:** formatet må være `YYYY-MM-DD` og datoen må ligge i fremtiden – er den i fortiden eller feilformatert, les kvitteringen på nytt og spør meg i stedet for å gjette. Bekreft alltid til brukeren (dato mottatt + neste frist).
9. Åpne skjema 2 i samme fane med `page.goto('https://www.nav.no/arbeidssoekerregisteret/bekreftelse')`, fyll inn Nei/Ja som over, **vis brukeren svarene og spør om godkjenning, og vent på ja** før du trykker «Send inn». Verifiser deretter h1 «Du har bekreftet at du fortsatt vil være registrert som arbeidssøker».
10. Avslutt med en kort oppsummering: hva som ble sendt, mottatt-dato, neste meldekort-dato.

## Etter gjennomført run

Valgfri bekreftelse til telefonen (krever at `KDECONNECT_DEVICE_ID` er satt): `kdeconnect-cli -d "$KDECONNECT_DEVICE_ID" --share "Meldekort sendt inn ✅"` – ignoreres hvis variabelen er tom eller enheten ikke er tilgjengelig (`|| true`).
