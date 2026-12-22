SELECT DATE(c.created_at, 'weekday 0') AS week_ending,
       ROUND(AVG(CASE WHEN q.queue_name = 'Hate Speech' THEN julianday(c.completed_at) - julianday(c.created_at) END) * 24, 1) AS hate_speech_hrs,
       ROUND(AVG(CASE WHEN q.queue_name = 'Hindi' THEN julianday(c.completed_at) - julianday(c.created_at) END) * 24, 1) AS hindi_hrs,
       ROUND(AVG(CASE WHEN q.queue_name = 'Spam' THEN julianday(c.completed_at) - julianday(c.created_at) END) * 24, 1) AS spam_hrs
FROM moderation_cases c
JOIN queues q ON q.queue_id = c.queue_id
WHERE c.status = 'Completed'
GROUP BY week_ending
ORDER BY week_ending;


SELECT q.queue_name,
       ROUND(AVG(c.handle_time_sec) / 60.0, 1) AS avg_review_min,
       ROUND(AVG(CASE WHEN c.created_at >= '2026-11-23'
                 THEN c.handle_time_sec END) / 60.0, 1) AS last_week_min,
       ROUND(AVG(julianday(c.completed_at) - julianday(c.created_at)) * 24, 1) AS avg_hours_to_close,
       ROUND(AVG(CASE WHEN c.created_at >= '2026-11-23'
                 THEN julianday(c.completed_at) - julianday(c.created_at) END) * 24, 1) AS last_week_hours
FROM moderation_cases c
JOIN queues q ON q.queue_id = c.queue_id
WHERE c.status = 'Completed'
GROUP BY q.queue_name
ORDER BY last_week_hours DESC;


SELECT DATE(c.created_at) AS case_date,
       SUM(q.queue_name = 'Hate Speech') AS hate_speech,
       SUM(q.queue_name = 'Spam') AS spam,
       SUM(q.queue_name = 'Abuse') AS abuse
FROM moderation_cases c
JOIN queues q ON q.queue_id = c.queue_id
WHERE c.created_at >= '2026-11-16'
GROUP BY DATE(c.created_at)
ORDER BY case_date;


SELECT q.queue_name,
       a.agents,
       c.total_cases,
       ROUND(1.0 * c.total_cases / a.agents, 0) AS cases_per_agent
FROM queues q
JOIN (SELECT queue_id, COUNT(*) AS agents
      FROM agents GROUP BY queue_id) a ON a.queue_id = q.queue_id
JOIN (SELECT queue_id, COUNT(*) AS total_cases
      FROM moderation_cases GROUP BY queue_id) c ON c.queue_id = q.queue_id
ORDER BY cases_per_agent DESC;


SELECT q.queue_name,
       t.work_date,
       t.status,
       COUNT(*) AS agents,
       SUM(t.paid_hours) AS paid_hours
FROM attendance t
JOIN agents a ON a.agent_id = t.agent_id
JOIN queues q ON q.queue_id = a.queue_id
WHERE DATE(t.work_date) IN ('2026-11-22', '2026-11-29')
  AND q.queue_name IN ('Hate Speech', 'Spam', 'Abuse')
GROUP BY q.queue_name, t.work_date, t.status
ORDER BY q.queue_name, t.work_date, t.status;


WITH pick AS (SELECT queue_id FROM queues WHERE queue_name = 'Hindi'),
c AS (SELECT DATE(created_at, 'weekday 0') AS wk, COUNT(*) AS cases,
             ROUND(AVG(handle_time_sec) / 60.0, 1) AS review_min
      FROM moderation_cases
      WHERE queue_id = (SELECT queue_id FROM pick) GROUP BY wk),
h AS (SELECT DATE(t.work_date, 'weekday 0') AS wk, SUM(t.paid_hours) AS paid_hours
      FROM attendance t JOIN agents a ON a.agent_id = t.agent_id
      WHERE a.queue_id = (SELECT queue_id FROM pick) GROUP BY wk)
SELECT c.wk AS week_ending, c.cases, h.paid_hours, c.review_min
FROM c LEFT JOIN h ON h.wk = c.wk
ORDER BY week_ending;
