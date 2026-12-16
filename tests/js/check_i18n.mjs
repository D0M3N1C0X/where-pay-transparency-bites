// The explorer (dashboard/template.html) in English and Italian: both dictionaries carry the same keys, every
// country and NACE section in the data has its Italian name, and no placeholder is left unfilled in either language.
import { readFileSync } from "node:fs";

const root = new URL("../../", import.meta.url);
const html = readFileSync(new URL("dashboard/index.html", root), "utf8");
const D = JSON.parse(html.match(/<script id="data" type="application\/json">([\s\S]*?)<\/script>/)[1]);
const script = html.match(/<script>\n([\s\S]*?)<\/script>/)[1];
// Evaluate only the declarations of the dictionaries, not the page code.
const block = script.slice(script.indexOf("const T = {"), script.indexOf("const LANG_KEY"));
const { T, IT_COUNTRY, IT_SECTION } = new Function(`${block}; return { T, IT_COUNTRY, IT_SECTION };`)();

let failures = 0, checks = 0;
const ok = (cond, what) => { checks++; if (!cond) { failures++; console.error("missing:", what); } };
const en = Object.keys(T.en).sort(), it = Object.keys(T.it).sort();
for (const k of en) ok(it.includes(k), `Italian for "${k}"`);
for (const k of it) ok(en.includes(k), `English for "${k}"`);
for (const k of en) {
  const holes = (s) => (s.match(/\{\w+\}/g) || []).sort().join();
  ok(holes(T.en[k]) === holes(T.it[k]), `same placeholders in "${k}"`);
}
for (const c of D.countries) ok(IT_COUNTRY[c.geo], `Italian name of ${c.geo}`);
for (const s of D.sections) ok(IT_SECTION[s.code], `Italian name of section ${s.code}`);
for (const k of html.matchAll(/data-i18n(?:-html|-aria)?="(\w+)"/g)) ok(T.en[k[1]] && T.it[k[1]], `text for data-i18n "${k[1]}"`);
console.log(`${checks - failures} of ${checks} checks pass`);
process.exit(failures ? 1 : 0);
