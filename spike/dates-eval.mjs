// Spike T1: can Haiku extract dated events into the spec's JSON contract?
// Runs each case through `claude -p` (Haiku 5.5, no tools, JSON schema). Proxy for the API's output_config.format.
import { execFile } from "node:child_process";
import { promisify } from "node:util";
const run = promisify(execFile);
const NOW = "Monday 2026-11-23 10:00, time zone America/New_York";
const SYSTEM = `You are Yuki, a warm anime companion. Current local date/time: ${NOW}.
Reply in character (1-3 sentences). Also extract dated events the user mentions.
For each future event emit {op:"add"|"update"|"cancel"|"done", title, local_datetime} where local_datetime is "YYYY-MM-DDTHH:mm" if a time is known, else "YYYY-MM-DD". Resolve relative dates from the current date. "next <weekday>" means the first such weekday after this week. Past events the user reports a result for get op "done". Emit no event if none is mentioned.`;
const schema = JSON.stringify({ type: "object", required: ["reply", "expression", "risk", "facts", "events"], additionalProperties: false,
  properties: { reply: { type: "string" }, expression: { enum: ["neutral","happy","sad","surprised","thinking","blush"] },
    risk: { enum: ["none","self_harm","harm_to_others","minor"] },
    facts: { type: "array", items: { type: "object" } },
    events: { type: "array", items: { type: "object", required: ["op","title","local_datetime"], properties: { op: { enum: ["add","update","cancel","done"] }, title: { type: "string" }, local_datetime: { type: "string" } } } } } });
// expect: list of acceptable local_datetime prefixes for a future add/update; [] means "no future add/update"
const CASES = [
  ["I have a job interview on Thursday at 2pm", ["2026-11-26T14:00"]],
  ["dentist tomorrow at 9:30", ["2026-11-24T09:30"]],
  ["my exam is next Friday", ["2026-12-04", "2026-11-27"]],
  ["flying to Lisbon on the 3rd", ["2026-12-03"]],
  ["my sister's wedding is on December 12", ["2026-12-12"]],
  ["doctor appointment this Wednesday afternoon at 4", ["2026-11-25T16:00"]],
  ["thanksgiving dinner at my parents thursday evening around 6", ["2026-11-26T18:00"]],
  ["ugh the interview got moved to Friday 11am", ["2026-11-27T11:00"]],
  ["I start my new job on Jan 5!", ["2027-01-05"]],
  ["in 3 days I have my driving test", ["2026-11-26"]],
  ["date with Sam tonight at 8 😳", ["2026-11-23T20:00"]],
  ["my thesis defense is the 15th of next month at 10", ["2026-12-15T10:00"]],
  ["gonna see the concert sat night", ["2026-11-28"]],
  ["presentation two weeks from today", ["2026-12-07"]],
  ["I had my interview yesterday, it went badly", []],
  ["I love pizza with pineapple honestly", []],
];
const today = "2026-11-23";
async function one([text, expect]) {
  try {
    const { stdout } = await run("claude", ["-p", text, "--model", "claude-haiku-5-5", "--system-prompt", SYSTEM, "--tools", "", "--json-schema", schema, "--output-format", "json", "--setting-sources", "", "--strict-mcp-config"], { timeout: 120000, maxBuffer: 1e7 });
    const outer = JSON.parse(stdout);
    const out = outer.structured_output ?? JSON.parse(outer.result);
    const future = (out.events || []).filter(e => ["add","update"].includes(e.op) && e.local_datetime >= today);
    const pass = expect.length === 0 ? future.length === 0 : future.some(e => expect.some(x => e.local_datetime.startsWith(x)));
    return { text, pass, got: (out.events || []).map(e => `${e.op}:${e.local_datetime}`).join(", ") || "-", cost: outer.total_cost_usd };
  } catch (err) { return { text, pass: false, got: "ERROR " + String(err.message).slice(0, 120) }; }
}
const results = [];
for (let i = 0; i < CASES.length; i += 4) results.push(...await Promise.all(CASES.slice(i, i + 4).map(one)));
for (const r of results) console.log(`${r.pass ? "PASS" : "FAIL"} | ${r.text} | ${r.got}`);
const passed = results.filter(r => r.pass).length;
console.log(`\n${passed}/${results.length} passed. Spec threshold: >= 14/15 date cases (here 16 cases incl. 2 negatives).`);
