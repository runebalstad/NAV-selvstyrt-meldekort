# Sikkerhetspolicy

## Støttede versjoner

Sikkerhetsfiksene lander direkte på `master`:

| Versjon | Støttes |
| --- | --- |
| 0.1.x | ✅ |

## Rapportere et sikkerhetsproblem

Bruk «Report a vulnerability» under **Security**-fanen på GitHub (privat rapportering) – ikke opprett et offentlig issue med sikkerhetsinnhold.

Du får svar innen et par dager. Dette er et hobbyprosjekt vedlikeholdt på fritiden; kritiske funn fikses så raskt det lar seg gjøre, andre etter hvert.

## Hva som regnes som sikkerhetsproblem

- Flyt som lar agenten sende inn meldekort/bekreftelse **uten** brukerens eksplisitte godkjenning («Send inn?»-porten)
- Personlige opplysninger (navn, enhets-ID, IP-adresser, ytelser) som lekket inn i repoet
- Skript som eksekverer kode fra ukontrollerte kilder (f.eks. prompt-innhold som ender opp som shell-kommandoer)
- Mekanismer som gjør at `next-due`/state-filer kan fyre av automasjonen uventet fra nettverksinnput

## Utvidet scope – hør med andre

- **Svakheter på nav.no eller ID-porten:** rapporter til Nav via [sikkerhetsposten@nav.no](mailto:sikkerhetsposten@nav.no), ikke her.
- **GitHub/Chrome/systemd/kdeconnect-svakheter:** rapporteres til respektive leverandør.

## Sikkerhetsmodell

Hvordan verktøyet er tenkt sikret – verifiser gjerne mot dette i en rapport:

- **Ingen hemmeligheter lagres.** Verktøyet lagrer aldri passord, cookies eller økter. BankID-innloggingen gjør brukeren selv i sin egen Chrome.
- **Godkjenningsport.** Agentens instruks påbyr oppsummering og et eksplisitt «Send inn?»-spørsmål som må besvares med ja før innsending.
- **Alt kjører lokalt.** State (`next-due`, `check.log`) og mock-serveren bor på brukerens maskin og er git-ignorert.
- **Kun lokal inntak.** Skriptene leser kun lokale filer og tar imot ingenting fra nettverket. Telefon-integrasjonen er valgfri og utgående: KDE Connect går over det lokale nettverket; ntfy sender et lite varsel (tittel, klikk-lenke og at meldekortet skal sendes – ingen andre personlige data) til valgt ntfy-server, som standard ntfy.sh der alle som kjenner topic-navnet kan lese det.
- **Minste rettighet.** Alt kjører som innlogget bruker via systemd user units, uten root.

## Trygg bruk

- Kjør `test/`-flyten mot mocken før du stoler på automasjonen mot den ekte nav.no.
- Les oppsummeringen agenten viser deg før du svarer ja på innsending.
- Verifiser alltid kvitteringen på nav.no – du er selv ansvarlig for at meldingen er korrekt.
