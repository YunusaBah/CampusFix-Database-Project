-- Read-only audit for the already-migrated campusfix_db. Do not append writes.
USE campusfix_db;

SELECT 'departments' AS table_name, COUNT(*) AS exact_rows FROM departments
UNION ALL SELECT 'users', COUNT(*) FROM users
UNION ALL SELECT 'locations', COUNT(*) FROM locations
UNION ALL SELECT 'categories', COUNT(*) FROM categories
UNION ALL SELECT 'issues', COUNT(*) FROM issues
UNION ALL SELECT 'assignments', COUNT(*) FROM assignments
UNION ALL SELECT 'comments', COUNT(*) FROM comments
UNION ALL SELECT 'status_history', COUNT(*) FROM status_history
UNION ALL SELECT 'feedback', COUNT(*) FROM feedback;

SELECT role, COUNT(*) AS user_count FROM users GROUP BY role ORDER BY role;
SELECT COUNT(*) AS invalid_assignment_creators
FROM assignments a JOIN users u ON u.user_id = a.assigned_by_user_id
WHERE u.role <> 'admin';
SELECT COUNT(*) AS invalid_assignment_recipients
FROM assignments a JOIN users u ON u.user_id = a.assigned_to_user_id
WHERE u.role <> 'maintenance_staff';
SELECT COUNT(*) AS orphaned_assignment_references
FROM assignments a
LEFT JOIN users creator ON creator.user_id = a.assigned_by_user_id
LEFT JOIN users recipient ON recipient.user_id = a.assigned_to_user_id
WHERE creator.user_id IS NULL OR recipient.user_id IS NULL;

SELECT table_name, column_name, column_type, is_nullable, column_key
FROM information_schema.columns
WHERE table_schema = DATABASE()
ORDER BY table_name, ordinal_position;
SELECT table_name, constraint_name, constraint_type
FROM information_schema.table_constraints
WHERE constraint_schema = DATABASE()
ORDER BY table_name, constraint_type, constraint_name;
SELECT trigger_name, event_manipulation, action_statement
FROM information_schema.triggers
WHERE trigger_schema = DATABASE()
ORDER BY trigger_name;
SELECT table_name, index_name, column_name, seq_in_index, non_unique
FROM information_schema.statistics
WHERE table_schema = DATABASE()
ORDER BY table_name, index_name, seq_in_index;
