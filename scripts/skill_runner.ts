import fs from "node:fs";
import path from "node:path";

export interface SkillInputSpec {
  field: string;
  detail: string;
}

export interface WorkflowStepSpec {
  stepTitle: string;
  actions: string[];
}

export interface SkillSpecification {
  id: string;
  slug: string;
  title: string;
  description: string;
  category: string;
  language: string;
  inputsRequired: SkillInputSpec[];
  workflowSteps: WorkflowStepSpec[];
  rules: string[];
  pitfalls: string[];
  checklist: string[];
}

export interface ValidationSummary {
  slug: string;
  ready: boolean;
  readinessPercent: number;
  presentFields: string[];
  missingFields: string[];
}

export const SKILL_SPEC: SkillSpecification = {
  "id": "224",
  "slug": "dat-automated-weekly-analytics-memo",
  "title": "Generating Concise Weekly Business Performance Memos from Data",
  "description": "Synthesizes weekly KPI tables, cohort metrics, and operational logs into a crisp, executive-ready Weekly Business Review (WBR) memo separating true signal from calendar noise.",
  "category": "Data Analytics & Spreadsheets",
  "language": "en",
  "nd30Compliant": false,
  "inputsRequired": [
    {
      "field": "Weekly KPI Dataset",
      "detail": "Current week, prior week, 4-week average, YoY, and Plan/Target figures."
    },
    {
      "field": "Dimension Breakdowns",
      "detail": "Channel, product, region, or segment cuts explaining aggregate movements."
    },
    {
      "field": "Context & Events Log",
      "detail": "Launches, outages, promos, or holidays occurring during the reporting week."
    },
    {
      "field": "Audience & Format",
      "detail": "Target readers (Exec, Growth, Ops) and length constraint (e.g., 1-page Slack/email/doc)."
    }
  ],
  "workflowSteps": [
    {
      "stepTitle": "Validate Data Completeness and Calendar Effects",
      "actions": [
        "Confirm all 7 days of the reporting week are complete and reconciled; flag any late-arriving data.",
        "Note holidays, paydays, or promotional timing shifts compared to prior week or prior year."
      ]
    },
    {
      "stepTitle": "Identify Top Variances and Root Drivers",
      "actions": [
        "Compute WoW %, YoY %, and vs-Plan % for each core KPI.",
        "Decompose the largest aggregate movements by segment/channel to isolate what actually drove the change (mix shift vs rate change)."
      ]
    },
    {
      "stepTitle": "Draft Executive Summary (BLUF)",
      "actions": [
        "Write a 3-bullet 'Bottom Line Up Front' summary stating overall health, biggest win, and biggest risk.",
        "Keep prose concrete with exact numbers and direction (e.g., 'Net Revenue +6.2% WoW to $412K, +2.1% vs Plan')."
      ]
    },
    {
      "stepTitle": "Assemble Scannable KPI Table and Deep-Dives",
      "actions": [
        "Present a compact KPI scorecard table (Metric, Actual, WoW, YoY, vs Plan, Status).",
        "Add 2-3 short driver callouts explaining key movements and listing concrete next actions with owners."
      ]
    },
    {
      "stepTitle": "Verify Actionability and Distribute",
      "actions": [
        "Confirm every red/watch metric has an assigned owner, hypothesis, and follow-up date.",
        "Distribute in the agreed channel with links to underlying dashboards for drill-down."
      ]
    }
  ],
  "rules": [
    "WoW % = (Current_Week - Prior_Week) / Prior_Week; always check against 4-Week Trailing Avg to avoid reacting to 1-week noise.",
    "BLUF Rule: a busy executive reading only the first 5 lines must grasp the week's full story.",
    "No Orphan Anomalies: never report a >5% drop without stating 'Driven by X' or 'Investigating: [Owner], ETA [Date]'."
  ],
  "pitfalls": [
    "Writing a wall of prose that lists every metric going up or down without explaining why.",
    "Treating a predictable holiday dip as a product crisis or a promo spike as permanent run-rate growth.",
    "Reporting incomplete Sunday data on Monday morning without noting lag."
  ],
  "checklist": [
    "3-bullet Executive Summary (BLUF) with overall status.",
    "Compact KPI Scorecard table (Actual, WoW %, YoY %, vs Plan %).",
    "Driver decomposition notes distinguishing mix shifts from rate changes.",
    "Action items list with owner and next-step date for any off-track metrics."
  ]
};

export function createInputTemplate(): Record<string, string> {
  const template: Record<string, string> = {};
  for (const item of SKILL_SPEC.inputsRequired) {
    template[item.field] = "";
  }
  return template;
}

export function validateSkillInput(payload: Record<string, unknown>): ValidationSummary {
  const presentFields: string[] = [];
  const missingFields: string[] = [];
  for (const item of SKILL_SPEC.inputsRequired) {
    const raw = payload[item.field];
    const hasValue = raw !== undefined && raw !== null && String(raw).trim().length > 0;
    if (hasValue) presentFields.push(item.field);
    else missingFields.push(item.field);
  }
  const total = SKILL_SPEC.inputsRequired.length;
  const readinessPercent = total > 0 ? Math.round((presentFields.length / total) * 1000) / 10 : 100;
  return { slug: SKILL_SPEC.slug, ready: missingFields.length === 0, readinessPercent, presentFields, missingFields };
}

function runCli(): void {
  const args = process.argv.slice(2);
  if (args.includes("--checklist")) {
    console.log(SKILL_SPEC.checklist.map((item, idx) => `${idx + 1}. [ ] ${item}`).join("\n"));
    return;
  }
  const tplIdx = args.indexOf("--template");
  if (tplIdx !== -1 && args[tplIdx + 1]) {
    const outPath = path.resolve(args[tplIdx + 1]);
    fs.writeFileSync(outPath, JSON.stringify(createInputTemplate(), null, 2) + "\n", "utf8");
    console.log("Wrote template:", outPath);
    return;
  }
  const valIdx = args.indexOf("--validate");
  if (valIdx !== -1 && args[valIdx + 1]) {
    const parsed = JSON.parse(fs.readFileSync(path.resolve(args[valIdx + 1]), "utf8")) as Record<string, unknown>;
    const result = validateSkillInput(parsed);
    console.log(JSON.stringify(result, null, 2));
    if (!result.ready) process.exitCode = 2;
    return;
  }
  console.log(JSON.stringify({
    id: SKILL_SPEC.id,
    slug: SKILL_SPEC.slug,
    title: SKILL_SPEC.title,
    category: SKILL_SPEC.category,
    inputs: SKILL_SPEC.inputsRequired.map((x) => x.field),
  }, null, 2));
}

if (process.argv[1] && process.argv[1].endsWith("skill_runner.ts")) {
  runCli();
}
