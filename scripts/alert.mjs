// Turns the result of scripts/check.R into at most one open issue: opened when Eurostat has figures the study does
// not, edited when the findings change, closed once the study has caught up. A week with nothing new posts nothing.
//
//   node scripts/alert.mjs <folder with data-status.json and report.md>
//
// Needs GITHUB_REPOSITORY and GITHUB_TOKEN (issues: write). Node only, no packages.
import { createHash } from "node:crypto";
import { readFileSync } from "node:fs";
import { pathToFileURL } from "node:url";

export const LABEL = "eurostat-data";
const BOT = "github-actions[bot]";
const UPDATE_DUE = ["revised", "extended", "new_survey"];
const TITLE = {
  revised: "Eurostat has revised figures the study uses",
  extended: "Eurostat has published new figures: the study needs an update",
  new_survey: "The next Structure of Earnings Survey is out",
};

const marker = (report) => `<!-- findings:${createHash("sha256").update(report).digest("hex").slice(0, 16)} -->`;

// What to do, given the result of the check and the issues now open. No network, so the tests cover every case.
export function plan(status, report, open) {
  if (status.state === "unreachable") return { action: "fail", reason: status.error || "Eurostat did not answer" };
  // Only the issue this script opened counts: a person's issue is never edited or closed.
  const mine = open.find((i) => i.user?.login === BOT && !i.pull_request);
  if (!UPDATE_DUE.includes(status.state)) {
    return mine
      ? { action: "close", number: mine.number, comment: `The study matches Eurostat again (checked ${status.checked}).` }
      : { action: "none" };
  }
  const mark = marker(report);
  const title = TITLE[status.state];
  const body = `${report.trim()}\n\n_Found by the weekly check on ${status.checked}. This issue closes by itself once the study is updated._\n\n${mark}`;
  if (!mine) return { action: "open", title, body };
  if (mine.body?.includes(mark)) return { action: "none" };
  return {
    action: "edit", number: mine.number, title, body,
    comment: `The findings changed on ${status.checked}: the description above is the current one.`,
  };
}

async function main(folder) {
  const { GITHUB_REPOSITORY: repo, GITHUB_TOKEN: token, GITHUB_API_URL: host = "https://api.github.com" } = process.env;
  const call = async (method, path, payload) => {
    const r = await fetch(`${host}/repos/${repo}${path}`, {
      method, body: payload && JSON.stringify(payload),
      headers: { authorization: `Bearer ${token}`, accept: "application/vnd.github+json", "content-type": "application/json" },
    });
    if (!r.ok) throw new Error(`${method} ${path}: ${r.status} ${await r.text()}`);
    return r.json();
  };
  const status = JSON.parse(readFileSync(`${folder}/data-status.json`, "utf8"));
  const report = readFileSync(`${folder}/report.md`, "utf8");
  const open = await call("GET", `/issues?state=open&labels=${LABEL}&per_page=100`);
  const p = plan(status, report, open);
  if (p.action === "open") {
    // The label is created with the first issue; the owner is assigned so that GitHub notifies them.
    const issue = await call("POST", "/issues", { title: p.title, body: p.body, labels: [LABEL], assignees: [repo.split("/")[0]] });
    console.log(`Opened issue ${issue.number}`);
  } else if (p.action === "edit") {
    await call("PATCH", `/issues/${p.number}`, { title: p.title, body: p.body });
    await call("POST", `/issues/${p.number}/comments`, { body: p.comment });
    console.log(`Updated issue ${p.number}`);
  } else if (p.action === "close") {
    await call("POST", `/issues/${p.number}/comments`, { body: p.comment });
    await call("PATCH", `/issues/${p.number}`, { state: "closed", state_reason: "completed" });
    console.log(`Closed issue ${p.number}`);
  } else if (p.action === "fail") {
    // On the weekly run a red mark is the alert: GitHub writes to whoever maintains the schedule. On a push it is
    // only a warning, because the change being published has nothing to do with it.
    const weekly = process.env.GITHUB_EVENT_NAME === "schedule";
    console.log(`::${weekly ? "error" : "warning"}::The check could not be completed: ${p.reason.replace(/\s+/g, " ")}`);
    process.exit(weekly ? 1 : 0);
  } else {
    console.log("Nothing new to say");
  }
}

if (import.meta.url === pathToFileURL(process.argv[1] ?? "").href) await main(process.argv[2] ?? "_check");
