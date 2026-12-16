-- CampusFix transaction demonstrations.
-- COMMIT completes issue 11 and its active assignment atomically.
-- ROLLBACK demonstrates that both a status and assignment change, including
-- trigger-generated history, are discarded together.
USE campusfix_db;

SET @campusfix_changed_by_user_id = NULL;

-- COMMIT example: capture the known starting state before making changes.
SELECT i.issue_id, i.status, a.assignment_id, a.assignment_status
FROM issues AS i
JOIN assignments AS a ON a.issue_id = i.issue_id
WHERE i.issue_id = 11 AND a.assignment_id = 14;

START TRANSACTION;
SET @campusfix_changed_by_user_id = 11;
UPDATE issues
SET status = 'resolved'
WHERE issue_id = 11 AND status = 'in_progress';

UPDATE assignments
SET assignment_status = 'completed',
    notes = 'Work completed and verified in the transaction demonstration.'
WHERE assignment_id = 14 AND assignment_status = 'assigned';
COMMIT;
SET @campusfix_changed_by_user_id = NULL;

-- Verify the committed status, completion, and trigger-created history event.
SELECT i.issue_id, i.status, i.resolved_at,
       a.assignment_id, a.assignment_status,
       h.previous_status, h.new_status, h.changed_by_user_id, h.changed_at
FROM issues AS i
JOIN assignments AS a ON a.issue_id = i.issue_id AND a.assignment_id = 14
JOIN status_history AS h ON h.issue_id = i.issue_id
WHERE i.issue_id = 11
ORDER BY h.history_id DESC
LIMIT 1;

-- ROLLBACK example: the status trigger inserts history in the same transaction.
SELECT i.issue_id, i.status, i.priority, a.assignment_status,
       (SELECT COUNT(*) FROM status_history h WHERE h.issue_id = i.issue_id)
         AS history_count_before
FROM issues AS i
JOIN assignments AS a ON a.issue_id = i.issue_id AND a.assignment_id = 15
WHERE i.issue_id = 12;

START TRANSACTION;
SET @campusfix_changed_by_user_id = 12;
UPDATE issues
SET status = 'acknowledged', priority = 'urgent'
WHERE issue_id = 12 AND status = 'in_progress';

UPDATE assignments
SET assignment_status = 'accepted'
WHERE assignment_id = 15 AND assignment_status = 'assigned';
ROLLBACK;
SET @campusfix_changed_by_user_id = NULL;

-- The original values and history count remain unchanged after rollback.
SELECT i.issue_id, i.status, i.priority, a.assignment_status,
       (SELECT COUNT(*) FROM status_history h WHERE h.issue_id = i.issue_id)
         AS history_count_after
FROM issues AS i
JOIN assignments AS a ON a.issue_id = i.issue_id AND a.assignment_id = 15
WHERE i.issue_id = 12;

-- ACID: InnoDB makes the paired issue/assignment changes atomic, preserves
-- constraints (consistency), isolates each transaction, and retains committed
-- work durably. The status-history trigger participates in the same transaction.
