SELECT COUNT(*) AS total_rows,
       COUNT(DISTINCT case_id) AS unique_cases
FROM moderation_cases;


WITH co AS (SELECT DATE(completed_at) AS d, COUNT(*) AS n
            FROM moderation_cases GROUP BY DATE(completed_at))
SELECT (SELECT COUNT(*) FROM control_totals) AS days_checked,
       (SELECT COUNT(*)
        FROM control_totals k
        LEFT JOIN co ON co.d = DATE(k.report_date)
        WHERE COALESCE(co.n, 0) <> k.expected_cases) AS days_not_matching,
       (SELECT COUNT(*) - COUNT(DISTINCT case_id)
        FROM moderation_cases) AS duplicate_cases;
