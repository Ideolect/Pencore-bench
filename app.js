// Ideolect · Pencore | pencore-bench | SPDX-License-Identifier: Apache-2.0 | (c) 2026 Mahammadali Palsaniya (Ideolect)
"use strict";

const data = globalThis.PENCORE_SCOREBOARD;
const root = document.getElementById("app");

function el(tag, text, className) {
  const node = document.createElement(tag);
  if (text !== undefined && text !== null) node.textContent = String(text);
  if (className) node.className = className;
  return node;
}

function link(href, text) {
  const a = el("a", text || href);
  if (typeof href === "string" && href.startsWith("https://")) {
    a.href = href;
    a.rel = "noreferrer noopener";
  } else {
    a.removeAttribute("href");
  }
  return a;
}

function rate(value) {
  if (value === null || value === undefined) return "NOT RUN";
  return (value * 100).toFixed(1).replace(/\.0$/, "") + "%";
}

function ms(value) {
  if (value === null || value === undefined) return "NOT RUN";
  if (value < 1000) return value + " ms";
  return (value / 1000).toFixed(2) + " s";
}

function money(value, status, priced) {
  if (status) return "NOT RUN";
  if (priced === false) return "NOT PRICED (0 in the run)";
  if (value === null || value === undefined) return "NOT RUN";
  return "USD " + value.toFixed(4);
}

function date(value, empty) {
  if (!Number.isSafeInteger(value) || value <= 0) return empty;
  return new Date(value * 1000).toISOString().slice(0, 10);
}

function cell(row, content, numeric) {
  const td = document.createElement("td");
  if (numeric) td.className = "num";
  if (content instanceof Node) td.append(content);
  else if (content !== undefined && content !== null) td.textContent = String(content);
  return td;
}

function table(headers, rows, caption) {
  const t = el("table");
  if (caption) t.append(el("caption", caption));
  const head = el("tr");
  for (const h of headers) {
    const th = el("th", h.label);
    if (h.numeric) th.className = "num";
    head.append(th);
  }
  const thead = el("thead");
  thead.append(head);
  t.append(thead);
  const body = el("tbody");
  for (const row of rows) {
    const tr = el("tr");
    for (const c of row) tr.append(c);
    body.append(tr);
  }
  t.append(body);
  return t;
}

function renderSummary() {
  const measured = data.runs.flatMap((run) => run.sets).filter((s) => !s.status);
  const wrap = el("section");
  wrap.append(el("h2", "What is measured"));
  const stats = el("div", undefined, "stats");
  const recordValue = (value) => data.record.not_run && data.record.records.length === 0 && value === 0 ? "NOT RUN" : value;
  const items = [
    [data.runs.length, "committed runs"],
    [measured.length, "measured sets"],
    [recordValue(data.record.stats.reported), "reported"],
    [recordValue(data.record.stats.answered), "answered"],
    [recordValue(data.record.stats.published), "published"],
  ];
  for (const [value, label] of items) {
    const card = el("div", undefined, "stat");
    card.append(el("strong", value), el("span", label));
    stats.append(card);
  }
  wrap.append(stats);
  wrap.append(el("p", "A set with no run is NOT RUN, never zero. Cost is model spend only when a price was supplied; a zero without a price is not a free run.", "muted"));
  return wrap;
}

function renderRun(run) {
  const section = el("section", undefined, "run");
  section.append(el("h2", run.source));
  const meta = el("p", undefined, "muted");
  meta.append(
    el("span", "bench commit: " + run.bench_commit),
    el("br"),
    el("span", "core commit: " + (run.core_commit || "NOT RECORDED (this run predates core commit capture)")),
    el("br"),
    el("span", "date: " + run.date),
    el("br"),
    el("span", "version: " + (run.version || "NOT RECORDED")),
  );
  section.append(meta);
  const cmd = el("pre");
  cmd.append(el("code", run.command));
  section.append(cmd);

  const headers = [
    { label: "Set" }, { label: "Status" }, { label: "Recall", numeric: true },
    { label: "Precision", numeric: true }, { label: "False-positive rate", numeric: true },
    { label: "Cost per proven bug", numeric: true }, { label: "Time to first proof", numeric: true },
    { label: "Replay", numeric: true }, { label: "Seed", numeric: true },
  ];
  const rows = run.sets.map((s) => [
    cell(null, s.set),
    cell(null, s.status || "measured"),
    cell(null, rate(s.recall), true),
    cell(null, rate(s.precision), true),
    cell(null, rate(s.false_positive_rate), true),
    cell(null, money(s.cost_usd_per_proven, s.status, s.priced), true),
    cell(null, ms(s.time_to_first_proof_ms), true),
    cell(null, rate(s.replay_success), true),
    cell(null, s.seed, true),
  ]);
  for (const row of rows) {
    const statusCell = row[1];
    statusCell.className = statusCell.textContent !== "measured" ? "status" : "ok";
  }
  section.append(table(headers, rows, "Per set, from " + run.source));
  for (const s of run.sets) {
    if (!s.cwe_classes || s.cwe_classes.length === 0) continue;
    const cweHeaders = [
      { label: "CWE" }, { label: "Class" }, { label: "Bugs", numeric: true },
      { label: "Found", numeric: true }, { label: "Recall", numeric: true },
      { label: "Precision", numeric: true }, { label: "Cost per proven bug", numeric: true },
      { label: "Time to first proof", numeric: true },
    ];
    const cweRows = s.cwe_classes.map((c) => [
      cell(null, c.cwes && c.cwes.length ? c.cwes.join(", ") : "no CWE"),
      cell(null, c.class), cell(null, c.bugs, true),
      cell(null, c.found, true), cell(null, rate(c.recall), true),
      cell(null, rate(c.precision), true),
      cell(null, c.cost_usd_per_proven === null ? "NOT RUN (measured per set)" : money(c.cost_usd_per_proven, s.status), true),
      cell(null, c.time_to_first_proof_ms === null ? "NOT RUN (measured per set)" : ms(c.time_to_first_proof_ms), true),
    ]);
    section.append(table(cweHeaders, cweRows, s.set + " by CWE class"));
  }
  return section;
}

function renderProjects() {
  const section = el("section");
  section.append(el("h2", "Projects chosen by a person"));
  const p = data.projects;
  if (p.projects.length === 0 && p.chosen_by === "NOT RECORDED") {
    section.append(el("p", p.evidence, "muted"));
    return section;
  }
  section.append(el("p", "Chosen by " + p.chosen_by + " on " + p.chosen_on + ". Evidence: " + p.evidence, "muted"));
  const headers = [
    { label: "Project" }, { label: "Version" }, { label: "Licence" },
    { label: "Security policy" }, { label: "How a person reports" }, { label: "Scope" },
  ];
  const rows = p.projects.map((project) => [
    cell(null, project.name), cell(null, project.version || "NOT PINNED"),
    cell(null, project.licence), cell(null, link(project.security_policy, "policy")),
    cell(null, project.reporting + (project.contact ? " (" + project.contact + ")" : "")),
    cell(null, project.scope + (project.allowed ? "" : " — not allowed")),
  ]);
  section.append(table(headers, rows));
  return section;
}

function renderRecord() {
  const section = el("section");
  section.append(el("h2", "Reported, answered, published"));
  if (data.record.not_run) section.append(el("p", data.record.not_run, "muted"));
  const headers = [
    { label: "Project" }, { label: "Bug" }, { label: "CWE" }, { label: "Version" },
    { label: "Reported" }, { label: "Answered" }, { label: "Published" }, { label: "Why public" },
  ];
  const rows = data.record.records.map((r) => [
    cell(null, r.project), cell(null, r.name), cell(null, r.cwe || ""), cell(null, r.version || ""),
    cell(null, date(r.reported_at, "NOT RECORDED")),
    cell(null, date(r.answered_at, "NOT ANSWERED")),
    cell(null, date(r.published_at, "NOT PUBLISHED")),
    cell(null, r.public_basis),
  ]);
  section.append(table(headers, rows));
  return section;
}

if (!data) {
  root.append(el("p", "No scoreboard data was loaded. Rebuild with ./rebuild.sh."));
} else {
  root.append(renderSummary());
  for (const run of data.runs) root.append(renderRun(run));
  root.append(renderProjects(), renderRecord());
}
