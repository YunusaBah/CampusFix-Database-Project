-- CampusFix CRUD demonstrations for MySQL 9.6.
-- Safe to run against the populated sample database. The issue CREATE/READ/
-- UPDATE demonstration is rolled back so it leaves no test issue or history.
-- The DELETE demonstration inserts and deletes only its own unused location.

USE campusfix_db;

SET @campusfix_changed_by_user_id = NULL;
START TRANSACTION;

-- CREATE: the insert trigger creates the initial status-history row.
INSERT INTO issues
  (reporter_user_id, location_id, category_id, title, description,
   priority, status)
VALUES
  (1, 1, 1,
   'CRUD demonstration issue - temporary projector check',
   'Temporary row used to demonstrate issue creation, reading, and updating.',
   'normal', 'submitted');
SET @crud_issue_id = LAST_INSERT_ID();

-- Give the temporary issue an assignment so the READ example includes the
-- maintenance recipient and lecturer creator as well as its lookup records.
INSERT INTO assignments
  (issue_id, assigned_to_user_id, assigned_by_user_id,
   assignment_status, notes)
VALUES
  (@crud_issue_id, 21, 11, 'assigned',
   'Temporary assignment for the CRUD relationship demonstration.');

-- READ: show the new issue with its reporter, location, and category.
SELECT i.issue_id, i.title, i.priority, i.status,
       CONCAT(u.first_name, ' ', u.last_name) AS reporter,
       l.campus_name, l.building_name, l.location_name,
       c.category_name,
       a.assignment_id, CONCAT(assignee.first_name, ' ', assignee.last_name)
         AS assigned_maintenance_staff,
       CONCAT(assigner.first_name, ' ', assigner.last_name) AS assignment_created_by,
       a.assignment_status
FROM issues AS i
JOIN users AS u ON u.user_id = i.reporter_user_id
JOIN locations AS l ON l.location_id = i.location_id
JOIN categories AS c ON c.category_id = i.category_id
LEFT JOIN assignments AS a ON a.issue_id = i.issue_id
LEFT JOIN users AS assignee ON assignee.user_id = a.assigned_to_user_id
LEFT JOIN users AS assigner ON assigner.user_id = a.assigned_by_user_id
WHERE i.issue_id = @crud_issue_id;

-- UPDATE: change a meaningful priority attribute and then the status.
UPDATE issues
SET priority = 'high'
WHERE issue_id = @crud_issue_id;

SET @campusfix_changed_by_user_id = 11;
UPDATE issues
SET status = 'acknowledged'
WHERE issue_id = @crud_issue_id AND status = 'submitted';

-- The trigger-generated event is visible inside this transaction.
SELECT i.issue_id, i.priority, i.status, h.previous_status, h.new_status,
       h.changed_by_user_id, h.changed_at
FROM issues AS i
JOIN status_history AS h ON h.issue_id = i.issue_id
WHERE i.issue_id = @crud_issue_id
ORDER BY h.history_id;

-- Remove the temporary issue and its trigger history by rolling back.
ROLLBACK;
SET @campusfix_changed_by_user_id = NULL;
SELECT COUNT(*) AS temporary_issue_rows_after_rollback
FROM issues
WHERE title = 'CRUD demonstration issue - temporary projector check';

-- DELETE: create a disposable location with no references and delete only that
-- exact row. The unique tuple is available again after this transaction.
START TRANSACTION;
INSERT INTO locations
  (location_name, campus_name, building_name, room_number, location_type,
   description)
VALUES
  ('CRUD Delete Demonstration Location', 'Faraba Campus', 'CRUD Demo Block',
   NULL, 'other', 'Disposable row used only to demonstrate safe DELETE.');
SET @crud_location_id = LAST_INSERT_ID();

SELECT location_id, campus_name, building_name, location_name
FROM locations
WHERE location_id = @crud_location_id;

DELETE FROM locations
WHERE location_id = @crud_location_id;

SELECT COUNT(*) AS disposable_location_rows_after_delete
FROM locations
WHERE location_id = @crud_location_id;
COMMIT;

-- Users are intentionally not deleted: the user trigger requires deactivation.
