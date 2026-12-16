-- CampusFix schema for MySQL 9.6.
-- Run only after confirming campusfix_db is absent or explicitly approved empty.
-- Foreign keys use RESTRICT to preserve referenced records and audit history.
USE campusfix_db;

-- Independent parent tables.
CREATE TABLE Departments (
  department_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  department_name VARCHAR(100) NOT NULL,
  department_code VARCHAR(20) NOT NULL,
  description VARCHAR(255) NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pk_departments PRIMARY KEY (department_id),
  CONSTRAINT uq_departments_name UNIQUE (department_name),
  CONSTRAINT uq_departments_code UNIQUE (department_code)
) ENGINE=InnoDB DEFAULT CHARACTER SET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE Locations (
  location_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  location_name VARCHAR(120) NOT NULL,
  campus_name VARCHAR(100) NOT NULL,
  building_name VARCHAR(100) NOT NULL,
  room_number VARCHAR(30) NULL,
  location_type ENUM(
    'classroom', 'laboratory', 'office', 'library', 'restroom',
    'lecture_hall', 'outdoor', 'other'
  ) NOT NULL,
  description VARCHAR(255) NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pk_locations PRIMARY KEY (location_id),
  CONSTRAINT uq_locations_campus_building_name
    UNIQUE (campus_name, building_name, location_name)
) ENGINE=InnoDB DEFAULT CHARACTER SET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE Categories (
  category_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  category_name VARCHAR(100) NOT NULL,
  category_code VARCHAR(20) NOT NULL,
  description VARCHAR(255) NULL,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pk_categories PRIMARY KEY (category_id),
  CONSTRAINT uq_categories_name UNIQUE (category_name),
  CONSTRAINT uq_categories_code UNIQUE (category_code)
) ENGINE=InnoDB DEFAULT CHARACTER SET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Users depends on Departments.
CREATE TABLE Users (
  user_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  department_id INT UNSIGNED NOT NULL,
  first_name VARCHAR(50) NOT NULL,
  last_name VARCHAR(50) NOT NULL,
  email VARCHAR(120) NOT NULL,
  phone VARCHAR(20) NULL,
  role ENUM('student', 'lecturer', 'maintenance_staff') NOT NULL,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pk_users PRIMARY KEY (user_id),
  CONSTRAINT uq_users_email UNIQUE (email),
  KEY idx_users_department_id (department_id),
  KEY idx_users_role (role),
  CONSTRAINT fk_users_department
    FOREIGN KEY (department_id) REFERENCES Departments (department_id)
    ON UPDATE RESTRICT ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARACTER SET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Issues depends on Users, Locations, and Categories.
CREATE TABLE Issues (
  issue_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  reporter_user_id INT UNSIGNED NOT NULL,
  location_id INT UNSIGNED NOT NULL,
  category_id INT UNSIGNED NOT NULL,
  title VARCHAR(150) NOT NULL,
  description TEXT NOT NULL,
  priority ENUM('low', 'normal', 'high', 'urgent') NOT NULL DEFAULT 'normal',
  status ENUM(
    'submitted', 'acknowledged', 'in_progress', 'on_hold',
    'resolved', 'closed', 'rejected'
  ) NOT NULL DEFAULT 'submitted',
  reported_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  resolved_at DATETIME NULL,
  CONSTRAINT pk_issues PRIMARY KEY (issue_id),
  -- Required as the referenced key for Feedback's reporter-matching FK.
  CONSTRAINT uq_issues_id_reporter UNIQUE (issue_id, reporter_user_id),
  KEY idx_issues_reporter_reported (reporter_user_id, reported_at),
  KEY idx_issues_location_id (location_id),
  KEY idx_issues_category_id (category_id),
  KEY idx_issues_status_reported (status, reported_at),
  CONSTRAINT fk_issues_reporter
    FOREIGN KEY (reporter_user_id) REFERENCES Users (user_id)
    ON UPDATE RESTRICT ON DELETE RESTRICT,
  CONSTRAINT fk_issues_location
    FOREIGN KEY (location_id) REFERENCES Locations (location_id)
    ON UPDATE RESTRICT ON DELETE RESTRICT,
  CONSTRAINT fk_issues_category
    FOREIGN KEY (category_id) REFERENCES Categories (category_id)
    ON UPDATE RESTRICT ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARACTER SET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Assignments preserves history. The generated nullable key is populated only
-- for active statuses; UNIQUE therefore allows many historical rows but only
-- one assigned/accepted row per issue.
CREATE TABLE Assignments (
  assignment_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  issue_id INT UNSIGNED NOT NULL,
  assigned_to_user_id INT UNSIGNED NOT NULL,
  assigned_by_user_id INT UNSIGNED NOT NULL,
  assigned_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  due_date DATETIME NULL,
  assignment_status ENUM('assigned', 'accepted', 'completed', 'cancelled')
    NOT NULL DEFAULT 'assigned',
  notes VARCHAR(255) NULL,
  active_issue_id INT UNSIGNED GENERATED ALWAYS AS (
    CASE WHEN assignment_status IN ('assigned', 'accepted') THEN issue_id ELSE NULL END
  ) STORED,
  CONSTRAINT pk_assignments PRIMARY KEY (assignment_id),
  CONSTRAINT uq_assignments_one_active_per_issue UNIQUE (active_issue_id),
  KEY idx_assignments_issue_history (issue_id, assigned_at),
  KEY idx_assignments_assignee_status (assigned_to_user_id, assignment_status),
  KEY idx_assignments_assigner_id (assigned_by_user_id),
  CONSTRAINT fk_assignments_issue
    FOREIGN KEY (issue_id) REFERENCES Issues (issue_id)
    ON UPDATE RESTRICT ON DELETE RESTRICT,
  CONSTRAINT fk_assignments_assignee
    FOREIGN KEY (assigned_to_user_id) REFERENCES Users (user_id)
    ON UPDATE RESTRICT ON DELETE RESTRICT,
  CONSTRAINT fk_assignments_assigner
    FOREIGN KEY (assigned_by_user_id) REFERENCES Users (user_id)
    ON UPDATE RESTRICT ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARACTER SET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE Comments (
  comment_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  issue_id INT UNSIGNED NOT NULL,
  user_id INT UNSIGNED NOT NULL,
  comment_text TEXT NOT NULL,
  is_internal BOOLEAN NOT NULL DEFAULT FALSE,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pk_comments PRIMARY KEY (comment_id),
  KEY idx_comments_issue_created (issue_id, created_at),
  KEY idx_comments_user_id (user_id),
  CONSTRAINT fk_comments_issue
    FOREIGN KEY (issue_id) REFERENCES Issues (issue_id)
    ON UPDATE RESTRICT ON DELETE RESTRICT,
  CONSTRAINT fk_comments_user
    FOREIGN KEY (user_id) REFERENCES Users (user_id)
    ON UPDATE RESTRICT ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARACTER SET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE Status_History (
  history_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  issue_id INT UNSIGNED NOT NULL,
  changed_by_user_id INT UNSIGNED NOT NULL,
  previous_status ENUM(
    'submitted', 'acknowledged', 'in_progress', 'on_hold',
    'resolved', 'closed', 'rejected'
  ) NULL,
  new_status ENUM(
    'submitted', 'acknowledged', 'in_progress', 'on_hold',
    'resolved', 'closed', 'rejected'
  ) NOT NULL,
  change_note VARCHAR(255) NULL,
  changed_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pk_status_history PRIMARY KEY (history_id),
  KEY idx_status_history_issue_changed (issue_id, changed_at),
  KEY idx_status_history_changed_by (changed_by_user_id),
  CONSTRAINT fk_status_history_issue
    FOREIGN KEY (issue_id) REFERENCES Issues (issue_id)
    ON UPDATE RESTRICT ON DELETE RESTRICT,
  CONSTRAINT fk_status_history_user
    FOREIGN KEY (changed_by_user_id) REFERENCES Users (user_id)
    ON UPDATE RESTRICT ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARACTER SET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE Feedback (
  feedback_id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  issue_id INT UNSIGNED NOT NULL,
  user_id INT UNSIGNED NOT NULL,
  rating TINYINT UNSIGNED NOT NULL,
  feedback_comment TEXT NULL,
  submitted_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT pk_feedback PRIMARY KEY (feedback_id),
  CONSTRAINT uq_feedback_issue UNIQUE (issue_id),
  CONSTRAINT chk_feedback_rating CHECK (rating BETWEEN 1 AND 5),
  KEY idx_feedback_issue_reporter (issue_id, user_id),
  KEY idx_feedback_user_id (user_id),
  -- This composite FK makes feedback.user_id equal the issue's reporter.
  CONSTRAINT fk_feedback_issue_reporter
    FOREIGN KEY (issue_id, user_id) REFERENCES Issues (issue_id, reporter_user_id)
    ON UPDATE RESTRICT ON DELETE RESTRICT,
  -- Keep the documented direct Users-to-Feedback relationship explicit too.
  CONSTRAINT fk_feedback_user
    FOREIGN KEY (user_id) REFERENCES Users (user_id)
    ON UPDATE RESTRICT ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARACTER SET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Database-level role rules. Existing assignment history keeps its original
-- role semantics, so a user referenced as an assignee/assigner cannot later be
-- changed to an incompatible role.
DELIMITER $$

CREATE TRIGGER trg_issues_resolved_at_bi
BEFORE INSERT ON Issues
FOR EACH ROW
BEGIN
  IF NEW.status = 'resolved' AND NEW.resolved_at IS NULL THEN
    SET NEW.resolved_at = CURRENT_TIMESTAMP;
  END IF;
END$$

CREATE TRIGGER trg_issues_resolved_at_bu
BEFORE UPDATE ON Issues
FOR EACH ROW
BEGIN
  IF NEW.status = 'resolved' AND OLD.status <> 'resolved' AND NEW.resolved_at IS NULL THEN
    SET NEW.resolved_at = CURRENT_TIMESTAMP;
  END IF;
END$$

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
  IF v_assigner_role IS NULL OR v_assigner_role <> 'lecturer' THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'assigned_by_user_id must reference lecturer';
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
  IF v_assigner_role IS NULL OR v_assigner_role <> 'lecturer' THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'assigned_by_user_id must reference lecturer';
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
    IF NEW.role <> 'lecturer'
       AND EXISTS (SELECT 1 FROM Assignments WHERE assigned_by_user_id = OLD.user_id) THEN
      SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Cannot change role: user has assignment history as assigner';
    END IF;
  END IF;
END$$

CREATE TRIGGER trg_users_deactivate_instead_of_delete_bd
BEFORE DELETE ON Users
FOR EACH ROW
BEGIN
  SIGNAL SQLSTATE '45000'
    SET MESSAGE_TEXT = 'Deactivate users with is_active instead of deleting them';
END$$

CREATE TRIGGER trg_assignments_preserve_terminal_history_bu
BEFORE UPDATE ON Assignments
FOR EACH ROW
BEGIN
  IF OLD.assignment_status IN ('completed', 'cancelled')
     AND NEW.assignment_status <> OLD.assignment_status THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Completed or cancelled assignments are historical and cannot be reactivated';
  END IF;
END$$

-- The composite FK enforces reporter identity. These triggers enforce the
-- resolved-status eligibility rule on submission and when feedback is moved.
CREATE TRIGGER trg_feedback_requires_resolved_issue_bi
BEFORE INSERT ON Feedback
FOR EACH ROW
BEGIN
  DECLARE v_issue_status VARCHAR(32) DEFAULT NULL;
  SELECT status INTO v_issue_status
    FROM Issues WHERE issue_id = NEW.issue_id FOR UPDATE;
  IF v_issue_status IS NULL OR v_issue_status <> 'resolved' THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Feedback can be submitted only for a resolved issue';
  END IF;
END$$

CREATE TRIGGER trg_feedback_requires_resolved_issue_bu
BEFORE UPDATE ON Feedback
FOR EACH ROW
BEGIN
  DECLARE v_issue_status VARCHAR(32) DEFAULT NULL;
  IF NEW.issue_id <> OLD.issue_id THEN
    SELECT status INTO v_issue_status
      FROM Issues WHERE issue_id = NEW.issue_id FOR UPDATE;
    IF v_issue_status IS NULL OR v_issue_status <> 'resolved' THEN
      SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Feedback can be moved only to a resolved issue';
    END IF;
  END IF;
END$$

-- Initial status history is attributed to the reporter. For later status
-- changes, set @campusfix_changed_by_user_id to a valid Users.user_id in the
-- same connection before updating Issues.status. The AFTER trigger records the
-- change in the same InnoDB statement/transaction; failure rolls back the
-- status update too. Update one issue status per statement/actor context.
CREATE TRIGGER trg_issues_initial_status_history_ai
AFTER INSERT ON Issues
FOR EACH ROW
BEGIN
  INSERT INTO Status_History
    (issue_id, changed_by_user_id, previous_status, new_status, change_note)
  VALUES
    (NEW.issue_id, NEW.reporter_user_id, NULL, NEW.status, 'Initial issue status');
END$$

CREATE TRIGGER trg_issues_status_history_au
AFTER UPDATE ON Issues
FOR EACH ROW
BEGIN
  IF NOT (NEW.status <=> OLD.status) THEN
    IF @campusfix_changed_by_user_id IS NULL THEN
      SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Set @campusfix_changed_by_user_id before changing issue status';
    END IF;
    INSERT INTO Status_History
      (issue_id, changed_by_user_id, previous_status, new_status)
    VALUES
      (NEW.issue_id, @campusfix_changed_by_user_id, OLD.status, NEW.status);
    SET @campusfix_changed_by_user_id = NULL;
  END IF;
END$$

DELIMITER ;
