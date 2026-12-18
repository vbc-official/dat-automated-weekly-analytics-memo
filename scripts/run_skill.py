#!/usr/bin/env python3
"""Python runner and input validator for dat-automated-weekly-analytics-memo."""

import argparse
import json
import sys
from pathlib import Path
from typing import Any, Dict, List

SKILL_SPEC: Dict[str, Any] = json.loads(r"""{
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
}""")


def build_template() -> Dict[str, str]:
    """Create starter JSON keyed by every required field."""
    return {item["field"]: "" for item in SKILL_SPEC["inputsRequired"]}


def validate_payload(payload: Dict[str, Any]) -> Dict[str, Any]:
    """Validate input JSON against required fields."""
    missing: List[str] = []
    present: List[str] = []
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        val = payload.get(field)
        if val is None or (isinstance(val, str) and not val.strip()):
            missing.append(field)
        else:
            present.append(field)
    total = len(SKILL_SPEC["inputsRequired"])
    score = round((len(present) / total) * 100, 1) if total else 100.0
    return {
        "skill": SKILL_SPEC["slug"],
        "ready": len(missing) == 0,
        "readinessPercent": score,
        "presentFields": present,
        "missingFields": missing,
    }


def render_runbook(payload: Dict[str, Any]) -> str:
    """Render structured Markdown runbook from supplied inputs."""
    lines = [
        f"# Runbook: [{SKILL_SPEC['id']}] {SKILL_SPEC['title']}",
        f"- Category: {SKILL_SPEC['category']}",
        "",
        "## Provided Inputs",
    ]
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        lines.append(f"- **{field}**: {payload.get(field, '<missing>')}")
    lines.append("")
    lines.append("## Workflow Steps")
    for idx, step in enumerate(SKILL_SPEC["workflowSteps"], start=1):
        lines.append(f"{idx}. **{step['stepTitle']}**")
        for act in step["actions"]:
            lines.append(f"   - {act}")
    lines.append("")
    lines.append("## Checklist")
    for chk in SKILL_SPEC["checklist"]:
        lines.append(f"- [ ] {chk}")
    return "\n".join(lines)


def main() -> int:
    parser = argparse.ArgumentParser(description=f"Runner for {SKILL_SPEC['slug']}")
    parser.add_argument("--info", action="store_true")
    parser.add_argument("--checklist", action="store_true")
    parser.add_argument("--template", metavar="FILE")
    parser.add_argument("--validate", metavar="FILE")
    parser.add_argument("--runbook", metavar="FILE")
    args = parser.parse_args()

    if args.template:
        out_path = Path(args.template)
        out_path.write_text(json.dumps(build_template(), indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
        print(f"Wrote starter input template to {out_path}")
        return 0
    if args.validate:
        data = json.loads(Path(args.validate).read_text(encoding="utf-8"))
        report = validate_payload(data)
        print(json.dumps(report, indent=2, ensure_ascii=False))
        return 0 if report["ready"] else 2
    if args.runbook:
        data = json.loads(Path(args.runbook).read_text(encoding="utf-8"))
        print(render_runbook(data))
        return 0
    if args.checklist:
        for idx, chk in enumerate(SKILL_SPEC["checklist"], start=1):
            print(f"{idx}. [ ] {chk}")
        return 0

    print(json.dumps({
        "id": SKILL_SPEC["id"],
        "slug": SKILL_SPEC["slug"],
        "title": SKILL_SPEC["title"],
        "category": SKILL_SPEC["category"],
        "requiredInputCount": len(SKILL_SPEC["inputsRequired"]),
        "workflowStepCount": len(SKILL_SPEC["workflowSteps"]),
    }, indent=2, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    sys.exit(main())
