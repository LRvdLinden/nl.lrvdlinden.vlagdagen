// Nederlandse vlagdagen volgens de vlaginstructie van de Rijksoverheid.
// Zelfde regels als de app (Shared/FlagDays.swift) en de agenda-feed.
// Werkt in de browser en in Node (ES-module).

export const KINDS = {
  beatrix: { title: "Verjaardag prinses Beatrix", short: "Prinses Beatrix", pennant: true,
    about: "Prinses Beatrix werd geboren op 31 januari 1938. Zij was van 1980 tot 2013 koningin der Nederlanden." },
  koningsdag: { title: "Koningsdag", short: "Koningsdag", pennant: true,
    about: "De verjaardag van koning Willem-Alexander (27 april 1967). Valt 27 april op een zondag, dan wordt Koningsdag op zaterdag 26 april gevierd." },
  dodenherdenking: { title: "Dodenherdenking", short: "Dodenherdenking", halfMast: true,
    about: "Op 4 mei herdenken we alle burgers en militairen die in het Koninkrijk der Nederlanden of waar ook ter wereld zijn omgekomen sinds het uitbreken van de Tweede Wereldoorlog. Om 20:00 uur twee minuten stilte." },
  bevrijdingsdag: { title: "Bevrijdingsdag", short: "Bevrijdingsdag",
    about: "Op 5 mei vieren we de bevrijding van Nederland in 1945, en staan we stil bij vrijheid, democratie en rechtsstaat." },
  maxima: { title: "Verjaardag koningin Máxima", short: "Koningin Máxima", pennant: true,
    about: "Koningin Máxima werd geboren op 17 mei 1971." },
  veteranendag: { title: "Veteranendag", short: "Veteranendag",
    about: "Op de laatste zaterdag van juni eren we veteranen die zich hebben ingezet voor vrede en veiligheid. Het nationale defilé is in Den Haag." },
  "einde-wo2": { title: "Formeel einde Tweede Wereldoorlog", short: "Einde WOII",
    about: "Op 15 augustus 1945 capituleerde Japan. Daarmee kwam formeel een einde aan de Tweede Wereldoorlog, ook in het voormalig Nederlands-Indië." },
  prinsjesdag: { title: "Prinsjesdag", short: "Prinsjesdag", localOnly: true,
    about: "Op de derde dinsdag van september opent de koning het parlementaire jaar met de Troonrede. Alleen in Den Haag wordt gevlagd." },
  amalia: { title: "Verjaardag prinses Catharina-Amalia", short: "Prinses Amalia", pennant: true,
    about: "Prinses Catharina-Amalia, de Prinses van Oranje, werd geboren op 7 december 2003." },
  koninkrijksdag: { title: "Koninkrijksdag", short: "Koninkrijksdag",
    about: "Op 15 december 1954 werd het Statuut voor het Koninkrijk der Nederlanden ondertekend." },
};

export function instruction(kind) {
  const k = KINDS[kind];
  if (k.halfMast) return "Vlag halfstok van 18:00 uur tot zonsondergang.";
  if (k.localOnly) return "Alleen in Den Haag wordt gevlagd.";
  return k.pennant ? "Vlag in top, met oranje wimpel." : "Vlag in top, zonder wimpel.";
}

const d = (y, m, day) => new Date(Date.UTC(y, m - 1, day));
const add = (date, n) => new Date(date.getTime() + n * 86400000);
const same = (a, b) => a.getTime() === b.getTime();

function easter(y) {
  const a = y % 19, b = Math.floor(y / 100), c = y % 100, dd = Math.floor(b / 4), e = b % 4;
  const f = Math.floor((b + 8) / 25), g = Math.floor((b - f + 1) / 3);
  const h = (19 * a + b - dd - g + 15) % 30, i = Math.floor(c / 4), k = c % 4;
  const l = (32 + 2 * e + 2 * i - h - k) % 7, m = Math.floor((a + 11 * h + 22 * l) / 451);
  return d(y, Math.floor((h + l - 7 * m + 114) / 31), ((h + l - 7 * m + 114) % 31) + 1);
}

function blocked(date) {
  if (date.getUTCDay() === 0) return true;
  const y = date.getUTCFullYear(), e = easter(y);
  return [e, add(e, 1), add(e, 39), add(e, 49), add(e, 50), d(y, 12, 25), d(y, 12, 26)].some((x) => same(x, date));
}

function shift(date) { let x = date; while (blocked(x)) x = add(x, 1); return x; }

/** Vlagdagen van een jaar: [{kind, date (UTC-middernacht), official}] */
export function flagDays(y) {
  const king = d(y, 4, 27);
  let vet = d(y, 6, 30);
  while (vet.getUTCDay() !== 6) vet = add(vet, -1);
  let tue = d(y, 9, 1);
  while (tue.getUTCDay() !== 2) tue = add(tue, 1);
  const fixed = (kind, m, day, canShift = true) => {
    const official = d(y, m, day);
    return { kind, date: canShift ? shift(official) : official, official };
  };
  return [
    fixed("beatrix", 1, 31),
    { kind: "koningsdag", date: blocked(king) ? d(y, 4, 26) : king, official: king },
    fixed("dodenherdenking", 5, 4, false),
    fixed("bevrijdingsdag", 5, 5, false),
    fixed("maxima", 5, 17),
    { kind: "veteranendag", date: vet, official: vet },
    fixed("einde-wo2", 8, 15),
    { kind: "prinsjesdag", date: add(tue, 14), official: add(tue, 14) },
    fixed("amalia", 12, 7),
    fixed("koninkrijksdag", 12, 15),
  ].sort((a, b) => a.date - b.date);
}

export const TIME_ZONE = "Europe/Amsterdam";
