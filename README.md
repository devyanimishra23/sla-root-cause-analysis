# Moderation SLA Root Cause Analysis

SQL analysis of a content moderation database: which queues missed their SLA, when, and why.

**Tools:** SQLite, DB Browser for SQLite

**Data:** 117,590 cases across 6 queues, with 72 agents. The data ends on November 29, 2026.This is a synthetic practice dataset.

**SLA:** 90% of cases closed within 12 hours (Hate Speech, Hindi, Abuse, Spanish) or 24 hours (Spam, Appeals).

## Data checks

- No duplicate case IDs in 117,590 rows.
- Completed cases matched the control totals on all 14 days available.

## Findings

Two queues missed the 90% target, for different reasons.

| Week ending | Hate Speech | Hindi | Spam | Abuse |
|---|---|---|---|---|
| Nov 1 | 100% | 100% | 100% | 100% |
| Nov 8 | 100% | **13.6%** | 100% | 100% |
| Nov 15 | 100% | **0%** | 100% | 100% |
| Nov 22 | 100% | **40.3%** | 100% | 95.3% |
| Nov 29 | **23.8%** | 100% | 100% | 99.6% |

- **Hate Speech (current):** Review time rose 24% (6.2 to 7.7 minutes) in the week ending Nov 22, with normal case volume. SLA fell from 100% to 23.8% the following week.
- **Hindi (resolved):** Paid hours fell 36% in the week ending Nov 8, while volume and review time held steady. SLA reached 0% the next week, then took until the week ending Nov 29 to recover, a week after staffing returned.
- **Spam (watch):** SLA was met, but the average time to close rose from 4.4 to 11.9 hours when paid hours fell 7%. The 24-hour limit hides how little spare capacity it has.
- **Abuse (met):** A weekend spike on Nov 21 and 22 lowered SLA to 95.3%, still above target.

## Recommendations

1. Find out what slowed Hate Speech reviews in mid-November. This is the only queue missing its SLA at the end of the data.
2. Plan backup cover for Hindi, because a two-week staffing drop caused three weeks of missed SLA.
3. Track review time and paid hours weekly. In both cases they changed before or as the SLA fell.

## Limits

- The data shows that Hate Speech reviews slowed, but not why.
- Cases whose SLA limit had not passed when the data ended are left out of the SLA figures.
- Control totals cover only the last 14 days (Nov 16 to 29), so earlier daily counts could not be checked against them.

## Files

- `01_data_checks.sql`: duplicates and control totals
- `02_backlog.sql`: open cases by queue
- `03_sla.sql`: SLA targets and weekly SLA %
- `04_root_cause.sql`: volume, staffing and review time
