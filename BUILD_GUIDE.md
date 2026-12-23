<p align="center"><img src="images/banner.png" alt="Online Session Dashboard" width="100%"></p>

# 🛠️ Build guide: Online Session Dashboard

**Time needed:** about 90 minutes. **Cost:** ₹0. **You need:** a Google account.

Follow these parts in order. At the end of each one there's a ✅ **check** with the numbers you should see. If yours match, move on.

| Part | What you do | Time |
| --- | --- | --- |
| [1](#part-1-get-the-data-into-google-sheets) | Get the data into Google Sheets | 5 min |
| [2](#part-2-connect-looker-studio) | Connect Looker Studio and set the theme | 10 min |
| [3](#part-3-create-the-calculated-fields) | Create the calculated fields | 10 min |
| [4](#part-4-build-the-report-section-by-section) | Build the report, section by section | 60 min |
| [5](#part-5-optional-practise-the-sql-in-postgresql) | Optional: practise the SQL in PostgreSQL | 20 min |

---

## Part 1: Get the data into Google Sheets

1. Open [`data/online_sessions.csv`](data/online_sessions.csv) and click **⬇ Download raw file**.
2. Open [sheets.new](https://sheets.new) to start a blank Google Sheet, and name it **Online session**.
3. **File → Import → Upload** → pick `online_sessions.csv` → Import location: **Replace current sheet** → **Import data**.
4. Rename the tab to `Online session`.

✅ **Check:** the tab has **749** data rows under the header.

## Part 2: Connect Looker Studio

1. Go to [lookerstudio.google.com](https://lookerstudio.google.com) → **Blank report**.
2. Pick **Google Sheets** → **Online session** → the `Online session` tab → **Add**.
3. **Resource → Manage added data sources → Edit**, and set these field types:
   - `calendar_date`, `Session_date`: **Date**.
   - Every `…_id` field: **Text**. IDs are labels, not numbers to add up.
   - `Attendance`: **Number**, aggregation **Sum**.
4. **Theme and layout → Customize**. These are the colours in my report:

| Use | Colour |
| --- | --- |
| Page header bar, table headers, KPI tiles | `#0E5E5D` teal |
| Section tabs ("EXECUTIVE SUMMARY") | `#175DCC` blue |
| Filter buttons, funnel top | `#19224D` navy |
| Cancelled tile | `#E53935` red |
| Conducted line | `#0E5E5D` teal (trend) or `#19224D` navy (weekday) |
| Cancelled / attendance line | `#EB9E36` orange, dashed, with a light orange area fill |
| Table heatmap | `#C5CAE8` lavender and `#D6ECD7` green |

Font: **Roboto** everywhere. Canvas: **1400 × 1950 px** (Page → Current page settings → Canvas size → Custom).

## Part 3: Create the calculated fields

To add each one: **Resource → Manage added data sources → Edit → Add a field**.

| Field name | Formula |
| --- | --- |
| Conducted | `COUNT(CASE WHEN Status = "Conducted" THEN calendar_date END)` |
| Cancelled | `COUNT(CASE WHEN Status = "Cancelled" THEN calendar_date END)` |
| Session efficiency | `SUM(Attendance) / Conducted`, 2 decimals |
| Weekday | `FORMAT_DATETIME("%A", calendar_date)` |

> 💡 Why `COUNT(CASE … THEN calendar_date END)`? Every row has a calendar date, so this counts rows with that status. Empty days have no status, so they're never counted.

✅ **Check:** drop a scorecard for each field on a blank page, with no date range set.

| Field | You should see |
| --- | --- |
| Conducted | 602 |
| Attendance (the plain field, Sum) | 3,667 |
| Cancelled | 74 |
| Session efficiency | 6.09 |

## Part 4: Build the report, section by section

Build top to bottom. Each section matches a screenshot in the [README](README.md).

### 4.1 Header

- **Rectangle** across the top, full width, fill `#0E5E5D`. Text: **ONLINE SESSION DASHBOARD**, white, bold, 32 px, plus a smaller "(till ‹date›)".
- **COMPANY LOGO** text, or your own logo, on the right.

### 4.2 Executive summary

- A **section tab**: a rounded rectangle in `#175DCC` with the white text **EXECUTIVE SUMMARY**, sitting on the top edge of a light grey bordered box.
- **2 controls**, styled navy: a **drop-down list** on `Youtube_trainer_name`, and a **Date range control**.
- **4 scorecards with sparkline** (dimension `calendar_date`): **Conducted**, **Attendance** and **Session efficiency** in teal, and **Cancelled** in red.
  - On each one: Setup → **Comparison date range → Previous period**, and turn on **Show absolute change**. That gives you "vs last week" once the report's default date range is set to the last 7 days.
- **Funnel chart** on the right: dimension `Status`, metric **Record Count**, navy shading.

✅ **Check:** the funnel shows Conducted 602 · Cancelled 74 · NULL 51 · Draft 17 · Planned 5.

### 4.3 Detailed summary

A second section tab, **DETAILED SUMMARY**, then:

**Trainer performance matrix and deep dive.** Pivot table:
- Row dimension: `Youtube_trainer_name`
- Column dimension: `calendar_date`, type **ISO Year Week** (or **Week**, starting Monday). Sort the columns by **Attendance, descending**, so the busiest weeks come first.
- Metric: Attendance (Sum), with a lavender heatmap and grand totals on.

✅ **Check:** the first column is the week of 20/07/2026 with **264**. Rajesh Gupta's row total is **1,150**, and the grand total is **3,667**.

**Session trend (year → month → week).** Smoothed line chart:
- Dimension: `calendar_date` with **Drill down** on (Year → Month → Week). At month level, sort by **Conducted, descending**, to match my screenshot.
- Metrics: Conducted (teal, area fill), Cancelled (orange, dashed). Data labels on.

✅ **Check:** July 145 conducted and 25 cancelled · August 111 and 15.

**Session log.** Table: `Session_date`, `Youtube_trainer_name`, `Status`, `Session_start_time`, `Session_end_time`, `Session_duration`, `Youtube_Course`, `Youtube_Module` | Attendance. Sort by Attendance, descending, with a lavender heatmap and the summary row on.

✅ **Check:** the top rows are Saurabh Choudhary on 10 and 20 July 2026 with **60** learners each.

**Conducted and attendance over time (weekday).** Smoothed line chart:
- Dimension: **Weekday**, sorted Sunday to Saturday (add a sort field `WEEKDAY(calendar_date)`, ascending).
- Metrics: Conducted (navy), Attendance (orange, area fill).

✅ **Check:** Monday 122 conducted and 971 attendance · Thursday 148 and 834.

**Trainer summary.** Table: `Youtube_trainer_name` | Conducted (lavender heatmap), Attendance (green heatmap). Sort by Conducted, descending.

✅ **Check:** Rajesh Gupta 122 and 1,150 · Amol Patil 89 and 1,124 · grand total 602 and 3,667.

### 4.4 Candidate summary (optional)

This section reads a second sheet: the candidate master from my [Learning and Development Dashboard](https://github.com/Harshvardan23/learning-development-dashboard) repo. Import its `candidate_details.csv` as a new tab and data source, then add a table: date, trainer, cohort, candidate name, product, client ID, client | modules assigned, modules completed, competency assigned, competencies completed, with heatmaps on the metrics.

✅ **Final check:**

| Where | Number |
| --- | --- |
| Conducted tile | 602 |
| Attendance tile | 3,667 |
| Cancelled tile | 74 |
| Session efficiency tile | 6.09 |
| Matrix, top week | 20/07/2026 · 264 |
| Weekday chart, Monday | 122 · 971 |

## Part 5 (optional): Practise the SQL in PostgreSQL

1. Install [PostgreSQL](https://www.postgresql.org/download/), which includes pgAdmin 4.
2. In pgAdmin, create a database `lernern_sessions`, open the **Query Tool** and run [`sql/01_create_tables.sql`](sql/01_create_tables.sql). It creates one table, `online_sessions`.
3. Import the CSV: right-click `online_sessions` → **Import/Export Data** → Import → choose the file → **Header: on**, and on the Options tab set **NULL Strings** to `NULL` → OK.
4. Run [`sql/02_business_questions.sql`](sql/02_business_questions.sql) one query at a time (select it and press F5). Compare your output with the answers in the README.

---

<p align="center">Stuck? Message me on <a href="https://www.instagram.com/datadudeharsh/">Instagram @datadudeharsh</a>. Built by <b>Harsh Kumar</b>.</p>
