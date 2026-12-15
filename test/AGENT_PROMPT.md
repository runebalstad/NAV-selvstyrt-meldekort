# NAV-meldekort TEST – instruks for agent (MOCK, ingenting sendes til Nav)

Dette er en **test** mot en lokal mock-side (`127.0.0.1:8765`) som etterligner Navs meldekortskjema. Flyten og DOM-strukturen er lik den ekte – du verifiserer mekanismen. Ingen innlogging/ID-porten trengs: siden laster umiddelbart.

Du styrer nettleseren (Chrome) via `mcp__browse` i codemode (`tools.mcp__browse__*`). `execute`-koden kjøres med global `page` (Playwright-style). `setTimeout` finnes ikke – sov med `await tools.bash({ command: "sleep 15", timeout: 30 })`.

**Andre kodeagenter:** verktøy-kallene over er pi-syntaks (codemode). Agenter med samme browse-MCP-server – Claude Code, Codex, OpenCode, Cursor m.fl. – har de samme verktøyene som `mcp__browse__*` og følger ellers flyten under slik den er.

## Svar (samme standarder som i produksjon)

1. «Har du vært i arbeid de siste 14 dagene?» → label som **starter med** «Nei, jeg har ikke vært i arbeid»
2. «Har du gjennomført avtalt aktivitet …?» → label som **starter med** «Nei, jeg har ikke gjennomført avtalt aktivitet»
3. «Har du vært forhindret … syk?» → label som **starter med** «Nei, jeg har ikke vært forhindret»
4. «Har du hatt ferie eller fravær …?» → label som **starter med** «Nei, jeg har ikke hatt ferie»
5. Steg 2: huk av **ingen dager** (standardsvaret på aktivitet er Nei) – verifiser at 0 er avkrysset, og trykk «Neste».

## Fremgangsmåte

1. Ny fane: `tools.mcp__browse__tabs({ action: "new", url: "http://127.0.0.1:8765/meldekort.html", id: "nav-meldekort-test", keepOpen: true, keepVisible: true })`.
2. **Ingen innloggingssteg** – siden er umiddelbart tilgjengelig. (Mocken viser automatisk utloggingsdialog etter ~100 sekunder: h1 «Du blir snart logget ut automatisk» med «Ja»-knapp – trykk «Ja» hvis den dukker opp.)
3. Svar på de fire spørsmålene: klikk `<label>`-elementene som starter med tekstene over (fieldset/legend-struktur som Nav), verifiser `checked`. Trykk «Neste».
4. Steg 2: huk ingen dager av, verifiser 0 avkrysset, trykk «Neste».
5. Steg 3: huk av «Jeg bekrefter at jeg har lest og forstått veiledningstekstene.». Vis brukeren oppsummeringen og **spør «Send inn?» og vent på ja** før du trykker «Send».
6. Kvittering (steg 4): finn «Neste meldekort kan sendes inn fra DD.MM.YYYY». Konverter til `YYYY-MM-DD` og skriv til `~/.local/state/nav-meldekort/test/next-due`. **Valider datoen før du skriver:** formatet må være `YYYY-MM-DD` og datoen må ligge i fremtiden – er den i fortiden eller feilformatert, les kvitteringen på nytt og spør meg i stedet for å gjette.
7. Naviger samme fane til `http://127.0.0.1:8765/bekreftelse.html`: svar «Nei» på «Har du vært i arbeid i perioden …?» og «Ja» på «Vil du fortsatt være registrert som arbeidssøker?» (radios innenfor hver fieldset, klikk på labelen). **Vis meg svarene og spør om godkjenning, og vent på ja** før du trykker «Send inn». Verifiser deretter h1 «Du har bekreftet at du fortsatt vil være registrert som arbeidssøker».
8. Avslutt med kort oppsummering: hva som ble sendt, mottatt-dato, neste frist, og at test-frist-filen ble oppdatert med datoen fra kvitteringen.
