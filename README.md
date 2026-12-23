<p align="center">
  <img src="images/banner.png" alt="Online Session Dashboard by Harsh Kumar" width="100%">
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Looker%20Studio-002349?style=for-the-badge&logo=looker&logoColor=c29b40" alt="Looker Studio">
  <img src="https://img.shields.io/badge/Google%20Sheets-002349?style=for-the-badge&logo=googlesheets&logoColor=c29b40" alt="Google Sheets">
  <img src="https://img.shields.io/badge/PostgreSQL-002349?style=for-the-badge&logo=postgresql&logoColor=c29b40" alt="PostgreSQL">
  <img src="https://img.shields.io/badge/Data-free%20to%20download-c29b40?style=for-the-badge" alt="Data free to download">
</p>

<p align="center">
  <a href="#-download-the-data"><b>📥 Download the data</b></a> &nbsp;·&nbsp;
  <a href="BUILD_GUIDE.md"><b>🛠️ Build it yourself</b></a> &nbsp;·&nbsp;
  <a href="sql/02_business_questions.sql"><b>🧮 SQL</b></a> &nbsp;·&nbsp;
  <a href="https://harshvardan23.github.io/Harsh_business_analyst_portfolio/"><b>🌐 Portfolio</b></a> &nbsp;·&nbsp;
  <a href="https://www.instagram.com/datadudeharsh/"><b>🎥 Tutorials on Instagram</b></a>
</p>

> **Real work, morphed data.** I built this dashboard at Lernern for the Learning and Development team. Names, courses, modules and figures in this repo are morphed, so you can download everything and rebuild it yourself.

---

## 📚 Table of contents

1. [The problem](#-the-problem)
2. [What I built](#-what-i-built)
3. [The full dashboard](#%EF%B8%8F-the-full-dashboard)
4. [How the data moves](#-how-the-data-moves)
5. [Download the data](#-download-the-data)
6. [Business questions answered](#-business-questions-answered)
7. [Build it yourself](#%EF%B8%8F-build-it-yourself)
8. [What's in this repo](#-whats-in-this-repo)

---

## 🎯 The problem

Lernern's apprentices study for B.Voc and D.Voc degrees while they work. A team of trainers teaches them **online**, module by module, in morning and evening classes.

The L&D team had no single view of that teaching. They needed to know:

- did the planned sessions **actually happen**, or were they cancelled
- how many learners **showed up**, and how full each class was
- which **trainers** are delivering, and which are struggling
- which **weeks, time slots and modules** work best

## 🧩 What I built

One Looker Studio report for the L&D head and the trainers.

| Section | What it answers |
| --- | --- |
| **Executive summary** | Sessions conducted, attendance, cancellations and session efficiency (learners per session), each with week-on-week change, plus a session status funnel. |
| **Trainer performance matrix** | Attendance per trainer, week by week. |
| **Session trend** | Conducted vs cancelled, drilling from year to month to week. |
| **Session log** | All 749 rows: date, trainer, status, timings, duration, course, module and attendance. |
| **Conducted and attendance by weekday** | Which days of the week fill classes. |
| **Trainer summary** | Sessions conducted and attendance for every trainer. |
| **Candidate summary** | Modules and competencies assigned vs completed for each candidate. |

**Filters:** trainer and date range.

| 602 | 3,667 | 74 | 6.09 |
| :---: | :---: | :---: | :---: |
| sessions conducted | attendance | cancelled | learners per session |

**Session efficiency** = `SUM(Attendance) / sessions conducted` = 3,667 / 602 = **6.09**.

## 🖼️ The full dashboard

<p align="center"><img src="images/full-dashboard.png" alt="The full Online Session dashboard" width="100%"></p>

## 🔄 How the data moves

<p align="center"><img src="images/data-flow.png" alt="Online classes to LMS to Google Sheets to Looker Studio" width="100%"></p>

1. **Online classes:** trainers schedule and run each session for a cohort, course and module.
2. **LMS / WMS:** the session's status (Planned, Draft, Conducted or Cancelled), timings and attendance are logged.
3. **Google Sheets:** the export is joined to a **calendar**, giving one row per day per session. Days with no session keep a blank row.
4. **Looker Studio:** reads that sheet, and calculated fields give conducted, cancelled and session efficiency.

## 📥 Download the data

The dashboard's session data is **[`data/online_sessions.csv`](data/online_sessions.csv)** (120 KB, 749 rows). Open it and GitHub shows it as a table. Click **⬇ Download raw file** to save it.

| File | Rows | One row is… |
| --- | ---: | --- |
| `online_sessions.csv` | 749 | one session on one calendar day (or an empty day) |

> 📌 The **candidate summary** at the bottom of the dashboard reads the candidate master sheet. That file is in my [Learning and Development Dashboard](https://github.com/Harshvardan23/learning-development-dashboard) repo (`candidate_details.csv`).

> ⚠️ The export writes empty values as the word **NULL**, and days with no session show the trainer as **NULL NULL**. Both are left in on purpose.

<details>
<summary><b>Data dictionary</b></summary>

| Column | Meaning |
| --- | --- |
| `calendar_date` | The calendar day. Every day in the range has at least one row. |
| `Session_date` | The day the session was scheduled (blank on empty days) |
| `Session_start_time`, `Session_end_time` | Start and end, for example 8:00 PM to 9:00 PM |
| `Session_minutes`, `Session_duration` | Length in minutes, and as text ("1 hour") |
| `Attendance` | Learners who attended. Only filled for Conducted sessions. |
| `Status` | Conducted, Cancelled, Draft or Planned |
| `Youtube_trainer_name`, `Youtube_trainer_id`, `Youtube_party_id` | The trainer |
| `Youtube_cohort_id` | The batch of learners |
| `Youtube_Course`, `Youtube_course_id` | The degree, for example D.Voc Digital Manufacturing (3 Years) |
| `Youtube_Module`, `Youtube_module_id` | The module taught in the session |
| `Youtube_status_id` | The system's ID for the status |

</details>

## ❓ Business questions answered

Every query is in [`sql/02_business_questions.sql`](sql/02_business_questions.sql). Load the table with [`sql/01_create_tables.sql`](sql/01_create_tables.sql), which gives every column a clean snake_case name, then run the queries in PostgreSQL and check your output against the answers below.

### 1. How many sessions ran, how many learners came, and what didn't happen?

<img src="images/executive-summary.png" alt="How many sessions ran, how many learners came, and what didn't happen?" width="100%">

```sql
SELECT
    COALESCE(status, '(no session that day)') AS status,
    COUNT(*)                                  AS sessions,
    COALESCE(SUM(attendance), 0)              AS attendance
FROM online_sessions
GROUP BY 1
ORDER BY sessions DESC;

SELECT
    COUNT(*) FILTER (WHERE status = 'Conducted') AS conducted,
    SUM(attendance)                              AS attendance,
    COUNT(*) FILTER (WHERE status = 'Cancelled') AS cancelled,
    ROUND(SUM(attendance)::NUMERIC / COUNT(*) FILTER (WHERE status = 'Conducted'), 2) AS session_efficiency
FROM online_sessions;
```

<details><summary><b>Answer</b></summary>

| status                |   sessions |   attendance |
|:----------------------|-----------:|-------------:|
| Conducted             |        602 |        3,667 |
| Cancelled             |         74 |            0 |
| (no session that day) |         51 |            0 |
| Draft                 |         17 |            0 |
| Planned               |          5 |            0 |

|   conducted |   attendance |   cancelled |   session_efficiency |
|------------:|-------------:|------------:|---------------------:|
|         602 |        3,667 |          74 |                 6.09 |

</details>

**602** sessions were conducted and **3,667** learners attended, so **6.09 learners per session**. **74** sessions were cancelled, and 17 are still Draft. The **51** rows with no session are calendar days with nothing scheduled, mostly Sundays. The report is built on a calendar, so those days show up as gaps instead of disappearing.

---

### 2. How did each trainer perform?

<img src="images/attendance-by-day-and-trainer.png" alt="How did each trainer perform?" width="100%">

```sql
SELECT
    trainer_name,
    COUNT(*) FILTER (WHERE status = 'Conducted')                    AS conducted,
    SUM(attendance)                                                 AS attendance,
    ROUND(SUM(attendance)::NUMERIC / NULLIF(COUNT(*) FILTER (WHERE status = 'Conducted'), 0), 1) AS learners_per_session,
    COUNT(*) FILTER (WHERE status = 'Cancelled')                    AS cancelled,
    ROUND(100.0 * COUNT(*) FILTER (WHERE status = 'Cancelled')
          / NULLIF(COUNT(*) FILTER (WHERE status IN ('Conducted','Cancelled')), 0), 1) AS cancel_rate_pct
FROM online_sessions
WHERE status IS NOT NULL
GROUP BY trainer_name
ORDER BY conducted DESC;
```

<details><summary><b>Answer</b></summary>

| trainer_name      |   conducted |   attendance |   learners_per_session |   cancelled |   cancel_rate_pct |
|:------------------|------------:|-------------:|-----------------------:|------------:|------------------:|
| Rajesh Gupta      |         122 |        1,150 |                    9.4 |          15 |              10.9 |
| Amol Patil        |          89 |        1,124 |                   12.6 |           5 |               5.3 |
| Rohan Verma       |          89 |          317 |                    3.6 |           4 |               4.3 |
| Ananya Das        |          79 |          118 |                    1.5 |          10 |              11.2 |
| Debashish Pradhan |          57 |          240 |                    4.2 |           1 |               1.7 |
| Rohit Srivastava  |          45 |          150 |                    3.3 |           1 |               2.2 |
| Deepak Verma      |          34 |           58 |                    1.7 |           2 |               5.6 |
| Satyam Mohanty    |          29 |           66 |                    2.3 |           4 |              12.1 |
| Prasanta Behera   |          27 |           90 |                    3.3 |          12 |              30.8 |
| Ritesh Kulkarni   |          19 |          113 |                    5.9 |           0 |               0.0 |
| Saurabh Choudhary |           7 |          224 |                   32.0 |          17 |              70.8 |
| Mahesh Pawar      |           5 |           17 |                    3.4 |           3 |              37.5 |

</details>

Rajesh Gupta ran the most sessions (**122**) and Amol Patil filled them best (**12.6 learners per session**). Ananya Das ran 79 sessions to only **1.5** learners each, so a lot of trainer time is going into near-empty classes. Saurabh Choudhary is the outlier: **32 learners** a session, but **71%** of their sessions were cancelled.

---

### 3. Which weeks had the most learners in class?

<img src="images/trainer-performance-matrix.png" alt="Which weeks had the most learners in class?" width="100%">

```sql
SELECT
    DATE_TRUNC('week', calendar_date)::DATE      AS week_starting,
    COUNT(*) FILTER (WHERE status = 'Conducted') AS conducted,
    SUM(attendance)                              AS attendance
FROM online_sessions
GROUP BY 1
ORDER BY attendance DESC NULLS LAST
LIMIT 5;
```

<details><summary><b>Answer</b></summary>

| week_starting   |   conducted |   attendance |
|:----------------|------------:|-------------:|
| 2026-07-20      |          35 |          264 |
| 2026-10-12      |          29 |          238 |
| 2026-07-06      |          30 |          219 |
| 2026-08-17      |          25 |          217 |
| 2026-08-24      |          24 |          210 |

</details>

The busiest week started **20 July 2026**: 35 sessions and **264** learners. These are the same week columns as the trainer performance matrix, sorted by total attendance.

---

### 4. Which modules pull the biggest classes?

<img src="images/session-log.png" alt="Which modules pull the biggest classes?" width="100%">

```sql
SELECT
    module,
    COUNT(*)                          AS conducted,
    SUM(attendance)                   AS attendance,
    ROUND(AVG(attendance), 1)         AS learners_per_session
FROM online_sessions
WHERE status = 'Conducted'
GROUP BY module
ORDER BY attendance DESC
LIMIT 10;
```

<details><summary><b>Answer</b></summary>

| module                              |   conducted |   attendance |   learners_per_session |
|:------------------------------------|------------:|-------------:|-----------------------:|
| Inventory & Logistics Coordination  |          64 |          642 |                   10.0 |
| Career Launch Preparation           |         138 |          501 |                    3.6 |
| Service Workflow Management         |          55 |          453 |                    8.2 |
| Applied Business Concepts           |          78 |          341 |                    4.4 |
| Quantitative Reasoning              |          40 |          337 |                    8.4 |
| Facilities & Environment Management |          46 |          335 |                    7.3 |
| Digital Business Operations         |          25 |          287 |                   11.5 |
| Client Service Management-I         |          55 |          214 |                    3.9 |
| Business Information Systems        |          12 |          134 |                   11.2 |
| Information Visualization           |          23 |          134 |                    5.8 |

</details>

**Career Launch Preparation** had the most sessions (138) but only **3.6** learners each. **Inventory & Logistics Coordination** drew **10** a class and **Digital Business Operations** drew **11.5**. Merging small batches of the same module would free up trainer hours.

---

### 5. Month by month: conducted vs cancelled

<img src="images/session-trend.png" alt="Month by month: conducted vs cancelled" width="100%">

```sql
SELECT
    DATE_TRUNC('month', calendar_date)::DATE     AS month,
    COUNT(*) FILTER (WHERE status = 'Conducted') AS conducted,
    COUNT(*) FILTER (WHERE status = 'Cancelled') AS cancelled,
    COALESCE(SUM(attendance), 0)                 AS attendance
FROM online_sessions
GROUP BY 1
ORDER BY 1;
```

<details><summary><b>Answer</b></summary>

| month      |   conducted |   cancelled |   attendance |
|:-----------|------------:|------------:|-------------:|
| 2026-06-01 |         100 |          13 |          374 |
| 2026-07-01 |         145 |          25 |          909 |
| 2026-08-01 |         111 |          15 |          847 |
| 2026-09-01 |          45 |           5 |          262 |
| 2026-10-01 |         106 |          12 |          685 |
| 2026-11-01 |          77 |           2 |          454 |
| 2026-12-01 |          18 |           2 |          136 |

</details>

**July** was the peak (145 conducted, 909 learners), but it also had the most cancellations (**25**). September dropped to 45 sessions, then October recovered to 106.

---

### 6. Morning or evening: which time slot fills up?

```sql
SELECT
    session_start_time,
    COUNT(*)                  AS conducted,
    SUM(attendance)           AS attendance,
    ROUND(AVG(attendance), 1) AS learners_per_session
FROM online_sessions
WHERE status = 'Conducted'
GROUP BY session_start_time
HAVING COUNT(*) >= 10
ORDER BY learners_per_session DESC;
```

<details><summary><b>Answer</b></summary>

| session_start_time   |   conducted |   attendance |   learners_per_session |
|:---------------------|------------:|-------------:|-----------------------:|
| 8:00 PM              |         259 |        1,845 |                    7.1 |
| 7:00 PM              |          31 |          188 |                    6.1 |
| 10:00 AM             |          55 |          319 |                    5.8 |
| 11:00 AM             |         248 |        1,265 |                    5.1 |

</details>

The **8 PM** slot averages **7.1** learners against **5.1** at **11 AM**. Most learners are apprentices working day shifts, which is the likely reason evening classes fill up.

---

### 7. Which weekday works best?

```sql
SELECT
    TRIM(TO_CHAR(calendar_date, 'Day'))          AS weekday,
    COUNT(*) FILTER (WHERE status = 'Conducted') AS conducted,
    COALESCE(SUM(attendance), 0)                 AS attendance,
    ROUND(SUM(attendance)::NUMERIC / NULLIF(COUNT(*) FILTER (WHERE status = 'Conducted'), 0), 1) AS learners_per_session
FROM online_sessions
GROUP BY 1, EXTRACT(DOW FROM calendar_date)
ORDER BY EXTRACT(DOW FROM calendar_date);
```

<details><summary><b>Answer</b></summary>

| weekday   |   conducted |   attendance |   learners_per_session |
|:----------|------------:|-------------:|-----------------------:|
| Sunday    |           0 |            0 |                      – |
| Monday    |         122 |          971 |                    8.0 |
| Tuesday   |          99 |          691 |                    7.0 |
| Wednesday |          85 |          416 |                    4.9 |
| Thursday  |         148 |          834 |                    5.6 |
| Friday    |          98 |          632 |                    6.4 |
| Saturday  |          50 |          123 |                    2.5 |

</details>

**Thursday** has the most sessions (148), but **Monday** has the fullest classes (**8.0** learners each). **Saturday** classes average only **2.5**.

## 🛠️ Build it yourself

The full click-by-click guide is in **[BUILD_GUIDE.md](BUILD_GUIDE.md)**. In short:

1. **Get the data in:** import the CSV into a Google Sheet. (Or load it into PostgreSQL with `sql/01_create_tables.sql`.)
2. **Connect Looker Studio** to the sheet.
3. **Create the calculated fields:** *Conducted*, *Cancelled* and *Session efficiency*. All the formulas are in the guide.
4. **Build the sections**, top to bottom, and check your numbers against this README.

> 🎥 I'm teaching this build live on **[Instagram @datadudeharsh](https://www.instagram.com/datadudeharsh/)**. Download the data, follow along, and tag me when yours is done.

## 📁 What's in this repo

```
online-session-dashboard/
├── README.md                ← you are here: the case study
├── BUILD_GUIDE.md           ← step-by-step rebuild in Looker Studio
├── data/
│   └── online_sessions.csv  ← the full data, 749 rows
├── sql/
│   ├── 01_create_tables.sql ← PostgreSQL table + import
│   └── 02_business_questions.sql
└── images/                  ← banner, data flow, dashboard screenshots
```

---

<p align="center">
  Built by <b>Harsh Kumar</b>, Business Analyst ·
  <a href="https://harshvardan23.github.io/Harsh_business_analyst_portfolio/">Portfolio</a> ·
  <a href="https://www.linkedin.com/in/harsh-kumar-99263b283/">LinkedIn</a> ·
  <a href="https://www.instagram.com/datadudeharsh/">Instagram</a> ·
  <a href="https://github.com/Harshvardan23">More projects</a>
  <br><br>
  If this helped you, <b>⭐ star the repo</b> so others can find it.
</p>
