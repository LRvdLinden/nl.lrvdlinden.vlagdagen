// Belgische vlagdagen: KB van 5 juli 1974 (gewijzigd 2015) + gemeenschappen en gewesten.
// Zelfde regels als de app (BE/Shared/FlagDays.swift). Geen verschuiving bij zondag.

export const NATIONAL = ["queenMathilde", "royalFamily", "peacekeepers", "kingPhilippe", "labourDay",
  "councilOfEurope", "victoryDay", "europeDay", "kingAlbert", "albertPaolaWedding", "nationalDay",
  "nationalDay2", "nationalDay3", "queenPaola", "unitedNations", "armistice", "kingsFeast",
  "philippeMathildeWedding"];

export const REGIONAL = ["brusselsDay", "flemishCommunity", "walloonRegion", "frenchCommunity", "germanCommunity"];

export const FLAGS = {
  victoryDay: ["belgium"], armistice: ["belgium"], europeDay: ["europe"],
  brusselsDay: ["brussels"], flemishCommunity: ["flanders"], walloonRegion: ["wallonia"],
  frenchCommunity: ["fwb"], germanCommunity: ["german"],
};
export const flagsFor = (kind) => FLAGS[kind] || ["belgium", "europe"];
export const isRegional = (kind) => REGIONAL.includes(kind);
export const isHalfMast = (kind) => kind === "royalFamily";

const d = (y, m, day) => new Date(Date.UTC(y, m - 1, day));
const add = (date, n) => new Date(date.getTime() + n * 86400000);

export function flagDays(y) {
  let sun = d(y, 9, 1);
  while (sun.getUTCDay() !== 0) sun = add(sun, 1);
  const list = [
    ["queenMathilde", 1, 20], ["royalFamily", 2, 17], ["peacekeepers", 4, 7], ["kingPhilippe", 4, 15],
    ["labourDay", 5, 1], ["councilOfEurope", 5, 5], ["victoryDay", 5, 8], ["brusselsDay", 5, 8],
    ["europeDay", 5, 9], ["kingAlbert", 6, 6], ["albertPaolaWedding", 7, 2], ["flemishCommunity", 7, 11],
    ["nationalDay", 7, 21], ["nationalDay2", 7, 22], ["nationalDay3", 7, 23], ["queenPaola", 9, 11],
    ["frenchCommunity", 9, 27], ["unitedNations", 10, 24], ["armistice", 11, 11], ["kingsFeast", 11, 15],
    ["germanCommunity", 11, 15], ["philippeMathildeWedding", 12, 4],
  ].map(([kind, m, day]) => ({ kind, date: d(y, m, day) }));
  list.push({ kind: "walloonRegion", date: add(sun, 14) });
  return list.sort((a, b) => (a.date - b.date) || (isRegional(a.kind) - isRegional(b.kind)));
}

export const TIME_ZONE = "Europe/Brussels";
