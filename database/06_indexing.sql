-- CampusFix index review and one justified additional index.
-- Existing indexes are created in 02_create_tables.sql. This script adds one
-- nonredundant index and is intended to be applied once to the live schema.
USE campusfix_db;

-- Review the indexes already present before adding anything.
SHOW INDEX FROM issues;
SHOW INDEX FROM assignments;
SHOW INDEX FROM comments;
SHOW INDEX FROM status_history;

-- Baseline plan for the global recent-issues feed. Existing composite indexes
-- start with reporter_user_id or status, so neither has reported_at as its
-- leftmost key for this unfiltered ORDER BY.
EXPLAIN
SELECT issue_id, title, priority, status, reported_at
FROM issues
ORDER BY reported_at DESC
LIMIT 10;

-- Useful for the recent feed and date-window queries in 05_sql_queries.sql.
-- Do not add another copy: verify this index exists before reapplying manually.
CREATE INDEX idx_issues_reported_at ON issues (reported_at);

-- Compare the optimizer's chosen plan after the index is available.
EXPLAIN
SELECT issue_id, title, priority, status, reported_at
FROM issues
ORDER BY reported_at DESC
LIMIT 10;

-- Show the access path if the optimizer chooses to use the new index. The
-- tiny coursework dataset may still make a table scan cheaper in the natural
-- plan; FORCE INDEX is illustrative and is not a performance claim.
EXPLAIN
SELECT issue_id, title, priority, status, reported_at
FROM issues FORCE INDEX (idx_issues_reported_at)
ORDER BY reported_at DESC
LIMIT 10;

-- A covering index is deliberately not created; it would duplicate title and
-- status data and increase write/storage cost for a small read workload.
