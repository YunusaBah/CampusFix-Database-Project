# Indexing and Transaction Analysis

## Index review

Before adding an index, the existing issue indexes were inspected. `idx_issues_status_reported(status, reported_at)` supports status-filtered date queries; `idx_issues_reporter_reported(reporter_user_id, reported_at)` supports a reporter's date-ordered history. Neither starts with `reported_at` for a global, unfiltered recent-issues feed.

`database/06_indexing.sql` adds `idx_issues_reported_at(reported_at)` for that feed. The query's baseline `EXPLAIN` used a table scan followed by a sort (estimated 21 rows, cost 2.35). After adding the index, the unforced optimizer still chose the table scan and sort at the same estimated cost because the table has only 20 rows. `EXPLAIN` with `FORCE INDEX` showed a reverse index scan using `idx_issues_reported_at` (estimated 10 rows, cost 3.1). This confirms the access path is available; it does not prove a runtime speedup. On a larger dataset, an ordered index can avoid sorting and scanning unrelated rows, but indexes consume storage and add write/maintenance work.

The script is a one-time index migration. Inspect `SHOW INDEX FROM issues` before reapplying it.

## Transaction behavior

`database/07_transactions.sql` demonstrates two InnoDB transactions:

- **COMMIT:** move issue 11 from `in_progress` to `resolved`, let the trigger set `resolved_at` and add the transition-history row, mark assignment 14 completed, then commit. Both changes persist together.
- **ROLLBACK:** move issue 12 to `acknowledged`, change its priority and accept assignment 15, then roll back. Verification showed the original `in_progress` status, `high` priority, `assigned` state and two history rows remained.

The examples show atomicity by committing or reverting related writes together, consistency through the existing constraints/triggers, isolation through InnoDB transaction boundaries, and durability of committed state. The status-history trigger writes within the same transaction as the issue update.
