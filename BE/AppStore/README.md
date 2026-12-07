# App Store-pakket: VlagDagen BE 2.0.0 (build 103)

Bundle ID `app.lrvdlinden.vlagdagen.be` · Apple ID 6740135147 · iPhone en iPad (iOS 17+)

## Wat staat hier
- `screenshots/nl-NL/iphone-6.3/` (1206 × 2622), `iphone-6.1/` (1179 × 2556), `ipad-13/` (2064 × 2752): 8 per toestel, uit de simulator (demo-modus), met kop en apparaatframe.
- `marketing/nl-NL/`: header (5244 × 2950, 3840 × 1646) en zoekresultaat (5244 × 2950, 3840 × 2560, 1920 × 1280).
- `metadata/`: teksten per taal (`nl-NL`, `fr-FR`, `en-US`), categorie, copyright, privacyteksten en App Review-informatie.
- `app-info.md`: algemene informatie, App Privacy (Data Not Collected), toegankelijkheid, leeftijd.

## Talen van de afbeeldingen
Alleen **nl-NL**, op verzoek van Léon. De app zelf is Nederlands en Frans; de Franse en Engelse winkelpagina's tonen in App Store Connect de Nederlandse screenshots zolang die taal geen eigen set heeft.

## Opnieuw maken
1. GitHub Actions → "Vlagdagen BE — App Store-screenshots" (branch `be-screenshots`, map `BE/AppStore/raw/`).
2. `python3 BE/scripts/compose_appstore.py <fonts-map>` (Fraunces + Inter).
3. `python3 BE/AppStore/build_metadata.py` voor de teksten (controleert de limieten).

## Uploadchecklist
- [ ] Versie 2.0.0 aanmaken, build 103 kiezen
- [ ] Oude screenshots van 1.0.0 vervangen door `screenshots/nl-NL/…`
- [ ] Teksten per taal plakken (nl-NL, fr-FR, en-US); fr-FR en en-US als lokalisatie toevoegen
- [ ] App Privacy: "Data Not Collected"
- [ ] App Review → Notes: `metadata/review_information/notes.txt`; telefoon en e-mail invullen (staan op TODO)
