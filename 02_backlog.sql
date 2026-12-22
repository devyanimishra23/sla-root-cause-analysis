SELECT status,
       COUNT(*) AS cases
FROM moderation_cases
GROUP BY status;


SELECT queue_id,
       COUNT(*) AS open_cases,
       MIN(created_at) AS oldest_case
FROM moderation_cases
WHERE status = 'Open'
GROUP BY queue_id
ORDER BY open_cases DESC;


SELECT q.queue_name,
       COUNT(*) AS total_cases,
       SUM(c.status = 'Open') AS open_cases,
       ROUND(100.0 * SUM(c.status = 'Open') / COUNT(*), 2) AS pct_open,
       MAX(c.created_at) AS newest_case
FROM moderation_cases c
JOIN queues q ON q.queue_id = c.queue_id
GROUP BY q.queue_name
ORDER BY pct_open DESC;
