// scripts/alert.mjs: what the weekly check does to the repository's issues, case by case, without a network.
import assert from "node:assert/strict";
import { test } from "node:test";
import { plan } from "../../scripts/alert.mjs";

const status = (state) => ({ state, checked: "2027-03-01", error: null });
const bot = (body, number = 7) => ({ number, body, user: { login: "github-actions[bot]" } });
const opened = plan(status("extended"), "report A", []);

test("nothing new and nothing open: silence", () => {
  assert.equal(plan(status("current"), "r", []).action, "none");
});
test("new figures open one issue with the report in it", () => {
  assert.equal(opened.action, "open");
  assert.match(opened.body, /report A/);
});
test("the same findings a week later say nothing", () => {
  assert.equal(plan({ ...status("extended"), checked: "2027-03-08" }, "report A", [bot(opened.body)]).action, "none");
});
test("different findings edit the same issue", () => {
  const p = plan(status("extended"), "report B", [bot(opened.body)]);
  assert.deepEqual([p.action, p.number], ["edit", 7]);
});
test("the issue closes once the study has caught up", () => {
  const p = plan(status("current"), "r", [bot(opened.body)]);
  assert.deepEqual([p.action, p.number], ["close", 7]);
});
test("a person's issue is never touched", () => {
  const theirs = { number: 3, body: opened.body, user: { login: "someone" } };
  assert.equal(plan(status("current"), "r", [theirs]).action, "none");
  assert.equal(plan(status("extended"), "report A", [theirs]).action, "open");
});
test("no answer fails the run and leaves the open issue alone", () => {
  assert.equal(plan({ ...status("unreachable"), error: "503" }, "r", [bot(opened.body)]).action, "fail");
});
