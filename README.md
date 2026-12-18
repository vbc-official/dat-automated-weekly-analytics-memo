# Generating Concise Weekly Business Performance Memos from Data (Tạo bản ghi nhớ hiệu suất kinh doanh hàng tuần (WBR) ngắn gọn từ dữ liệu)

> **Category / Danh mục:** Data Analytics & Spreadsheets | **Repository:** `vbc-official/dat-automated-weekly-analytics-memo` | **License:** MIT

- **EN:** Synthesizes weekly KPI tables, cohort metrics, and operational logs into a crisp, executive-ready Weekly Business Review (WBR) memo separating true signal from calendar noise.
- **VI:** **Tạo bản ghi nhớ hiệu suất kinh doanh hàng tuần (WBR) ngắn gọn từ dữ liệu** - Tổng hợp bảng KPI tuần, chỉ số cohort và log vận hành thành báo cáo Weekly Business Review (WBR) súc tích cho lãnh đạo, tách bạch tín hiệu thực sự khỏi nhiễu lịch biểu.

---

## 1. Overview & Core Capabilities / Tổng quan & Chức năng

This bilingual SEO skill equips AI agents and practitioners with a complete, repeatable execution workflow for **Generating Concise Weekly Business Performance Memos from Data** (**Tạo bản ghi nhớ hiệu suất kinh doanh hàng tuần (WBR) ngắn gọn từ dữ liệu**):
1. **Input Schema Enforcement / Kiểm tra đầu vào:** Validates 4 required input fields before execution begins.
2. **Structured 5-Step Workflow / Quy trình 5 bước chuẩn:** Guides execution from discovery and standards checks through final deliverable generation.
3. **Guardrails & Quality Gate / Kiểm soát chất lượng:** Enforces domain rules, highlights common failure modes, and provides a 4-item verification checklist.

## 2. When to Use & Sample Prompts / Khi nào sử dụng & Câu lệnh mẫu

- Preparing a Monday morning Weekly Business Review (WBR) memo for leadership or product teams.
- Turning raw metric tables and anomaly logs into a structured narrative with root causes and next actions.
- Standardizing recurring weekly reporting so stakeholders get consistent, scannable updates.

**Sample Prompts (EN / VI):**
- *"Use `dat-automated-weekly-analytics-memo` to execute Generating Concise Weekly Business Performance Memos from Data for my current project."*
- *"Áp dụng skill `dat-automated-weekly-analytics-memo` (Tạo bản ghi nhớ hiệu suất kinh doanh hàng tuần (WBR) ngắn gọn từ dữ liệu) cho dự án hiện tại và xuất checklist nghiệm thu."*
- *"Generate the required input template and verification checklist for Generating Concise Weekly Business Performance Memos from Data."*

## 3. Core Principles & Standards / Nguyên tắc & Tiêu chuẩn

- Lead with the headline verdict (On Track / Watch / Off Track) and the 3 most important takeaways before any detail.
- Always pair Week-over-Week (WoW) changes with Year-over-Year (YoY) or vs-Plan context and flag calendar artifacts (holidays, 1-day shifts).
- Every negative variance must be paired with either a verified root cause or an explicit investigation owner and ETA.

## 4. Required Inputs / Dữ liệu đầu vào

| Input Field | Requirement & Format |
| :--- | :--- |
| **Weekly KPI Dataset** | Current week, prior week, 4-week average, YoY, and Plan/Target figures. |
| **Dimension Breakdowns** | Channel, product, region, or segment cuts explaining aggregate movements. |
| **Context & Events Log** | Launches, outages, promos, or holidays occurring during the reporting week. |
| **Audience & Format** | Target readers (Exec, Growth, Ops) and length constraint (e.g., 1-page Slack/email/doc). |

**Sample JSON Payload (`input.json`):**
```json
{
  "Weekly KPI Dataset": "<Current week, prior week, 4-week average, YoY, a>",
  "Dimension Breakdowns": "<Channel, product, region, or segment cuts explai>",
  "Context & Events Log": "<Launches, outages, promos, or holidays occurring>",
  "Audience & Format": "<Target readers (Exec, Growth, Ops) and length co>"
}
```

## 5. Step-by-Step Workflow / Quy trình thực hiện từng bước

### Step 1: Validate Data Completeness and Calendar Effects
  - Confirm all 7 days of the reporting week are complete and reconciled; flag any late-arriving data.
  - Note holidays, paydays, or promotional timing shifts compared to prior week or prior year.

### Step 2: Identify Top Variances and Root Drivers
  - Compute WoW %, YoY %, and vs-Plan % for each core KPI.
  - Decompose the largest aggregate movements by segment/channel to isolate what actually drove the change (mix shift vs rate change).

### Step 3: Draft Executive Summary (BLUF)
  - Write a 3-bullet 'Bottom Line Up Front' summary stating overall health, biggest win, and biggest risk.
  - Keep prose concrete with exact numbers and direction (e.g., 'Net Revenue +6.2% WoW to $412K, +2.1% vs Plan').

### Step 4: Assemble Scannable KPI Table and Deep-Dives
  - Present a compact KPI scorecard table (Metric, Actual, WoW, YoY, vs Plan, Status).
  - Add 2-3 short driver callouts explaining key movements and listing concrete next actions with owners.

### Step 5: Verify Actionability and Distribute
  - Confirm every red/watch metric has an assigned owner, hypothesis, and follow-up date.
  - Distribute in the agreed channel with links to underlying dashboards for drill-down.

## 6. Rules, Formulas & Guardrails / Quy tắc & Định mức kiểm soát

- WoW % = (Current_Week - Prior_Week) / Prior_Week; always check against 4-Week Trailing Avg to avoid reacting to 1-week noise.
- BLUF Rule: a busy executive reading only the first 5 lines must grasp the week's full story.
- No Orphan Anomalies: never report a >5% drop without stating 'Driven by X' or 'Investigating: [Owner], ETA [Date]'.

## 7. Common Pitfalls & Verification Checklist / Lỗi thường gặp & Checklist nghiệm thu

### Common Pitfalls to Avoid
- [!] Writing a wall of prose that lists every metric going up or down without explaining why.
- [!] Treating a predictable holiday dip as a product crisis or a promo spike as permanent run-rate growth.
- [!] Reporting incomplete Sunday data on Monday morning without noting lag.

### Verification Checklist
- [ ] 3-bullet Executive Summary (BLUF) with overall status.
- [ ] Compact KPI Scorecard table (Actual, WoW %, YoY %, vs Plan %).
- [ ] Driver decomposition notes distinguishing mix shifts from rate changes.
- [ ] Action items list with owner and next-step date for any off-track metrics.

## 8. Installation & Repository Layout / Hướng dẫn Cài đặt & Cấu trúc Kho

### Quick Install / Cài đặt nhanh
```bash
git clone https://github.com/vbc-official/dat-automated-weekly-analytics-memo.git
```

- **Antigravity Plugin:** Copy this repository into `%USERPROFILE%\.gemini\config\plugins\dat-automated-weekly-analytics-memo` (Windows) or `~/.gemini/config/plugins/dat-automated-weekly-analytics-memo` (macOS/Linux).
- **Standalone Skill (Antigravity / Claude Code / Codex / Cursor / Gemini CLI):** Copy `skills/dat-automated-weekly-analytics-memo/` into `.agents/skills/dat-automated-weekly-analytics-memo` or `.claude/skills/dat-automated-weekly-analytics-memo`.

### Repository Layout / Cấu trúc tệp
```text
dat-automated-weekly-analytics-memo/
├── SKILL.md                              # Bilingual EN/VI agent instruction specification
├── skills/dat-automated-weekly-analytics-memo/SKILL.md         # Plugin-compatible skill path
├── plugin.json                           # Antigravity plugin manifest
├── README.md                             # Bilingual EN/VI user & SEO guide
└── assets/icon.svg
```

## License / Giấy phép

MIT License - Copyright (c) 2026 Vietnam Enterprise Community Development Co., Ltd. (VBC).
