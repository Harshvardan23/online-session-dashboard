-- Online Session Dashboard: PostgreSQL table
-- One row = one calendar day x one scheduled online session.
-- Days with no session at all still get a row (status and session fields empty, trainer "NULL NULL"),
-- because the report is built on a calendar, so empty days show up as gaps.
-- Columns are in the same order as the CSV, with clean snake_case names.

DROP TABLE IF EXISTS online_sessions;
CREATE TABLE online_sessions (
    calendar_date      DATE,
    session_date       DATE,      -- CSV header: "Session_date"
    session_start_time TEXT,      -- CSV header: "Session_start_time"
    session_end_time   TEXT,      -- CSV header: "Session_end_time"
    session_minutes    INT,       -- CSV header: "Session_minutes"
    session_duration   TEXT,      -- CSV header: "Session_duration"
    attendance         INT,       -- CSV header: "Attendance"
    trainer_id         TEXT,      -- CSV header: "Youtube_trainer_id"
    cohort_id          TEXT,      -- CSV header: "Youtube_cohort_id"
    course_id          TEXT,      -- CSV header: "Youtube_course_id"
    module_id          TEXT,      -- CSV header: "Youtube_module_id"
    status_id          TEXT,      -- CSV header: "Youtube_status_id"
    course             TEXT,      -- CSV header: "Youtube_Course"
    module             TEXT,      -- CSV header: "Youtube_Module"
    status             TEXT,      -- CSV header: "Status"
    party_id           TEXT,      -- CSV header: "Youtube_party_id"
    trainer_name       TEXT       -- CSV header: "Youtube_trainer_name"
);

-- IDs are TEXT because days with no session leave them blank.
-- Import data/online_sessions.csv (psql):
-- \copy online_sessions FROM 'online_sessions.csv' WITH (FORMAT csv, HEADER true, NULL 'NULL')
-- Or in pgAdmin: right-click online_sessions -> Import/Export Data -> Import -> Header: on, NULL Strings: NULL.
-- Check: SELECT COUNT(*) FROM online_sessions;  -> 749
