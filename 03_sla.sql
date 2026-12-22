SELECT * FROM queues;


WITH x AS (
  SELECT q.queue_name,
         DATE(c.created_at, 'weekday 0') AS wk,
         CASE WHEN (julianday(c.completed_at) - julianday(c.created_at)) * 24 <= q.sla_hours
              THEN 100.0 ELSE 0 END AS met
  FROM moderation_cases c
  JOIN queues q ON q.queue_id = c.queue_id
  WHERE julianday(c.created_at) + q.sla_hours / 24.0 <= julianday('2026-11-30')
)
SELECT wk AS week_ending,
       ROUND(AVG(CASE WHEN queue_name = 'Hate Speech' THEN met END), 1) AS hate,
       ROUND(AVG(CASE WHEN queue_name = 'Hindi' THEN met END), 1) AS hindi,
       ROUND(AVG(CASE WHEN queue_name = 'Spam' THEN met END), 1) AS spam,
       ROUND(AVG(CASE WHEN queue_name = 'Abuse' THEN met END), 1) AS abuse,
       ROUND(AVG(CASE WHEN queue_name = 'Spanish' THEN met END), 1) AS spanish,
       ROUND(AVG(CASE WHEN queue_name = 'Appeals' THEN met END), 1) AS appeals
FROM x
GROUP BY wk
ORDER BY wk DESC;
