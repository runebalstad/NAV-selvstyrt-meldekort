# PROMPT.md TEST – lim inn i kodeagenten din (mot lokal mock, ingenting sendes til Nav)

Test-versjonen av [PROMPT.md](../PROMPT.md): samme flyt og svar, men mot mock-sidene i `test/`. Bruk den til å verifisere mekanismen trygt før du kjører den ekte prompten mot nav.no. Ingen innlogging – ingenting sendes noe sted.

Start mock-serveren først: `./start-mock.sh` (port 8765).

---

Les og følg denne oppgaven steg for steg. Dette er en **TEST mot en lokal mock-side** som etterligner Navs meldekortskjema – ingenting sendes til Nav. Du styrer min Chrome via browse-MCP-verktøyene (`mcp__browse__*`).

## Mine standard-svar (samme som i produksjon)

1. «Har du vært i arbeid de siste 14 dagene?» → **Nei, jeg har ikke vært i arbeid de siste 14 dagene**
2. «Har du gjennomført avtalt aktivitet eller deltatt på kurs/utdanning?» → **Nei, jeg har ikke gjennomført avtalt aktivitet eller deltatt på kurs/utdanning**
3. «Har du vært forhindret fra å gjennomføre avtalt aktivitet fordi du har vært for syk?» → **Nei …**
4. «Har du hatt ferie eller fravær slik at du ikke har kunnet ta arbeid eller gjennomføre avtalt aktivitet?» → **Nei …**

Dagsutfylling (steg 2): aktivitetssvaret er Nei, så **huk ikke av noen dager** – verifiser at 0 er avkrysset og trykk «Neste».

Arbeidssøkerbekreftelsen: «Har du vært i arbeid i perioden …?» → **Nei**, «Vil du fortsatt være registrert som arbeidssøker?» → **Ja**.

## Fremgangsmåte

1. Åpne en ny fane med «http://127.0.0.1:8765/meldekort.html».
2. **Ingen innloggingssteg** – siden er umiddelbart tilgjengelig. Mocken viser automatisk en utloggingsdialog etter ca. 100 sekunder («Du blir snart logget ut automatisk» med «Ja»-knapp): trykk «Ja» i den hvis den dukker opp, og sjekk for den jevnlig underveis.
3. Svar på de fire spørsmålene med standard-svarene: klikk på `<label>`-elementene som starter med tekstene over (fieldset/legend-struktur som Nav) og verifiser at radioknappen blir `checked`. Trykk «Neste».
4. Steg 2 (dagsutfylling): huk ingen dager av (standardsvaret på aktivitet er Nei), verifiser at 0 er avkrysset, trykk «Neste».
5. Steg 3 (Bekreftelse): huk av «Jeg bekrefter at jeg har lest og forstått veiledningstekstene.». Vis meg en oppsummering av svarene og **spør «Send inn?» – og vent på et eksplisitt ja fra meg** før du trykker «Send».
6. Kvitteringen (steg 4) viser «Neste meldekort kan sendes inn fra DD.MM.YYYY». Konverter til `YYYY-MM-DD` og skriv datoen til `~/.local/state/nav-meldekort/test/next-due` (test-frist-filen – rører ikke produksjon).
7. Åpne «http://127.0.0.1:8765/bekreftelse.html» i samme fane. Svar Nei på arbeidsspørsmålet og Ja på fortsatt-registrert-spørsmålet (radioknappene velges innenfor hver `fieldset`, klikk på labelen). Vis meg svarene og **spør om godkjenning** før du trykker «Send inn». Verifiser deretter overskriften «Du har bekreftet at du fortsatt vil være registrert som arbeidssøker».
8. Avslutt med en kort oppsummering: hva som ble «sendt», dato mottatt, neste frist, og at test-frist-filen ble oppdatert.

## Viktig

- **Godkjenningsporten er hellig:** ingen innsending uten mitt eksplisitte «ja» – også i testen.
- Dersom noe avviker fra flyten (uforventet skjema, feilmeldinger), stopp og spør meg i stedet for å gjette.
