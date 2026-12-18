#!/usr/bin/env bash
set -euo pipefail

SKILL_ID="224"
SKILL_SLUG="dat-automated-weekly-analytics-memo"
REPO_URL="https://github.com/vbc-official/dat-automated-weekly-analytics-memo.git"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

show_help() {
  cat <<EOF
Usage: bash scripts/quickstart.sh [--info | --inputs | --checklist | --template FILE | --validate FILE | --install DIR]
Skill: [${SKILL_ID}] ${SKILL_SLUG}
EOF
}

show_info() {
  printf 'Skill ID: %s\n' "${SKILL_ID}"
  printf 'Slug:     %s\n' "${SKILL_SLUG}"
  printf 'Repo:     %s\n' "${REPO_URL}"
}

show_inputs() {
  printf 'Required inputs for %s:\n' "${SKILL_SLUG}"
  printf '  - %s: %s\n' "Weekly KPI Dataset" "Current week, prior week, 4-week average, YoY, and Plan/Target figures."
  printf '  - %s: %s\n' "Dimension Breakdowns" "Channel, product, region, or segment cuts explaining aggregate movements."
  printf '  - %s: %s\n' "Context & Events Log" "Launches, outages, promos, or holidays occurring during the reporting week."
  printf '  - %s: %s\n' "Audience & Format" "Target readers (Exec, Growth, Ops) and length constraint (e.g., 1-page Slack/email/doc)."
}

show_checklist() {
  printf 'Verification checklist for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. [ ] 3-bullet Executive Summary (BLUF) with overall status."
  printf '%s\n' "2. [ ] Compact KPI Scorecard table (Actual, WoW %, YoY %, vs Plan %)."
  printf '%s\n' "3. [ ] Driver decomposition notes distinguishing mix shifts from rate changes."
  printf '%s\n' "4. [ ] Action items list with owner and next-step date for any off-track metrics."
}

MODE="${1:---info}"
case "${MODE}" in
  --help|-h) show_help ;;
  --info) show_info ;;
  --inputs) show_inputs ;;
  --checklist) show_checklist ;;
  --playbook)
    printf 'Workflow Playbook for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. Validate Data Completeness and Calendar Effects"
  printf '   - %s\n' "Confirm all 7 days of the reporting week are complete and reconciled; flag any late-arriving data."
  printf '   - %s\n' "Note holidays, paydays, or promotional timing shifts compared to prior week or prior year."
  printf '%s\n' "2. Identify Top Variances and Root Drivers"
  printf '   - %s\n' "Compute WoW %, YoY %, and vs-Plan % for each core KPI."
  printf '   - %s\n' "Decompose the largest aggregate movements by segment/channel to isolate what actually drove the change (mix shift vs rate change)."
  printf '%s\n' "3. Draft Executive Summary (BLUF)"
  printf '   - %s\n' "Write a 3-bullet 'Bottom Line Up Front' summary stating overall health, biggest win, and biggest risk."
  printf '   - %s\n' "Keep prose concrete with exact numbers and direction (e.g., 'Net Revenue +6.2% WoW to $412K, +2.1% vs Plan')."
  printf '%s\n' "4. Assemble Scannable KPI Table and Deep-Dives"
  printf '   - %s\n' "Present a compact KPI scorecard table (Metric, Actual, WoW, YoY, vs Plan, Status)."
  printf '   - %s\n' "Add 2-3 short driver callouts explaining key movements and listing concrete next actions with owners."
  printf '%s\n' "5. Verify Actionability and Distribute"
  printf '   - %s\n' "Confirm every red/watch metric has an assigned owner, hypothesis, and follow-up date."
  printf '   - %s\n' "Distribute in the agreed channel with links to underlying dashboards for drill-down."
    printf '\nRules & Guardrails:\n'
  printf '  * %s\n' "WoW % = (Current_Week - Prior_Week) / Prior_Week; always check against 4-Week Trailing Avg to avoid reacting to 1-week noise."
  printf '  * %s\n' "BLUF Rule: a busy executive reading only the first 5 lines must grasp the week's full story."
  printf '  * %s\n' "No Orphan Anomalies: never report a >5% drop without stating 'Driven by X' or 'Investigating: [Owner], ETA [Date]'."
    ;;
  --template)
    OUT_FILE="${2:-input-template.json}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --template "${OUT_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --template "${OUT_FILE}"; fi
    ;;
  --validate)
    IN_FILE="${2:?Missing input JSON file path}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --validate "${IN_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --validate "${IN_FILE}"; fi
    ;;
  --install)
    TARGET_DIR="${2:-.agents/skills/${SKILL_SLUG}}"
    git clone "${REPO_URL}" "${TARGET_DIR}"
    ;;
  *)
    show_help
    exit 1
    ;;
esac
