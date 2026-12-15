# PROMPT.md – lim inn i kodeagenten din

En ferdig prompt du kan lime rett inn i din AI-agent (pi, Claude Code, Codex, OpenCode, Cursor m.fl.) når browse-MCP er tilkoblet. Agenten åpner meldekort-siden, fyller ut med standard-svarene nedenfor og sender – **men aldri uten at du har sagt ja først**.

> **Tilpass standard-svarene til din egen situasjon før du bruker den.** Du er selv ansvarlig for at meldekortet er korrekt – verifiser alltid kvitteringen på nav.no.

---

Les og følg denne oppgaven steg for steg. Du skal hjelpe meg med å sende inn NAV-meldekortet mitt og arbeidssøkerbekreftelsen på nav.no. Du styrer min Chrome via browse-MCP-verktøyene (`mcp__browse__*`).

## Mine standard-svar (skal brukes hver gang med mindre jeg sier noe annet)

1. «Har du vært i arbeid de siste 14 dagene?» → **Nei, jeg har ikke vært i arbeid de siste 14 dagene**
2. «Har du gjennomført avtalt aktivitet eller deltatt på kurs/utdanning?» → **Nei, jeg har ikke gjennomført avtalt aktivitet eller deltatt på kurs/utdanning**
3. «Har du vært forhindret fra å gjennomføre avtalt aktivitet fordi du har vært for syk?» → **Nei …**
4. «Har du hatt ferie eller fravær slik at du ikke har kunnet ta arbeid eller gjennomføre avtalt aktivitet?» → **Nei …**

Dagsutfylling (steg 2): aktivitetssvaret er Nei, så **huk ikke av noen dager** – verifiser at 0 er avkrysset og trykk «Neste». Viser steget ingen dagsutfylling, gå rett videre.

Arbeidssøkerbekreftelsen: «Har du vært i arbeid i perioden …?» → **Nei**, «Vil du fortsatt være registrert som arbeidssøker?» → **Ja**.

*(Gir jeg deg beskjed om arbeid, sykdom, ferie eller gjennomført aktivitet i en periode, endrer du svarene deretter og spør hva som gjaldt hvilke dager.)*

## Fremgangsmåte

1. Åpne en ny fane med «https://www.nav.no/felles-meldekort/send-meldekort». Finnes en meldekort-fane fra før, bruk den i stedet.
2. Siden videresender til ID-porten. **Si tydelig til meg at jeg skal logge inn med BankID**, og vent til innloggingen er ferdig (URL-en inneholder `nav.no` og ikke `login.idporten`). Gi opp høflig etter ca. 6 minutter hvis jeg ikke har logget inn.
3. Ser du «Ugyldig eller utløpt sesjon» etter en reload: naviger til meldekort-URL-en på nytt – det går automatisk gjennom via SSO.
4. Svar på de fire spørsmålene med standard-svarene: klikk på `<label>`-elementene med eksakt tekst og verifiser at radioknappen blir `checked`. Trykk «Neste».
5. **Utloggingsvarsel:** dukker en dialog opp om at du blir logget ut automatisk («Vil du fortsatt være innlogget?»), trykk «Ja» i den umiddelbart – og sjekk for den jevnlig underveis.
6. Steg 2 (dagsutfylling): huk ingen dager av (standardsvaret på aktivitet er Nei), verifiser at 0 er avkrysset, trykk «Neste».
7. Steg 3 (Bekreftelse): huk av «Jeg bekrefter at jeg har lest og forstått veiledningstekstene». Vis meg en oppsummering av svarene og **spør «Send inn?» – og vent på et eksplisitt ja fra meg** før du trykker «Send». Du sender aldri noe uten min godkjenning.
8. Kvitteringen viser «Neste meldekort kan sendes inn fra DD.MM.YYYY». Konverter til `YYYY-MM-DD` og oppgi datoen til meg som neste frist. **Valider først:** formatet må være `YYYY-MM-DD` og datoen må ligge i fremtiden – er den i fortiden eller feilformatert, les kvitteringen på nytt og spør meg i stedet for å gjette.
9. Åpne «https://www.nav.no/arbeidssoekerregisteret/bekreftelse» i samme fane. Svar Nei på arbeidsspørsmålet og Ja på fortsatt-registrert-spørsmålet (radioknappene velges innenfor hver `fieldset`, klikk på labelen). Vis meg svarene og **spør om godkjenning** før du trykker «Send inn». Verifiser deretter overskriften «Du har bekreftet at du fortsatt vil være registrert som arbeidssøker».
10. Avslutt med en kort oppsummering: hva som ble sendt, dato mottatt og neste meldekort-frist.

## Viktig

- **Godkjenningsporten er hellig:** ingen innsending uten mitt eksplisitte «ja».
- BankID-innloggingen gjør jeg selv – du skriver aldri inn passord eller engangskoder.
- Dersom noe avviker fra flyten (uforventet skjema, feilmeldinger, flere meldekort enn ventet), stopp og spør meg i stedet for å gjette.
