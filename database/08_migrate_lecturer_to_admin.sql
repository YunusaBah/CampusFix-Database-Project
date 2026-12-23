-- CampusFix migration: replace the lecturer role with admin.
-- Target: an existing campusfix_db created from the previous project schema.
-- This migration preserves user IDs, issue records, assignments and audit history.
-- BACK UP campusfix_db before running. MySQL DDL statements implicitly commit.

USE campusfix_db;

-- Remove old role guards so existing lecturer accounts can be converted safely.
DROP TRIGGER IF EXISTS trg_users_preserve_assignment_roles_bu;
DROP TRIGGER IF EXISTS trg_assignments_validate_roles_bi;
DROP TRIGGER IF EXISTS trg_assignments_validate_roles_bu;

-- Temporarily allow both roles so existing lecturer values remain valid.
ALTER TABLE Users
  MODIFY COLUMN role ENUM('student', 'lecturer', 'admin', 'maintenance_staff') NOT NULL;

-- Convert the former lecturer accounts in place. IDs and all foreign-key
-- relationships remain unchanged.
UPDATE Users
SET role = 'admin',
    email = REPLACE(email, 'lecturer', 'admin')
WHERE role = 'lecturer';

-- Remove the legacy role only after all lecturer accounts are converted.
ALTER TABLE Users
  MODIFY COLUMN role ENUM('student', 'admin', 'maintenance_staff') NOT NULL;

DELIMITER $$

CREATE TRIGGER trg_assignments_validate_roles_bi
BEFORE INSERT ON Assignments
FOR EACH ROW
BEGIN
  DECLARE v_assignee_role VARCHAR(32) DEFAULT NULL;
  DECLARE v_assigner_role VARCHAR(32) DEFAULT NULL;

  SELECT role INTO v_assignee_role
    FROM Users WHERE user_id = NEW.assigned_to_user_id FOR UPDATE;
  SELECT role INTO v_assigner_role
    FROM Users WHERE user_id = NEW.assigned_by_user_id FOR UPDATE;

  IF v_assignee_role IS NULL OR v_assignee_role <> 'maintenance_staff' THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'assigned_to_user_id must reference maintenance_staff';
  END IF;
  IF v_assigner_role IS NULL OR v_assigner_role <> 'admin' THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'assigned_by_user_id must reference admin';
  END IF;
END$$

CREATE TRIGGER trg_assignments_validate_roles_bu
BEFORE UPDATE ON Assignments
FOR EACH ROW
BEGIN
  DECLARE v_assignee_role VARCHAR(32) DEFAULT NULL;
  DECLARE v_assigner_role VARCHAR(32) DEFAULT NULL;

  SELECT role INTO v_assignee_role
    FROM Users WHERE user_id = NEW.assigned_to_user_id FOR UPDATE;
  SELECT role INTO v_assigner_role
    FROM Users WHERE user_id = NEW.assigned_by_user_id FOR UPDATE;

  IF v_assignee_role IS NULL OR v_assignee_role <> 'maintenance_staff' THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'assigned_to_user_id must reference maintenance_staff';
  END IF;
  IF v_assigner_role IS NULL OR v_assigner_role <> 'admin' THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'assigned_by_user_id must reference admin';
  END IF;
END$$

CREATE TRIGGER trg_users_preserve_assignment_roles_bu
BEFORE UPDATE ON Users
FOR EACH ROW
BEGIN
  IF NEW.role <> OLD.role THEN
    IF NEW.role <> 'maintenance_staff'
       AND EXISTS (SELECT 1 FROM Assignments WHERE assigned_to_user_id = OLD.user_id) THEN
      SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Cannot change role: user has assignment history as assignee';
    END IF;
    IF NEW.role <> 'admin'
       AND EXISTS (SELECT 1 FROM Assignments WHERE assigned_by_user_id = OLD.user_id) THEN
      SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Cannot change role: user has assignment history as assigner';
    END IF;
  END IF;
END$$

DELIMITER ;

-- Post-migration verification. Expected roles: student, admin, maintenance_staff.
SELECT role, COUNT(*) AS user_count
FROM Users
GROUP BY role
ORDER BY role;

-- This query must return zero rows.
SELECT a.assignment_id, a.assigned_by_user_id, u.role
FROM Assignments AS a
JOIN Users AS u ON u.user_id = a.assigned_by_user_id
WHERE u.role <> 'admin';

-- This query must return zero rows.
SELECT a.assignment_id, a.assigned_to_user_id, u.role
FROM Assignments AS a
JOIN Users AS u ON u.user_id = a.assigned_to_user_id
WHERE u.role <> 'maintenance_staff';
