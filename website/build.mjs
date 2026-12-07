// Bouwt de statische websites vlagdagen.nl en vlagdagen.be (NL + FR) naar website/dist/.
// Gebruik: node website/build.mjs   (daarna: python3 website/assets.py voor favicons en OG-afbeeldingen)
import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";
import * as NL from "./src/flagdays-nl.js";
import * as BE from "./src/flagdays-be.js";

const ROOT = path.dirname(fileURLToPath(import.meta.url));
const REPO = path.resolve(ROOT, "..");
const DIST = path.join(ROOT, "dist");
const YEARS = [2025, 2036];            // vlagdagen in de pagina en de agenda-bestanden
const BUILD = new Date();
const LASTMOD = BUILD.toISOString().slice(0, 10);
const YEAR = BUILD.getUTCFullYear();

const iso = (date) => date.toISOString().slice(0, 10);
const esc = (s) => String(s).replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;").replace(/"/g, "&quot;");
const write = (file, data) => { fs.mkdirSync(path.dirname(file), { recursive: true }); fs.writeFileSync(file, data); };
const copyDir = (from, to) => { fs.mkdirSync(to, { recursive: true }); for (const f of fs.readdirSync(from)) fs.copyFileSync(path.join(from, f), path.join(to, f)); };

// ---------- Teksten van de Belgische app (String Catalog) ----------
const XC = JSON.parse(fs.readFileSync(path.join(REPO, "BE/Shared/Localizable.xcstrings"), "utf8")).strings;
const T = (lang, key, ...args) => {
  const v = XC[key]?.localizations?.[lang]?.stringUnit?.value;
  if (v == null) throw new Error(`Ontbrekende vertaling ${lang}:${key}`);
  let i = 0;
  return v.replace(/%(\d\$)?(@|lld|d)/g, () => String(args[i++] ?? ""));
};

// ---------- App Store-badges (exact zoals aangeleverd door Léon) ----------
const BADGE = {
  nl: `<a href="https://apps.apple.com/nl/app/vlagdagen/id6739980379?itscg=30200&itsct=apps_box_badge&mttnsubad=6739980379" style="display: inline-block;"><img src="https://toolbox.marketingtools.apple.com/api/v2/badges/download-on-the-app-store/black/nl-nl?releaseDate=1736208000" alt="Download on the App Store" style="width: 246px; height: 82px; vertical-align: middle; object-fit: contain;" /></a>`,
  "be-nl": `<a href="https://apps.apple.com/nl/app/vlagdagen-be/id6740135147?itscg=30200&itsct=apps_box_badge&mttnsubad=6740135147" style="display: inline-block;"><img src="https://toolbox.marketingtools.apple.com/api/v2/badges/download-on-the-app-store/black/nl-nl?releaseDate=1736121600" alt="Download on the App Store" style="width: 246px; height: 82px; vertical-align: middle; object-fit: contain;" /></a>`,
  "be-fr": `<a href="https://apps.apple.com/nl/app/vlagdagen-be/id6740135147?itscg=30200&itsct=apps_box_badge&mttnsubad=6740135147" style="display: inline-block;"><img src="https://toolbox.marketingtools.apple.com/api/v2/badges/download-on-the-app-store/black/fr-fr?releaseDate=1736121600" alt="Download on the App Store" style="width: 261px; height: 82px; vertical-align: middle; object-fit: contain;" /></a>`,
};

// ---------- Iconen voor de app-functies ----------
const ICON = {
  bell: '<path d="M12 3a6 6 0 0 0-6 6v3.5L4.5 15h15L18 12.5V9a6 6 0 0 0-6-6Zm-2 14a2 2 0 0 0 4 0" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"/>',
  flag: '<path d="M5 21V4m0 0h11l-2 4 2 4H5" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"/>',
  cal: '<rect x="3.5" y="5" width="17" height="15" rx="3" fill="none" stroke="currentColor" stroke-width="1.8"/><path d="M3.5 10h17M8 3v4m8-4v4" stroke="currentColor" stroke-width="1.8" stroke-linecap="round"/>',
  widget: '<rect x="3.5" y="3.5" width="7" height="7" rx="2" fill="none" stroke="currentColor" stroke-width="1.8"/><rect x="13.5" y="3.5" width="7" height="7" rx="2" fill="none" stroke="currentColor" stroke-width="1.8"/><rect x="3.5" y="13.5" width="17" height="7" rx="2" fill="none" stroke="currentColor" stroke-width="1.8"/>',
  sun: '<circle cx="12" cy="12" r="4" fill="none" stroke="currentColor" stroke-width="1.8"/><path d="M12 2.5v2m0 15v2m9.5-9.5h-2m-15 0h-2m15.2-6.7-1.4 1.4M6.7 17.3l-1.4 1.4m0-13.4 1.4 1.4m10.6 10.6 1.4 1.4" stroke="currentColor" stroke-width="1.8" stroke-linecap="round"/>',
  map: '<path d="M9 4 3.5 6v14L9 18l6 2 5.5-2V4L15 6 9 4Zm0 0v14m6-12v14" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linejoin="round"/>',
  lock: '<rect x="5" y="10.5" width="14" height="10" rx="2.5" fill="none" stroke="currentColor" stroke-width="1.8"/><path d="M8 10.5V8a4 4 0 0 1 8 0v2.5" fill="none" stroke="currentColor" stroke-width="1.8"/>',
  globe: '<circle cx="12" cy="12" r="8.5" fill="none" stroke="currentColor" stroke-width="1.8"/><path d="M3.5 12h17M12 3.5c2.5 2.6 2.5 14.4 0 17m0-17c-2.5 2.6-2.5 14.4 0 17" fill="none" stroke="currentColor" stroke-width="1.8"/>',
};

// ================= Inhoud per site/taal =================
const NL_GUIDES = [
  { title: "De vlag hijsen", steps: [
    ["Juiste kant boven", "De rode baan hoort bovenaan, de witte in het midden, de blauwe onderaan. Zorg dat de vlag strak is, zonder kreuken."],
    ["Bevestig aan de lijn", "Haak de karabijnhaken van de vlag aan de lijn. De vlag hangt aan de buitenste kant van de mast."],
    ["Hijs helemaal in top", "Trek de lijn omhoog totdat de vlag volledig boven aan de mast hangt. Zet de lijn daarna stevig vast."],
    ["Controleer de stand", "De vlag moet vrij kunnen wapperen en mag de grond, bomen of gebouwen niet raken."]] },
  { title: "Halfstok vlaggen", steps: [
    ["Hijs eerst helemaal in top", "Begin altijd door de vlag helemaal naar boven te hijsen, tot de top van de mast."],
    ["Laat zakken tot een derde", "Laat de vlag daarna zakken tot hij op een derde van de masthoogte hangt, gemeten vanaf de top."],
    ["Zet de lijn vast", "Zet de lijn op deze positie vast. De vlag blijft hier hangen tijdens de hele herdenking."],
    ["Strijken: eerst weer in top", "Haal je de vlag in? Hijs hem dan eerst terug naar de top, en laat hem pas daarna helemaal zakken."]] },
  { title: "De wimpel bevestigen", steps: [
    ["Controleer of een wimpel hoort", "De oranje wimpel hoort alleen bij Koningsdag en de verjaardagen van koningin Máxima, prinses Beatrix en prinses Amalia."],
    ["Bevestig boven de vlag", "De wimpel komt boven de vlag, aan de top van de mast. De punt wijst van de mast af."],
    ["Hijs de vlag eronder", "Hijs daarna de vlag zoals normaal, zodat de wimpel boven wappert en de vlag eronder hangt."],
    ["Haal tegelijk in", "Strijk vlag en wimpel tegelijk. Bewaar de wimpel droog en opgerold voor de volgende keer."]] },
];
const NL_FAQ = [
  ["Wanneer mag ik de vlag uithangen?", "Altijd. Nederland heeft geen wet die bepaalt wanneer u mag vlaggen. Op de officiële vlagdagen hangt de vlag uit op gebouwen van de Rijksoverheid. Burgers, bedrijven en organisaties kunnen die vlaginstructie als richtlijn volgen. Dat is niet verplicht."],
  ["Hoe moet de vlag worden opgehangen?", "Rood boven, wit in het midden, blauw onder. De vlag mag nooit de grond raken of het verkeer hinderen, en moet vrij kunnen wapperen."],
  ["Wat zijn de regels voor de wimpel?", "De oranje wimpel gaat alleen uit op Koningsdag en op de verjaardagen van koningin Máxima, prinses Beatrix en de Prinses van Oranje (prinses Amalia). De wimpel hangt boven de vlag."],
  ["Mag je op een zondag vlaggen?", "Ja. Wel schuiven de meeste vaste vlagdagen een dag op als ze op een zondag of een christelijke feestdag vallen. Uitzonderingen zijn 4 en 5 mei: die blijven altijd op dezelfde datum. Koningsdag gaat bij een zondag naar zaterdag 26 april."],
  ["Wat zijn de regels voor halfstok vlaggen?", "Halfstok betekent dat de vlag op een derde van de masthoogte hangt, gemeten vanaf de top. Hijs de vlag eerst in top en laat hem dan zakken. Bij het strijken gaat hij eerst weer in top. Op 4 mei hangt de vlag halfstok van 18:00 uur tot zonsondergang. Een wimpel gaat nooit halfstok uit."],
  ["Mag ik een versleten vlag ophangen?", "Liever niet. Een gescheurde of verkleurde vlag doet afbreuk aan het nationale symbool. Vervang de vlag als de kleuren vervaagd zijn of de rafels zichtbaar worden."],
  ["Hoe vouw ik de vlag correct op?", "Vouw de vlag netjes in de lengte en daarna in de breedte, zonder dat hij de grond raakt. Berg de vlag altijd droog op; een vochtige vlag gaat schimmelen en verkleurt."],
  ["Mag ik de vlag ’s nachts laten hangen?", "Het is gebruik om de vlag niet te laten hangen tussen zonsondergang en zonsopkomst. Laat u hem toch hangen? Verlicht hem dan, zodat de kleuren goed zichtbaar zijn."],
  ["Mag ik meerdere vlaggen naast elkaar hangen?", "Ja. De Nederlandse vlag krijgt dan de ereplaats. Bij drie vlaggen is dat het midden; bij twee vlaggen rechts, gezien met de rug naar de vlaggen."],
  ["Zijn er speciale vlaginstructies voor rouwdagen?", "Ja. Bij een nationale ramp of het overlijden van een lid van het Koninklijk Huis kan de minister-president een speciale vlaginstructie uitgeven, bijvoorbeeld om halfstok te vlaggen."],
  ["Vlag uit bij bijzondere gebeurtenissen?", "Bij een geboorte, huwelijk of overlijden in het Koninklijk Huis kan de minister-president een speciale vlaginstructie afkondigen. Komt er een buitenlands staatshoofd op officieel bezoek, dan wordt alleen gevlagd in de gemeenten die worden bezocht."],
];

function beGuides(l) {
  return ["hoist", "halfmast", "order"].map((g) => ({
    title: T(l, `guide.${g}.title`),
    steps: [1, 2, 3, 4].map((i) => [T(l, `guide.${g}.${i}.title`), T(l, `guide.${g}.${i}.body`)]),
  }));
}
const beFaq = (l) => [1, 2, 3, 4, 5, 6, 7, 8, 9].map((i) => [T(l, `faq.${i}.q`), T(l, `faq.${i}.a`)]);

function beInstruction(l, kind) {
  if (BE.isHalfMast(kind)) return T(l, "instruction.halfmast");
  const flags = BE.flagsFor(kind);
  if (BE.isRegional(kind)) return T(l, "instruction.regional", T(l, `flag.${flags[0]}`));
  if (!flags.includes("belgium")) return T(l, "instruction.europeOnly");
  if (flags.includes("europe")) return T(l, "instruction.belgiumEurope");
  return T(l, "instruction.belgium");
}

const REGION_KINDS = {
  all: ["brusselsDay", "flemishCommunity", "walloonRegion", "frenchCommunity", "germanCommunity"],
  flanders: ["flemishCommunity"], wallonia: ["walloonRegion", "frenchCommunity"],
  brussels: ["brusselsDay", "flemishCommunity", "frenchCommunity"], german: ["germanCommunity", "walloonRegion"], none: [],
};

const SITES = [
  {
    id: "nl", site: "nl", host: "vlagdagen.nl", lang: "nl", htmlLang: "nl-NL", locale: "nl-NL", ogLocale: "nl_NL",
    dir: "vlagdagen.nl", prefix: "/", appName: "Vlagdagen", country: "Nederland", tz: NL.TIME_ZONE,
    appUrl: "https://apps.apple.com/nl/app/vlagdagen/id6739980379", badge: BADGE.nl, icon: "Vlagdagen/Assets.xcassets/AppIcon.appiconset/AppIcon-1024.png",
    theme: "#1D3863",
    meta: {
      title: "Mag de vlag vandaag uit? Alle vlagdagen | Vlagdagen",
      desc: "Mag de vlag vandaag uit? Alle officiële Nederlandse vlagdagen met wimpel- en halfstokregels. Zet ze gratis in je agenda of krijg een melding met de app.",
      ogTitle: "Mag de vlag vandaag uit?",
      ogAlt: "Vlagdagen: mag de vlag vandaag uit? Alle officiële Nederlandse vlagdagen, met de wapperende Nederlandse vlag en oranje wimpel.",
    },
    s: {
      skip: "Naar de inhoud", nav: ["Agenda", "App", "Handleiding", "Veelgestelde vragen"],
      question: "Mag de vlag vandaag uit?", yes: "Ja", no: "Nee",
      none: "Het is vandaag {date}. Geen officiële vlagdag.", todayIs: "Vandaag: {title}.",
      badgeHalf: "Halfstok", badgePennant: "Met wimpel", badgeLocal: "Alleen Den Haag", badgeRegional: "",
      seeAgenda: "Alle vlagdagen", nextHeader: "Volgende vlagdag", units: ["dagen", "uur", "min", "sec"],
      agendaEyebrow: "Agenda", agendaTitle: "Alle vlagdagen van het komende jaar",
      agendaLead: "De officiële vlagdagen volgens de vlaginstructie van de Rijksoverheid, met de juiste datum als een vlagdag op een zondag of feestdag valt.",
      subscribe: "Abonneer in je agenda", download: "Download .ics",
      rules: "Valt een vaste vlagdag op een zondag of een christelijke feestdag, dan schuift hij een dag op. Uitzonderingen zijn 4 en 5 mei. Valt 27 april op een zondag, dan is Koningsdag op zaterdag 26 april.",
      source: "Bron: vlaginstructie van de Rijksoverheid. Het agenda-abonnement werkt in Apple Agenda, Google Agenda en Outlook en blijft vanzelf actueel.",
      appEyebrow: "De app", appTitle: "Elke vlagdag een seintje, ’s ochtends op tijd",
      appLead: "Met de gratis Vlagdagen-app voor iPhone en iPad weet je altijd of de vlag uit mag. Zonder account en zonder tracking.",
      features: [["bell", "Ochtendmelding op elke vlagdag, op een tijd naar keuze"], ["flag", "Wimpel en halfstok: per dag uitgelegd"],
        ["cal", "Alle vlagdagen in je agenda met één tik"], ["widget", "Widgets voor het beginscherm en toegangsscherm"],
        ["sun", "Weeradvies: kan de vlag vandaag veilig uit?"], ["lock", "Gratis, geen account en geen tracking"]],
      phoneNext: "VOLGENDE VLAGDAG",
      guideEyebrow: "Handleiding", guideTitle: "Zo hang je de vlag goed uit", guideLead: "Stap voor stap uitgelegd: hijsen, halfstok vlaggen en de wimpel.",
      faqEyebrow: "Veelgestelde vragen", faqTitle: "Alles over de Nederlandse vlag", faqLead: "Antwoorden op de vragen die het vaakst gesteld worden.",
      privacy: "Privacyverklaring", madeBy: "Gemaakt door", more: ["Meer apps van de ontwikkelaar", "Apps voor iPhone, iPad, Apple TV en Homey", "Bekijk"],
      disclaimer: "Vlagdagen is geen website van de Rijksoverheid.",
    },
    guides: NL_GUIDES, faq: NL_FAQ,
  },
  ...["nl", "fr"].map((l) => ({
    id: `be-${l}`, site: "be", host: "vlagdagen.be", lang: l, htmlLang: `${l}-BE`, locale: `${l}-BE`, ogLocale: `${l}_BE`,
    dir: "vlagdagen.be", prefix: l === "nl" ? "/" : "/fr/", appName: "Vlagdagen BE", country: T(l, "splash.country"), tz: BE.TIME_ZONE,
    appUrl: "https://apps.apple.com/nl/app/vlagdagen-be/id6740135147", badge: BADGE[`be-${l}`], icon: "BE/VlagdagenBE/Resources/Assets.xcassets/AppIcon.appiconset/AppIcon-1024.png",
    theme: "#0D1018",
    meta: l === "nl" ? {
      title: "Mag de vlag vandaag uit? Vlagdagen België | Vlagdagen BE",
      desc: "Mag de vlag vandaag uit? Alle officiële Belgische vlagdagen plus de feestdagen van de gemeenschappen en gewesten. Gratis in je agenda of als melding.",
      ogTitle: "Mag de vlag vandaag uit?",
      ogAlt: "Vlagdagen BE: mag de vlag vandaag uit? Alle officiële Belgische vlagdagen, met de wapperende Belgische vlag.",
    } : {
      title: "Peut-on pavoiser aujourd’hui ? Belgique | Vlagdagen BE",
      desc: "Peut-on sortir le drapeau aujourd’hui ? Tous les jours de pavoisement officiels en Belgique et les fêtes des communautés et régions, dans votre agenda.",
      ogTitle: "Peut-on pavoiser aujourd’hui ?",
      ogAlt: "Vlagdagen BE : peut-on sortir le drapeau aujourd’hui ? Tous les jours de pavoisement officiels en Belgique, avec le drapeau belge qui flotte.",
    },
    s: l === "nl" ? {
      skip: "Naar de inhoud", nav: ["Agenda", "App", "Handleiding", "Veelgestelde vragen"],
      question: T(l, "today.question"), yes: T(l, "today.yes"), no: T(l, "today.no"),
      none: T(l, "today.none", "{date}"), todayIs: "Vandaag: {title}.",
      badgeHalf: T(l, "badge.halfmast"), badgePennant: "", badgeLocal: "", badgeRegional: T(l, "today.regional"),
      seeAgenda: "Alle vlagdagen", nextHeader: "Volgende vlagdag", units: [T(l, "countdown.days"), T(l, "countdown.hours"), T(l, "countdown.minutes"), T(l, "countdown.seconds")],
      agendaEyebrow: "Agenda", agendaTitle: "Alle vlagdagen van het komende jaar",
      agendaLead: "De officiële vlagdagen voor de openbare gebouwen in België, aangevuld met de feestdagen van je gemeenschap of gewest.",
      subscribe: "Abonneer in je agenda", download: "Download .ics", regionLabel: T(l, "settings.region"),
      rules: T(l, "agenda.rules"), source: T(l, "agenda.source"),
      appEyebrow: "De app", appTitle: "Elke vlagdag een seintje, ’s ochtends op tijd",
      appLead: "Met de gratis app Vlagdagen BE voor iPhone en iPad weet je altijd of de vlag uit mag. In het Nederlands en het Frans, zonder account en zonder tracking.",
      features: [["bell", T(l, "whatsnew.2")], ["cal", T(l, "whatsnew.3")], ["map", T(l, "whatsnew.4")], ["flag", T(l, "whatsnew.5")], ["widget", T(l, "whatsnew.6")], ["globe", T(l, "whatsnew.7")]],
      phoneNext: T(l, "next.header"),
      guideEyebrow: "Handleiding", guideTitle: "Zo hang je de vlag goed uit", guideLead: T(l, "guide.intro"),
      faqEyebrow: "Veelgestelde vragen", faqTitle: "Alles over de Belgische vlag", faqLead: T(l, "faq.intro"),
      privacy: "Privacyverklaring", madeBy: "Gemaakt door", more: ["Meer apps van de ontwikkelaar", "Apps voor iPhone, iPad, Apple TV en Homey", "Bekijk"],
      disclaimer: "Vlagdagen BE is geen website van de Belgische overheid.",
    } : {
      skip: "Aller au contenu", nav: ["Agenda", "App", "Guide", "Questions fréquentes"],
      question: T(l, "today.question"), yes: T(l, "today.yes"), no: T(l, "today.no"),
      none: T(l, "today.none", "{date}"), todayIs: "Aujourd’hui : {title}.",
      badgeHalf: T(l, "badge.halfmast"), badgePennant: "", badgeLocal: "", badgeRegional: T(l, "today.regional"),
      seeAgenda: "Tous les jours", nextHeader: "Prochain jour de pavoisement", units: [T(l, "countdown.days"), T(l, "countdown.hours"), T(l, "countdown.minutes"), T(l, "countdown.seconds")],
      agendaEyebrow: "Agenda", agendaTitle: "Tous les jours de pavoisement de l’année à venir",
      agendaLead: "Les jours de pavoisement officiels des bâtiments publics en Belgique, complétés par les fêtes de votre communauté ou région.",
      subscribe: "S’abonner dans l’agenda", download: "Télécharger .ics", regionLabel: T(l, "settings.region"),
      rules: T(l, "agenda.rules"), source: T(l, "agenda.source"),
      appEyebrow: "L’app", appTitle: "Un rappel à chaque jour de pavoisement, dès le matin",
      appLead: "Avec l’app gratuite Vlagdagen BE pour iPhone et iPad, vous savez toujours si le drapeau peut sortir. En français et en néerlandais, sans compte et sans pistage.",
      features: [["bell", T(l, "whatsnew.2")], ["cal", T(l, "whatsnew.3")], ["map", T(l, "whatsnew.4")], ["flag", T(l, "whatsnew.5")], ["widget", T(l, "whatsnew.6")], ["globe", T(l, "whatsnew.7")]],
      phoneNext: T(l, "next.header"),
      guideEyebrow: "Guide", guideTitle: "Bien pavoiser, pas à pas", guideLead: T(l, "guide.intro"),
      faqEyebrow: "Questions fréquentes", faqTitle: "Tout sur le drapeau belge", faqLead: T(l, "faq.intro"),
      privacy: "Politique de confidentialité", madeBy: "Réalisé par", more: ["Plus d’apps du développeur", "Apps pour iPhone, iPad, Apple TV et Homey", "Voir"],
      disclaimer: "Vlagdagen BE n’est pas un site des autorités belges.",
    },
    guides: beGuides(l), faq: beFaq(l), regions: Object.fromEntries(Object.keys(REGION_KINDS).map((r) => [r, T(l, `region.${r}`)])),
  })),
];

// ---------- Vlagdagen en dagteksten per site ----------
function siteData(S) {
  const days = [];
  for (let y = YEARS[0]; y <= YEARS[1]; y++) {
    const list = S.site === "nl" ? NL.flagDays(y) : BE.flagDays(y);
    for (const x of list) days.push({ k: x.kind, d: iso(x.date) });
  }
  const kinds = {};
  if (S.site === "nl") {
    for (const [k, v] of Object.entries(NL.KINDS)) {
      kinds[k] = { t: v.title, s: v.short, a: v.about, i: NL.instruction(k) };
      if (v.pennant) kinds[k].p = 1;
      if (v.halfMast) kinds[k].h = 1;
      if (v.localOnly) kinds[k].l = 1;
    }
  } else {
    for (const k of [...BE.NATIONAL, ...BE.REGIONAL]) {
      kinds[k] = { t: T(S.lang, `day.${k}.title`), s: T(S.lang, `day.${k}.short`), a: T(S.lang, `day.${k}.about`), i: beInstruction(S.lang, k) };
      if (BE.isHalfMast(k)) kinds[k].h = 1;
      if (BE.isRegional(k)) kinds[k].r = 1;
    }
  }
  return { days, kinds };
}

// ---------- Datumweergave tijdens het bouwen ----------
const fmt = (S, d, opts) => new Intl.DateTimeFormat(S.locale, { timeZone: "UTC", ...opts }).format(new Date(d + "T00:00:00Z"));

function badges(S, k) {
  const out = [];
  if (k.h) out.push(S.s.badgeHalf);
  if (k.p) out.push(S.s.badgePennant);
  if (k.l) out.push(S.s.badgeLocal);
  if (k.r) out.push(S.s.badgeRegional);
  return out.filter(Boolean).map((b) => `<span class="badge">${esc(b)}</span>`).join("");
}

function agendaItems(S, data) {
  const today = new Intl.DateTimeFormat("en-CA", { timeZone: S.tz }).format(BUILD);
  const end = new Intl.DateTimeFormat("en-CA", { timeZone: S.tz }).format(new Date(BUILD.getTime() + 366 * 86400000));
  return data.days.filter((x) => x.d >= today && x.d <= end).map((x) => {
    const k = data.kinds[x.k], b = badges(S, k);
    return `<li class="day reveal"><time datetime="${x.d}">${fmt(S, x.d, { day: "numeric" })}<small>${esc(fmt(S, x.d, { month: "short" }))}</small></time><div><h3>${esc(k.t)}</h3><p>${esc(fmt(S, x.d, { weekday: "long", day: "numeric", month: "long", year: "numeric" }))} · ${esc(k.i)}</p>${b ? `<div class="badges">${b}</div>` : ""}</div></li>`;
  }).join("\n        ");
}

// ---------- JSON-LD ----------
function jsonLd(S, url) {
  const graph = [
    { "@type": "WebSite", "@id": `https://${S.host}/#website`, url: `https://${S.host}/`, name: S.appName, inLanguage: S.site === "be" ? ["nl-BE", "fr-BE"] : "nl-NL", publisher: { "@id": "https://lrvdlinden.app/#person" } },
    { "@type": "Person", "@id": "https://lrvdlinden.app/#person", name: "Léon van der Linden", url: "https://lrvdlinden.app" },
    { "@type": "MobileApplication", name: S.appName, operatingSystem: "iOS, iPadOS", applicationCategory: "LifestyleApplication",
      inLanguage: S.site === "be" ? ["nl", "fr"] : "nl", url: S.appUrl, downloadUrl: S.appUrl, description: S.meta.desc,
      offers: { "@type": "Offer", price: "0", priceCurrency: "EUR" }, author: { "@id": "https://lrvdlinden.app/#person" } },
    { "@type": "FAQPage", "@id": `${url}#faq`, inLanguage: S.htmlLang,
      mainEntity: S.faq.map(([q, a]) => ({ "@type": "Question", name: q, acceptedAnswer: { "@type": "Answer", text: a } })) },
  ];
  return JSON.stringify({ "@context": "https://schema.org", "@graph": graph }).replace(/</g, "\\u003c");
}

// ---------- Pagina ----------
function page(S, data) {
  const url = `https://${S.host}${S.prefix}`;
  const og = `https://${S.host}/og/home-${S.lang}.png`;
  const be = S.site === "be";
  const alt = be ? SITES.find((x) => x.site === "be" && x.lang !== S.lang) : null;
  const icsAll = be ? `/ics/vlagdagen-${S.lang}-all.ics` : "/vlagdagen.ics";
  const config = {
    site: S.site, tz: S.tz, locale: S.locale, host: S.host, days: data.days, kinds: data.kinds,
    strings: { yes: S.s.yes, no: S.s.no, none: S.s.none, todayIs: S.s.todayIs, badgeHalf: S.s.badgeHalf, badgePennant: S.s.badgePennant, badgeLocal: S.s.badgeLocal, badgeRegional: S.s.badgeRegional },
    ...(be ? { regions: REGION_KINDS, icsBase: `/ics/vlagdagen-${S.lang}-` } : {}),
  };
  const hreflang = be ? `
  <link rel="alternate" hreflang="nl-BE" href="https://vlagdagen.be/">
  <link rel="alternate" hreflang="fr-BE" href="https://vlagdagen.be/fr/">
  <link rel="alternate" hreflang="x-default" href="https://vlagdagen.be/">` : "";
  const ogAlt = be ? `\n  <meta property="og:locale:alternate" content="${alt.ogLocale}">` : "";
  const nav = S.s.nav;
  const nextSample = data.days.find((x) => x.d > LASTMOD) || data.days[0];

  return `<!doctype html>
<html lang="${S.htmlLang}" class="site-${S.site}">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>${esc(S.meta.title)}</title>
  <meta name="description" content="${esc(S.meta.desc)}">
  <link rel="canonical" href="${url}">${hreflang}
  <meta name="theme-color" content="${S.theme}">
  <meta name="color-scheme" content="light dark">
  <link rel="icon" href="/favicon.ico" sizes="48x48">
  <link rel="icon" type="image/png" sizes="32x32" href="/favicon-32x32.png">
  <link rel="apple-touch-icon" href="/apple-touch-icon.png">
  <link rel="manifest" href="/site.webmanifest">
  <meta name="apple-itunes-app" content="app-id=${be ? "6740135147" : "6739980379"}">
  <meta property="og:type" content="website">
  <meta property="og:site_name" content="${esc(S.appName)}">
  <meta property="og:title" content="${esc(S.meta.title)}">
  <meta property="og:description" content="${esc(S.meta.desc)}">
  <meta property="og:url" content="${url}">
  <meta property="og:locale" content="${S.ogLocale}">${ogAlt}
  <meta property="og:image" content="${og}">
  <meta property="og:image:type" content="image/png">
  <meta property="og:image:width" content="1200">
  <meta property="og:image:height" content="630">
  <meta property="og:image:alt" content="${esc(S.meta.ogAlt)}">
  <meta name="twitter:card" content="summary_large_image">
  <meta name="twitter:title" content="${esc(S.meta.title)}">
  <meta name="twitter:description" content="${esc(S.meta.desc)}">
  <meta name="twitter:image" content="${og}">
  <meta name="twitter:image:alt" content="${esc(S.meta.ogAlt)}">
  <link rel="preload" href="/assets/fonts/fraunces-latin-700-normal.woff2" as="font" type="font/woff2" crossorigin>
  <link rel="preload" href="/assets/fonts/inter-latin-400-normal.woff2" as="font" type="font/woff2" crossorigin>
  <link rel="stylesheet" href="/assets/site.css?v=${LASTMOD}">
  <script type="application/ld+json">${jsonLd(S, url)}</script>
</head>
<body>
  <a class="skip" href="#main">${esc(S.s.skip)}</a>
  <header class="topbar">
    <div class="wrap">
      <a class="brand" href="${S.prefix}"><img src="/assets/icon-96.png" width="34" height="34" alt="">${esc(S.appName)}</a>
      <nav class="nav" aria-label="${esc(nav[0])}">
        <a href="#agenda">${esc(nav[0])}</a>
        <a href="#app">${esc(nav[1])}</a>
        <a class="hide-sm" href="#handleiding">${esc(nav[2])}</a>
        <a class="hide-sm" href="#faq">${esc(nav[3])}</a>${be ? `
        <span class="lang"><a href="/" hreflang="nl-BE" lang="nl"${S.lang === "nl" ? ' aria-current="true"' : ""}>NL</a><a href="/fr/" hreflang="fr-BE" lang="fr"${S.lang === "fr" ? ' aria-current="true"' : ""}>FR</a></span>` : ""}
      </nav>
    </div>
  </header>

  <main id="main">
    <section class="hero" aria-labelledby="q">
      <div class="wrap">
        <div>
          <p class="eyebrow" id="today-date">${esc(S.country)}</p>
          <h1 id="q">${esc(S.s.question)}</h1>
          <p class="answer" id="answer" aria-live="polite"></p>
          <p class="today-line" id="today-line"><noscript>${esc(S.s.rules)}</noscript></p>
          <div class="badges" id="today-badges"></div>
          <div class="cta">
            <span class="appstore">${S.badge}</span>
            <a class="btn-ghost" href="#agenda">${esc(S.s.seeAgenda)} <span aria-hidden="true">↓</span></a>
          </div>
        </div>
        <div class="flagpole" aria-hidden="true">
          <span class="mast"></span><span class="knob"></span>
          <canvas id="flag" width="560" height="460"></canvas>
        </div>
      </div>
    </section>

    <section class="next" aria-labelledby="next-h">
      <div class="wrap">
        <div class="next-card reveal">
          <div>
            <p class="eyebrow" id="next-h">${esc(S.s.nextHeader)}</p>
            <h2 class="serif" id="next-title" style="font-size:30px;margin:4px 0">${esc(data.kinds[nextSample.k].t)}</h2>
            <p class="date" id="next-date">${esc(fmt(S, nextSample.d, { weekday: "long", day: "numeric", month: "long", year: "numeric" }))}</p>
            <div class="badges" id="next-badges"></div>
          </div>
          <div class="countdown" role="timer" aria-live="off">
            ${S.s.units.map((u) => `<div><b>–</b><small>${esc(u)}</small></div>`).join("")}
          </div>
        </div>
      </div>
    </section>

    <section id="agenda" aria-labelledby="agenda-h">
      <div class="wrap">
        <div class="agenda-head">
          <div class="reveal">
            <p class="eyebrow">${esc(S.s.agendaEyebrow)}</p>
            <h2 id="agenda-h">${esc(S.s.agendaTitle)}</h2>
            <p class="lead">${esc(S.s.agendaLead)}</p>
          </div>
          <div class="agenda-tools reveal">${be ? `
            <label class="region-pick">${esc(S.s.regionLabel)}
              <select id="region">${Object.entries(S.regions).map(([k, v]) => `<option value="${k}">${esc(v)}</option>`).join("")}</select>
            </label>` : ""}
            <a class="primary" id="ics-subscribe" href="webcal://${S.host}${icsAll}">${esc(S.s.subscribe)}</a>
            <a id="ics-download" href="${icsAll}" download>${esc(S.s.download)}</a>
          </div>
        </div>
        <ul class="days" id="days">
        ${agendaItems(S, data)}
        </ul>
        <p class="note reveal">${esc(S.s.rules)}</p>
        <p class="note reveal">${esc(S.s.source)}</p>
      </div>
    </section>

    <section class="app" id="app" aria-labelledby="app-h">
      <div class="wrap">
        <div class="reveal">
          <p class="eyebrow">${esc(S.s.appEyebrow)}</p>
          <h2 id="app-h">${esc(S.s.appTitle)}</h2>
          <p class="lead">${esc(S.s.appLead)}</p>
          <ul class="features">
            ${S.s.features.map(([ic, t]) => `<li><svg viewBox="0 0 24 24" aria-hidden="true">${ICON[ic]}</svg><span>${esc(t)}</span></li>`).join("\n            ")}
          </ul>
          ${S.badge}
        </div>
        <div class="phone reveal" aria-hidden="true">
          <div class="screen">
            <span class="island"></span>
            <div class="q">${esc(S.s.question)}</div>
            <div class="a">${esc(S.s.yes)}</div>
            <div class="t">${esc(data.kinds[nextSample.k].t)}</div>
            <div class="i">${esc(data.kinds[nextSample.k].i)}</div>
            <div class="mini"><small>${esc(S.s.phoneNext.toUpperCase())}</small><div>${esc(data.kinds[nextSample.k].s)}</div><span>${esc(fmt(S, nextSample.d, { day: "numeric", month: "long" }))}</span></div>
          </div>
        </div>
      </div>
    </section>

    <section id="handleiding" aria-labelledby="guide-h">
      <div class="wrap">
        <div class="reveal">
          <p class="eyebrow">${esc(S.s.guideEyebrow)}</p>
          <h2 id="guide-h">${esc(S.s.guideTitle)}</h2>
          <p class="lead">${esc(S.s.guideLead)}</p>
        </div>
        <div class="guides">
          ${S.guides.map((g) => `<article class="guide reveal"><h3>${esc(g.title)}</h3><ol>${g.steps.map(([t, b]) => `<li><div><b>${esc(t)}</b><span>${esc(b)}</span></div></li>`).join("")}</ol></article>`).join("\n          ")}
        </div>
      </div>
    </section>

    <section id="faq" aria-labelledby="faq-h">
      <div class="wrap">
        <div class="reveal">
          <p class="eyebrow">${esc(S.s.faqEyebrow)}</p>
          <h2 id="faq-h">${esc(S.s.faqTitle)}</h2>
          <p class="lead">${esc(S.s.faqLead)}</p>
        </div>
        <div class="faq">
          ${S.faq.map(([q, a], i) => `<details class="reveal"${i === 0 ? " open" : ""}><summary>${esc(q)}</summary><p>${esc(a)}</p></details>`).join("\n          ")}
        </div>
      </div>
    </section>
  </main>

  <footer>
    <div class="wrap">
      <div>
        <p><strong style="color:#fff">${esc(S.appName)}</strong> · ${esc(S.s.madeBy)} <a href="https://lrvdlinden.app">Léon van der Linden</a></p>
        <p><a href="https://lrvdlinden.app/privacy">${esc(S.s.privacy)}</a>${be ? ` · <a href="${S.lang === "nl" ? "/fr/" : "/"}" hreflang="${alt.htmlLang}" lang="${alt.lang}">${alt.lang === "fr" ? "Version française" : "Nederlandstalige versie"}</a>` : ""}</p>
        <p>${esc(S.s.disclaimer)}</p>
        <p>© ${YEAR} ${esc(S.appName)}</p>
      </div>
      <a class="more-apps" href="https://lrvdlinden.app">
        <span class="logo" aria-hidden="true">LR</span>
        <span><b>${esc(S.s.more[0])}</b><span>${esc(S.s.more[1])}</span></span>
        <i>${esc(S.s.more[2])}</i>
      </a>
    </div>
  </footer>

  <script type="application/json" id="config">${JSON.stringify(config).replace(/</g, "\\u003c")}</script>
  <script src="/assets/app.js?v=${LASTMOD}" defer></script>
</body>
</html>
`;
}

// ---------- Agenda-bestanden (ICS) ----------
function fold(line) {
  const enc = new TextEncoder();
  if (enc.encode(line).length <= 75) return line;
  const parts = []; let cur = "", size = 0, limit = 75;
  for (const ch of line) {
    const n = enc.encode(ch).length;
    if (size + n > limit) { parts.push(cur); cur = ""; size = 0; limit = 74; }
    cur += ch; size += n;
  }
  parts.push(cur);
  return parts.join("\r\n ");
}
const icsEsc = (s) => s.replace(/\\/g, "\\\\").replace(/;/g, "\\;").replace(/,/g, "\\,").replace(/\n/g, "\\n");
const ymdc = (d) => d.replace(/-/g, "");
const nextDay = (d) => iso(new Date(new Date(d + "T00:00:00Z").getTime() + 86400000));

function ics({ name, desc, tz, prodid, events }) {
  const stamp = BUILD.toISOString().replace(/[-:]/g, "").replace(/\.\d{3}/, "");
  const lines = ["BEGIN:VCALENDAR", "VERSION:2.0", `PRODID:${prodid}`, "CALSCALE:GREGORIAN", "METHOD:PUBLISH",
    `X-WR-CALNAME:${icsEsc(name)}`, `X-WR-TIMEZONE:${tz}`, `X-WR-CALDESC:${icsEsc(desc)}`, "REFRESH-INTERVAL;VALUE=DURATION:P1D", "X-PUBLISHED-TTL:P1D"];
  for (const e of events) {
    lines.push("BEGIN:VEVENT", `UID:${e.uid}`, `DTSTAMP:${stamp}`, `DTSTART;VALUE=DATE:${ymdc(e.d)}`, `DTEND;VALUE=DATE:${ymdc(nextDay(e.d))}`,
      `SUMMARY:${icsEsc(e.summary)}`, `DESCRIPTION:${icsEsc(e.desc)}`, "TRANSP:TRANSPARENT", `CATEGORIES:${e.cat}`, "END:VEVENT");
  }
  lines.push("END:VCALENDAR");
  return lines.map(fold).join("\r\n") + "\r\n";
}

function nlIcs(data) {
  return ics({ name: "Nederlandse Vlagdagen", desc: "Alle officiële vlagdagen volgens de vlaginstructie van de Rijksoverheid", tz: NL.TIME_ZONE,
    prodid: "-//Vlagdagen.nl//Vlagdagen 2.0//NL",
    events: data.days.map((x) => {
      const k = data.kinds[x.k];
      const title = x.k === "prinsjesdag" ? "Prinsjesdag (alleen in Den Haag)" : k.t;
      return { uid: `${x.k}-${x.d.slice(0, 4)}@vlagdagen.nl`, d: x.d, summary: `🇳🇱 ${title}${k.p ? " (met wimpel)" : ""}`, desc: `${k.i}\nMeer info: https://vlagdagen.nl`, cat: "Vlagdag" };
    }) });
}
function beIcs(S, data, region) {
  const allowed = new Set(REGION_KINDS[region]);
  return ics({ name: T(S.lang, "calendar.name"), desc: S.meta.desc, tz: BE.TIME_ZONE, prodid: "-//Vlagdagen.be//Vlagdagen BE 2.0//" + S.lang.toUpperCase(),
    events: data.days.filter((x) => !data.kinds[x.k].r || allowed.has(x.k)).map((x) => {
      const k = data.kinds[x.k];
      return { uid: `${x.k}-${x.d.slice(0, 4)}-${S.lang}@vlagdagen.be`, d: x.d, summary: `${k.r ? "" : "🇧🇪 "}${k.t}`,
        desc: `${k.i}\n${S.lang === "fr" ? "Plus d’infos : https://vlagdagen.be/fr/" : "Meer info: https://vlagdagen.be"}`, cat: S.lang === "fr" ? "Pavoisement" : "Vlagdag" };
    }) });
}

// ---------- Overige bestanden ----------
const manifest = (S) => JSON.stringify({
  name: S.site === "be" ? "Vlagdagen BE" : "Vlagdagen", short_name: S.site === "be" ? "Vlagdagen BE" : "Vlagdagen",
  description: S.meta.desc, lang: S.htmlLang, start_url: "/", scope: "/", display: "standalone",
  background_color: S.theme, theme_color: S.theme,
  icons: [{ src: "/assets/icon-192.png", sizes: "192x192", type: "image/png" }, { src: "/assets/icon-512.png", sizes: "512x512", type: "image/png" }],
}, null, 2);

const robots = (host) => `User-agent: *\nAllow: /\n\nSitemap: https://${host}/sitemap.xml\n`;

function sitemap(host, be) {
  if (!be) return `<?xml version="1.0" encoding="UTF-8"?>
<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">
  <url><loc>https://${host}/</loc><lastmod>${LASTMOD}</lastmod></url>
</urlset>
`;
  const alts = `
    <xhtml:link rel="alternate" hreflang="nl-BE" href="https://vlagdagen.be/"/>
    <xhtml:link rel="alternate" hreflang="fr-BE" href="https://vlagdagen.be/fr/"/>
    <xhtml:link rel="alternate" hreflang="x-default" href="https://vlagdagen.be/"/>`;
  return `<?xml version="1.0" encoding="UTF-8"?>
<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9" xmlns:xhtml="http://www.w3.org/1999/xhtml">
  <url>
    <loc>https://vlagdagen.be/</loc>
    <lastmod>${LASTMOD}</lastmod>${alts}
  </url>
  <url>
    <loc>https://vlagdagen.be/fr/</loc>
    <lastmod>${LASTMOD}</lastmod>${alts}
  </url>
</urlset>
`;
}

function htaccess(host, nl) {
  const H = host.replace(/\./g, "\\.");
  return `# ${host} — Apache (.htaccess)
Options -Indexes
DirectoryIndex index.html
ErrorDocument 404 /404.html

RewriteEngine On
# Altijd https en zonder www
RewriteCond %{HTTPS} off [OR]
RewriteCond %{HTTP_HOST} ^www\\. [NC]
RewriteRule ^ https://${host}%{REQUEST_URI} [L,R=301]
${nl ? `
# Oud agenda-adres van de Base44-site en de app (webcal://vlagdagen.nl/api/functions/generateFlagDaysICS)
RewriteRule ^api/functions/generateFlagDaysICS/?$ /vlagdagen.ics [L]
` : ""}
AddType text/calendar .ics
AddType application/manifest+json .webmanifest
AddType font/woff2 .woff2
AddDefaultCharset utf-8
AddCharset utf-8 .ics .css .js .xml .txt .webmanifest

<IfModule mod_headers.c>
  Header always set X-Content-Type-Options "nosniff"
  Header always set Referrer-Policy "strict-origin-when-cross-origin"
  <FilesMatch "\\.(woff2|png|ico)$">
    Header set Cache-Control "public, max-age=31536000, immutable"
  </FilesMatch>
  <FilesMatch "\\.(css|js)$">
    Header set Cache-Control "public, max-age=604800"
  </FilesMatch>
  <FilesMatch "\\.(html|ics|xml|txt|webmanifest)$">
    Header set Cache-Control "public, max-age=3600"
  </FilesMatch>
</IfModule>

<IfModule mod_deflate.c>
  AddOutputFilterByType DEFLATE text/html text/css application/javascript text/calendar application/xml text/plain application/manifest+json image/svg+xml
</IfModule>
`;
}

const notFound = (S) => `<!doctype html>
<html lang="${S.htmlLang}" class="site-${S.site}"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>${S.lang === "fr" ? "Page introuvable" : "Pagina niet gevonden"} | ${esc(S.appName)}</title><meta name="robots" content="noindex">
<link rel="icon" href="/favicon.ico"><link rel="stylesheet" href="/assets/site.css?v=${LASTMOD}"></head>
<body><main class="hero" style="min-height:100vh;display:grid;place-items:center;text-align:center"><div class="wrap" style="display:block">
<p class="eyebrow">404</p><p class="answer" style="justify-content:center"><span class="word">${S.site === "be" ? "Oups" : "Oeps"}</span><span class="dot"></span></p>
<p class="today-line" style="margin:0 auto 24px">${S.site === "be" ? "Deze pagina bestaat niet. · Cette page n’existe pas." : "Deze pagina bestaat niet."}</p>
<a class="btn-ghost" href="/">${S.site === "be" ? "vlagdagen.be" : "vlagdagen.nl"}</a></div></main></body></html>
`;

// ================= Bouwen =================
fs.rmSync(DIST, { recursive: true, force: true });
for (const S of SITES) {
  const out = path.join(DIST, S.dir);
  const data = siteData(S);
  write(path.join(out, S.prefix, "index.html"), page(S, data));
  if (S.site === "nl") write(path.join(out, "vlagdagen.ics"), nlIcs(data));
  else for (const r of Object.keys(REGION_KINDS)) write(path.join(out, "ics", `vlagdagen-${S.lang}-${r}.ics`), beIcs(S, data, r));
  if (S.prefix === "/") {
    copyDir(path.join(ROOT, "assets/fonts"), path.join(out, "assets/fonts"));
    fs.copyFileSync(path.join(ROOT, "src/site.css"), path.join(out, "assets/site.css"));
    fs.copyFileSync(path.join(ROOT, "src/app.js"), path.join(out, "assets/app.js"));
    write(path.join(out, "site.webmanifest"), manifest(S));
    write(path.join(out, "robots.txt"), robots(S.host));
    write(path.join(out, "sitemap.xml"), sitemap(S.host, S.site === "be"));
    write(path.join(out, ".htaccess"), htaccess(S.host, S.site === "nl"));
    write(path.join(out, "404.html"), notFound(S));
  }
}
// Gegevens voor assets.py (favicons + OG-afbeeldingen)
write(path.join(DIST, "og.json"), JSON.stringify(SITES.map((S) => ({ id: S.id, dir: S.dir, lang: S.lang, site: S.site, title: S.meta.ogTitle, appName: S.appName, host: S.host,
  sub: S.site === "nl" ? "Alle officiële vlagdagen, met wimpel en halfstok" : S.lang === "nl" ? "Alle officiële vlagdagen van België en de gewesten" : "Tous les jours de pavoisement officiels en Belgique",
  icon: path.join(REPO, S.icon), alt: S.meta.ogAlt, url: `https://${S.host}${S.prefix}` })), null, 2));
console.log("Klaar:", fs.readdirSync(DIST).join(", "));
