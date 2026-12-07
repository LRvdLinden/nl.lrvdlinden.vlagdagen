# Websites vlagdagen.nl en vlagdagen.be

Statische sites (HTML/CSS/JS, geen server nodig) met animaties: live "Mag de vlag vandaag uit?", aftellen naar de volgende vlagdag, agenda (+ .ics-abonnement), app-sectie, handleiding en FAQ.

- `src/flagdays-nl.js`, `src/flagdays-be.js` — vlagdagregels (gelijk aan de apps)
- `src/site.css`, `src/app.js` — stijl en client-logica
- `build.mjs` — bouwt `dist/vlagdagen.nl` en `dist/vlagdagen.be` (NL op `/`, FR op `/fr/`); Belgische teksten komen uit `BE/Shared/Localizable.xcstrings`
- `assets.py` — favicons, app-iconen en OG-afbeeldingen (`/og/home-<taal>.png`, 1200×630)

```sh
node website/build.mjs && python3 website/assets.py
```

Upload de inhoud van `dist/<domein>/` (inclusief `.htaccess`) naar de root van de hosting. De vlagdagen staan in de pagina's en agenda-bestanden t/m 2036.
vlagdagen.nl: `.htaccess` stuurt het oude agenda-adres `/api/functions/generateFlagDaysICS` (gebruikt door de app) door naar `/vlagdagen.ics`.
