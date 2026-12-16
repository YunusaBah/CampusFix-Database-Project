-- CampusFix operational query collection. These are read-only examples.
USE campusfix_db;

-- 1. Issue list with reporter identity.
SELECT i.issue_id, i.title, CONCAT(u.first_name, ' ', u.last_name) AS reporter,
       i.priority, i.status, i.reported_at
FROM issues AS i JOIN users AS u ON u.user_id = i.reporter_user_id
ORDER BY i.reported_at DESC;

-- 2. Issues with location and category details.
SELECT i.issue_id, i.title, l.campus_name, l.building_name, l.location_name,
       c.category_name
FROM issues AS i
JOIN locations AS l ON l.location_id = i.location_id
JOIN categories AS c ON c.category_id = i.category_id;

-- 3. Assignment history with both user roles.
SELECT a.assignment_id, a.issue_id, i.title, a.assignment_status,
       CONCAT(assignee.first_name, ' ', assignee.last_name) AS maintenance_staff,
       CONCAT(assigner.first_name, ' ', assigner.last_name) AS created_by,
       a.assigned_at, a.due_date
FROM assignments AS a
JOIN issues AS i ON i.issue_id = a.issue_id
JOIN users AS assignee ON assignee.user_id = a.assigned_to_user_id
JOIN users AS assigner ON assigner.user_id = a.assigned_by_user_id
ORDER BY a.assigned_at DESC;

-- 4. Current workload by maintenance worker, including staff with no active work.
SELECT u.user_id, CONCAT(u.first_name, ' ', u.last_name) AS maintenance_staff,
       COUNT(a.assignment_id) AS active_assignments
FROM users AS u
LEFT JOIN assignments AS a
  ON a.assigned_to_user_id = u.user_id
 AND a.assignment_status IN ('assigned', 'accepted')
WHERE u.role = 'maintenance_staff'
GROUP BY u.user_id, u.first_name, u.last_name
ORDER BY active_assignments DESC, maintenance_staff;

-- 5. Aggregate issue counts by status.
SELECT status, COUNT(*) AS issue_count
FROM issues
GROUP BY status
ORDER BY issue_count DESC, status;

-- 6. Aggregate issue counts by category, including categories with no reports.
SELECT c.category_name, COUNT(i.issue_id) AS issue_count
FROM categories AS c
LEFT JOIN issues AS i ON i.category_id = c.category_id
GROUP BY c.category_id, c.category_name
ORDER BY issue_count DESC, c.category_name;

-- 7. Issue counts by campus and building.
SELECT l.campus_name, l.building_name, COUNT(i.issue_id) AS issue_count
FROM locations AS l
LEFT JOIN issues AS i ON i.location_id = l.location_id
GROUP BY l.campus_name, l.building_name
ORDER BY issue_count DESC, l.campus_name, l.building_name;

-- 8. Feedback volume and average rating.
SELECT COUNT(*) AS feedback_count, ROUND(AVG(rating), 2) AS average_rating
FROM feedback;

-- 9. Highest-rated categories (only categories with feedback are included).
SELECT c.category_name, COUNT(f.feedback_id) AS feedback_count,
       ROUND(AVG(f.rating), 2) AS average_rating
FROM categories AS c
JOIN issues AS i ON i.category_id = c.category_id
JOIN feedback AS f ON f.issue_id = i.issue_id
GROUP BY c.category_id, c.category_name
ORDER BY average_rating DESC, feedback_count DESC;

-- 10. Ten most recently reported issues.
SELECT issue_id, title, priority, status, reported_at
FROM issues
ORDER BY reported_at DESC
LIMIT 10;

-- 11. Urgent issues that have not been resolved, closed, or rejected.
SELECT issue_id, title, status, reported_at
FROM issues
WHERE priority = 'urgent' AND status NOT IN ('resolved', 'closed', 'rejected')
ORDER BY reported_at;

-- 12. Reporters whose issue count is above the average per registered user.
SELECT u.user_id, CONCAT(u.first_name, ' ', u.last_name) AS reporter,
       COUNT(i.issue_id) AS reported_issues
FROM users AS u
JOIN issues AS i ON i.reporter_user_id = u.user_id
GROUP BY u.user_id, u.first_name, u.last_name
HAVING COUNT(i.issue_id) > (
  SELECT AVG(issue_count)
  FROM (SELECT COUNT(i2.issue_id) AS issue_count
        FROM users AS u2
        LEFT JOIN issues AS i2 ON i2.reporter_user_id = u2.user_id
        GROUP BY u2.user_id) AS reporter_totals
)
ORDER BY reported_issues DESC;

-- 13. Categories with more reports than the average category count.
SELECT c.category_name, COUNT(i.issue_id) AS issue_count
FROM categories AS c
LEFT JOIN issues AS i ON i.category_id = c.category_id
GROUP BY c.category_id, c.category_name
HAVING COUNT(i.issue_id) > (
  SELECT AVG(category_count)
  FROM (SELECT COUNT(i2.issue_id) AS category_count
        FROM categories AS c2
        LEFT JOIN issues AS i2 ON i2.category_id = c2.category_id
        GROUP BY c2.category_id) AS category_totals
)
ORDER BY issue_count DESC;

-- 14. Resolution time summary in hours for resolved issues.
SELECT COUNT(*) AS resolved_issue_count,
       ROUND(AVG(TIMESTAMPDIFF(HOUR, reported_at, resolved_at)), 2)
         AS average_resolution_hours,
       MIN(TIMESTAMPDIFF(HOUR, reported_at, resolved_at)) AS fastest_hours,
       MAX(TIMESTAMPDIFF(HOUR, reported_at, resolved_at)) AS slowest_hours
FROM issues
WHERE status = 'resolved' AND resolved_at IS NOT NULL;

-- 15. Recent issue discussion with authors.
SELECT c.comment_id, c.issue_id, i.title,
       CONCAT(u.first_name, ' ', u.last_name) AS author,
       c.is_internal, c.comment_text, c.created_at
FROM comments AS c
JOIN issues AS i ON i.issue_id = c.issue_id
JOIN users AS u ON u.user_id = c.user_id
ORDER BY c.created_at DESC
LIMIT 20;

-- 16. Status change timeline with the user who made each change.
SELECT h.issue_id, i.title, h.previous_status, h.new_status,
       CONCAT(u.first_name, ' ', u.last_name) AS changed_by, h.changed_at
FROM status_history AS h
JOIN issues AS i ON i.issue_id = h.issue_id
JOIN users AS u ON u.user_id = h.changed_by_user_id
ORDER BY h.changed_at DESC, h.history_id DESC;

-- 17. Assignment outcomes by status.
SELECT assignment_status, COUNT(*) AS assignment_count
FROM assignments
GROUP BY assignment_status
ORDER BY assignment_count DESC;

-- 18. Issues with no current assignment.
SELECT i.issue_id, i.title, i.status
FROM issues AS i
LEFT JOIN assignments AS a
  ON a.issue_id = i.issue_id
 AND a.assignment_status IN ('assigned', 'accepted')
WHERE a.assignment_id IS NULL
ORDER BY i.reported_at DESC;
