# Tredjeparts-komponenter

Dette repoet inneholder lite tredjepartsmateriale, men bygger på og henviser til prosjektene nedenfor. Verktøyene og tjenestene i andre tabellen er **ikke** inkludert eller distribuert med repoet – de installeres og kjører lokalt hos brukeren.

## Inkludert i repoet

| Komponent | Kilde | Lisens | Brukes i |
| --- | --- | --- | --- |
| Contributor Covenant, versjon 2.1 | [contributor-covenant.org](https://www.contributor-covenant.org/version/2/1/code_of_conduct/) | [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) | `CODE_OF_CONDUCT.MD` er tilpasset denne |

## Eksterne verktøy og tjenester (brukes, ikke inkludert)

| Prosjekt | Lisens | Rolle i automasjonen |
| --- | --- | --- |
| [pi coding agent](https://github.com/earendil-works/pi) | MIT | Anbefalt kodeagent; kjører promptene og styrer Chrome via browse-MCP |
| [browse](https://github.com/anomalyco/browse) | MIT | Browse-MCP-server + Chrome-utvidelse; gir `mcp__browse`-verktøyene som driver din egen nettleser |
| [ntfy](https://github.com/binwiederhier/ntfy) | Apache-2.0 | Valgfri varslingstjeneste med klikkbart link til telefonen (iOS og Android) |
| [KDE Connect](https://kdeconnect.kde.org/) | GPL-2.0-or-later (per KDE-prosjektet) | Valgfri åpning av meldekort-siden på Android over lokalnett |
| [Omarchy](https://github.com/omacom/omarchy) | MIT | Linux-distro prosjektet er laget på (valgfri – skriptene fungerer på annen systemd-distro også) |

## Ikke omfattet

Nav, ID-porten og Chrome/Chromium er ikke tredjeparts-komponenter i dette repoet – automasjonen bruker Navs offentlige nettsider og din egen installerte nettleser. Mock-sidene, skriptene og promptene i repoet er skrevet for dette prosjektet.
