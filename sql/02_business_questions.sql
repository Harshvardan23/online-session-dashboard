-- Online Session Dashboard: the business questions behind the report
-- Run sql/01_create_tables.sql and import the CSV first.
-- Every answer is printed in the README, so you can check yours.

-- Session efficiency = total attendance / sessions conducted (learners per session).

-- ------------------------------------------------------------
-- Q1. How many sessions ran, how many learners came, and what didn't happen?
-- ------------------------------------------------------------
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

-- ------------------------------------------------------------
-- Q2. How did each trainer perform?
-- ------------------------------------------------------------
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

-- ------------------------------------------------------------
-- Q3. Which weeks had the most learners in class?
-- ------------------------------------------------------------
SELECT
    DATE_TRUNC('week', calendar_date)::DATE      AS week_starting,
    COUNT(*) FILTER (WHERE status = 'Conducted') AS conducted,
    SUM(attendance)                              AS attendance
FROM online_sessions
GROUP BY 1
ORDER BY attendance DESC NULLS LAST
LIMIT 5;

-- ------------------------------------------------------------
-- Q4. Which modules pull the biggest classes?
-- ------------------------------------------------------------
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

-- ------------------------------------------------------------
-- Q5. Month by month: conducted vs cancelled
-- ------------------------------------------------------------
SELECT
    DATE_TRUNC('month', calendar_date)::DATE     AS month,
    COUNT(*) FILTER (WHERE status = 'Conducted') AS conducted,
    COUNT(*) FILTER (WHERE status = 'Cancelled') AS cancelled,
    COALESCE(SUM(attendance), 0)                 AS attendance
FROM online_sessions
GROUP BY 1
ORDER BY 1;

-- ------------------------------------------------------------
-- Q6. Morning or evening: which time slot fills up?
-- ------------------------------------------------------------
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

-- ------------------------------------------------------------
-- Q7. Which weekday works best?
-- ------------------------------------------------------------
SELECT
    TRIM(TO_CHAR(calendar_date, 'Day'))          AS weekday,
    COUNT(*) FILTER (WHERE status = 'Conducted') AS conducted,
    COALESCE(SUM(attendance), 0)                 AS attendance,
    ROUND(SUM(attendance)::NUMERIC / NULLIF(COUNT(*) FILTER (WHERE status = 'Conducted'), 0), 1) AS learners_per_session
FROM online_sessions
GROUP BY 1, EXTRACT(DOW FROM calendar_date)
ORDER BY EXTRACT(DOW FROM calendar_date);
