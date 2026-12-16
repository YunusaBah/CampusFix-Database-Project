-- GENERATED FILE: rebuild with database/build_complete_sql.ps1.
-- ONE-TIME INITIALIZATION ONLY. Requires campusfix_db not to exist.
-- Contains the sample INSERTs and CREATE INDEX; never replay on a populated database.
-- Component sources are concatenated once each, in dependency order.

-- =====================================================================
-- BEGIN DATABASE CREATION: 01_create_database.sql
-- =====================================================================
-- CampusFix database initialization.
-- This script intentionally does not use IF NOT EXISTS: inspect campusfix_db
-- before running it so an existing database is never silently reused.
CREATE DATABASE campusfix_db
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_0900_ai_ci;

USE campusfix_db;


-- =====================================================================
-- BEGIN TABLES, CONSTRAINTS, INDEXES AND TRIGGERS: 02_create_tables.sql
-- =====================================================================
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


-- =====================================================================
-- BEGIN ONE-TIME SAMPLE DATA: 03_insert_sample_data.sql
-- =====================================================================
-- CampusFix Phase 5: synthetic sample data for MySQL 9.6.
-- Execute once against the verified, empty campusfix_db database.
-- This file contains DML only. It does not alter the schema or disable FKs.
-- Explicit IDs are safe for the confirmed empty database and make this dataset
-- reproducible. Do not rerun after it has committed.

USE campusfix_db;

START TRANSACTION;

-- Clear the status-change actor context before use. Each status update below
-- sets it immediately before exactly one Issues row update; the AFTER UPDATE
-- trigger consumes and clears it.
SET @campusfix_changed_by_user_id = NULL;

-- 1. Departments are the parent records for Users.
INSERT INTO departments
  (department_id, department_name, department_code, description, created_at)
VALUES
  (1, 'Computer Science', 'CS', 'Computing and software studies.', '2026-08-20 09:00:00'),
  (2, 'Information Technology', 'IT', 'Information systems and campus technology.', '2026-08-20 09:05:00'),
  (3, 'Engineering', 'ENG', 'Engineering studies and laboratories.', '2026-08-20 09:10:00'),
  (4, 'Mathematics', 'MATH', 'Mathematics and quantitative studies.', '2026-08-20 09:15:00'),
  (5, 'Physics', 'PHYS', 'Physics teaching and laboratory studies.', '2026-08-20 09:20:00'),
  (6, 'Chemistry', 'CHEM', 'Chemistry teaching and laboratory studies.', '2026-08-20 09:25:00'),
  (7, 'Biology', 'BIO', 'Biological sciences and laboratory studies.', '2026-08-20 09:30:00'),
  (8, 'Business Administration', 'BUS', 'Business and management studies.', '2026-08-20 09:35:00'),
  (9, 'Economics', 'ECON', 'Economics and policy studies.', '2026-08-20 09:40:00'),
  (10, 'Development Studies', 'DEV', 'Development and community studies.', '2026-08-20 09:45:00');

-- 2. Locations and 3. Categories are independent parents for Issues.
-- The campus/building/location tuple is unique for each location.
INSERT INTO locations
  (location_id, location_name, campus_name, building_name, room_number,
   location_type, description, created_at)
VALUES
  (1, 'Lecture Hall 1', 'Faraba Campus', 'Academic Block A', 'LH-1', 'lecture_hall', 'Main teaching hall in Academic Block A.', '2026-08-21 09:00:00'),
  (2, 'Classroom 204', 'Faraba Campus', 'Academic Block B', '204', 'classroom', 'General teaching classroom on the second floor.', '2026-08-21 09:05:00'),
  (3, 'Physics Laboratory', 'Faraba Campus', 'Science Block', 'PHY-1', 'laboratory', 'Undergraduate physics teaching laboratory.', '2026-08-21 09:10:00'),
  (4, 'Computer Laboratory 1', 'Faraba Campus', 'ICT Block', 'ICT-1', 'laboratory', 'Student computer laboratory in the ICT Block.', '2026-08-21 09:15:00'),
  (5, 'Library Reading Hall', 'Faraba Campus', 'Main Library', 'LRH', 'library', 'Shared reading and study area.', '2026-08-21 09:20:00'),
  (6, 'Student Services Office', 'Faraba Campus', 'Administration Block', 'AS-12', 'office', 'Student services counter and office area.', '2026-08-21 09:25:00'),
  (7, 'Dining Hall Restroom', 'Faraba Campus', 'Student Centre', 'WC-N', 'restroom', 'Restroom beside the student dining hall.', '2026-08-21 09:30:00'),
  (8, 'Lecture Hall A', 'Kanifing Campus', 'Academic Block', 'LHA', 'lecture_hall', 'Lecture hall used for large classes.', '2026-08-21 09:35:00'),
  (9, 'Network Laboratory', 'Kanifing Campus', 'ICT Centre', 'NET-2', 'laboratory', 'Networking and computing laboratory.', '2026-08-21 09:40:00'),
  (10, 'Water Pump Room', 'Kanifing Campus', 'Maintenance Block', 'M-01', 'other', 'Campus water pump and supply equipment room.', '2026-08-21 09:45:00');

INSERT INTO categories
  (category_id, category_name, category_code, description, is_active, created_at)
VALUES
  (1, 'Projection Equipment', 'PROJ', 'Projectors, screens and classroom presentation equipment.', TRUE, '2026-08-22 09:00:00'),
  (2, 'Computer Equipment', 'COMPUTER', 'Desktop computers and laboratory peripherals.', TRUE, '2026-08-22 09:05:00'),
  (3, 'Electrical Fault', 'ELECTRICAL', 'Lighting, wiring, sockets and electrical safety.', TRUE, '2026-08-22 09:10:00'),
  (4, 'Internet Connectivity', 'INTERNET', 'Wi-Fi coverage and wired network access.', TRUE, '2026-08-22 09:15:00'),
  (5, 'Water Supply', 'WATER', 'Water pressure, pumps and supply interruptions.', TRUE, '2026-08-22 09:20:00'),
  (6, 'Classroom Furniture', 'FURNITURE', 'Desks, chairs and classroom fixtures.', TRUE, '2026-08-22 09:25:00'),
  (7, 'Plumbing', 'PLUMBING', 'Pipes, taps, drains and restroom fixtures.', TRUE, '2026-08-22 09:30:00'),
  (8, 'Sanitation', 'SANITATION', 'Waste collection and campus cleanliness.', TRUE, '2026-08-22 09:35:00'),
  (9, 'Library Equipment', 'LIBRARY', 'Library printers and other shared equipment.', TRUE, '2026-08-22 09:40:00'),
  (10, 'Building Infrastructure', 'INFRA', 'Ceilings, doors and other building fabric.', TRUE, '2026-08-22 09:45:00');

-- 4. Users follow Departments. IDs 1-10 are students, 11-20 are lecturers,
-- and 21-30 are maintenance staff. The reserved .example email domain keeps
-- these synthetic contacts from representing real accounts.
INSERT INTO users
  (user_id, department_id, first_name, last_name, email, phone, role, is_active, created_at)
VALUES
  (1, 1, 'Awa', 'Jallow', 'student01@campusfix.example', NULL, 'student', TRUE, '2026-09-01 08:00:00'),
  (2, 2, 'Lamin', 'Touray', 'student02@campusfix.example', NULL, 'student', TRUE, '2026-09-01 08:05:00'),
  (3, 3, 'Mariama', 'Bah', 'student03@campusfix.example', NULL, 'student', TRUE, '2026-09-01 08:10:00'),
  (4, 4, 'Ebrima', 'Ceesay', 'student04@campusfix.example', NULL, 'student', TRUE, '2026-09-01 08:15:00'),
  (5, 5, 'Fatou', 'Sowe', 'student05@campusfix.example', NULL, 'student', TRUE, '2026-09-01 08:20:00'),
  (6, 6, 'Modou', 'Sanneh', 'student06@campusfix.example', NULL, 'student', TRUE, '2026-09-01 08:25:00'),
  (7, 7, 'Binta', 'Njie', 'student07@campusfix.example', NULL, 'student', TRUE, '2026-09-01 08:30:00'),
  (8, 8, 'Omar', 'Jobe', 'student08@campusfix.example', NULL, 'student', TRUE, '2026-09-01 08:35:00'),
  (9, 9, 'Haddy', 'Bojang', 'student09@campusfix.example', NULL, 'student', TRUE, '2026-09-01 08:40:00'),
  (10, 10, 'Alieu', 'Darboe', 'student10@campusfix.example', NULL, 'student', TRUE, '2026-09-01 08:45:00'),
  (11, 1, 'Lamin', 'Jarju', 'lecturer01@campusfix.example', NULL, 'lecturer', TRUE, '2026-08-25 08:00:00'),
  (12, 2, 'Mariama', 'Fofana', 'lecturer02@campusfix.example', NULL, 'lecturer', TRUE, '2026-08-25 08:05:00'),
  (13, 3, 'Kebba', 'Sanyang', 'lecturer03@campusfix.example', NULL, 'lecturer', TRUE, '2026-08-25 08:10:00'),
  (14, 4, 'Aji', 'Gaye', 'lecturer04@campusfix.example', NULL, 'lecturer', TRUE, '2026-08-25 08:15:00'),
  (15, 5, 'Modou', 'Drammeh', 'lecturer05@campusfix.example', NULL, 'lecturer', TRUE, '2026-08-25 08:20:00'),
  (16, 6, 'Fatou', 'Camara', 'lecturer06@campusfix.example', NULL, 'lecturer', TRUE, '2026-08-25 08:25:00'),
  (17, 7, 'Omar', 'Ceesay', 'lecturer07@campusfix.example', NULL, 'lecturer', TRUE, '2026-08-25 08:30:00'),
  (18, 8, 'Ebrima', 'Jawara', 'lecturer08@campusfix.example', NULL, 'lecturer', TRUE, '2026-08-25 08:35:00'),
  (19, 9, 'Binta', 'Tamba', 'lecturer09@campusfix.example', NULL, 'lecturer', TRUE, '2026-08-25 08:40:00'),
  (20, 10, 'Isatou', 'Jatta', 'lecturer10@campusfix.example', NULL, 'lecturer', TRUE, '2026-08-25 08:45:00'),
  (21, 1, 'Sainey', 'Manneh', 'maintenance01@campusfix.example', NULL, 'maintenance_staff', TRUE, '2026-08-28 08:00:00'),
  (22, 2, 'Buba', 'Jobe', 'maintenance02@campusfix.example', NULL, 'maintenance_staff', TRUE, '2026-08-28 08:05:00'),
  (23, 3, 'Yusupha', 'Lowe', 'maintenance03@campusfix.example', NULL, 'maintenance_staff', TRUE, '2026-08-28 08:10:00'),
  (24, 4, 'Musa', 'Sowe', 'maintenance04@campusfix.example', NULL, 'maintenance_staff', TRUE, '2026-08-28 08:15:00'),
  (25, 5, 'Kumba', 'Sanyang', 'maintenance05@campusfix.example', NULL, 'maintenance_staff', TRUE, '2026-08-28 08:20:00'),
  (26, 6, 'Ousman', 'Jallow', 'maintenance06@campusfix.example', NULL, 'maintenance_staff', TRUE, '2026-08-28 08:25:00'),
  (27, 7, 'Amie', 'Ceesay', 'maintenance07@campusfix.example', NULL, 'maintenance_staff', TRUE, '2026-08-28 08:30:00'),
  (28, 8, 'Lamin', 'Bojang', 'maintenance08@campusfix.example', NULL, 'maintenance_staff', TRUE, '2026-08-28 08:35:00'),
  (29, 9, 'Fatou', 'Manneh', 'maintenance09@campusfix.example', NULL, 'maintenance_staff', TRUE, '2026-08-28 08:40:00'),
  (30, 10, 'Ebrima', 'Sanyang', 'maintenance10@campusfix.example', NULL, 'maintenance_staff', TRUE, '2026-08-28 08:45:00');

-- 5. Insert 20 issues in their initial submitted state. The AFTER INSERT
-- trigger creates one initial Status_History row for every issue. No direct
-- Status_History insert is made by this script.
INSERT INTO issues
  (issue_id, reporter_user_id, location_id, category_id, title, description,
   priority, status, reported_at)
VALUES
  (1, 1, 1, 1, 'Projector has no picture in Lecture Hall 1', 'The projector powers on but does not display the lecturer laptop image. The room is scheduled for several classes this week.', 'high', 'submitted', '2026-12-01 08:15:00'),
  (2, 2, 4, 2, 'Computer stations restart during lab sessions', 'Three student computers in Computer Laboratory 1 restart without warning when programming software is opened.', 'high', 'submitted', '2026-12-02 09:20:00'),
  (3, 3, 2, 3, 'Exposed electrical wire beside classroom socket', 'A damaged cable cover has left wiring visible near the front wall socket in Classroom 204.', 'urgent', 'submitted', '2026-12-03 10:05:00'),
  (4, 4, 9, 4, 'Unstable network connection in Network Laboratory', 'The wired connection drops repeatedly during practical sessions and prevents students from reaching course resources.', 'high', 'submitted', '2026-12-04 11:10:00'),
  (5, 5, 3, 5, 'Low water pressure in the Science Block', 'Water pressure at the laboratory wash station is too low for normal cleaning after practical work.', 'normal', 'submitted', '2026-12-05 12:00:00'),
  (6, 6, 2, 6, 'Several classroom desks have loose legs', 'Four desks in Classroom 204 wobble when used and need repair before the next teaching block.', 'normal', 'submitted', '2026-12-06 08:40:00'),
  (7, 7, 7, 7, 'Restroom sink drain is leaking', 'Water is collecting below the sink in the Student Centre restroom and the floor becomes slippery.', 'high', 'submitted', '2026-12-07 09:30:00'),
  (8, 8, 7, 8, 'Waste bins near the dining hall are overflowing', 'The outdoor bins beside the dining hall have not been cleared and litter is spreading into the walkway.', 'normal', 'submitted', '2026-12-08 10:25:00'),
  (9, 9, 5, 9, 'Library printer jams on double-sided jobs', 'The shared library printer repeatedly jams when students print double-sided reading materials.', 'normal', 'submitted', '2026-12-09 13:05:00'),
  (10, 10, 8, 10, 'Loose ceiling panel above Lecture Hall A', 'A ceiling panel is hanging unevenly above the rear seating area and should be secured for safety.', 'high', 'submitted', '2026-12-10 14:15:00'),
  (11, 1, 8, 1, 'Projector image flickers during lectures', 'The image in Lecture Hall A flickers after the projector has been running for several minutes.', 'normal', 'submitted', '2026-12-11 08:20:00'),
  (12, 2, 9, 2, 'Laboratory desktop cannot connect to login screen', 'One workstation in the Network Laboratory stops at startup and cannot be used for the networking exercise.', 'high', 'submitted', '2026-12-11 09:35:00'),
  (13, 3, 1, 3, 'Lights trip the circuit in Lecture Hall 1', 'The lights at the rear of the hall go out when the side wall switches are used.', 'urgent', 'submitted', '2026-12-12 10:10:00'),
  (14, 4, 4, 4, 'Wi-Fi signal is weak in Computer Laboratory 1', 'Students at the back row lose the wireless connection while accessing online course materials.', 'normal', 'submitted', '2026-12-12 11:25:00'),
  (15, 5, 10, 5, 'Water pump pressure fluctuates at Kanifing', 'The water pump pressure changes throughout the day and supply to nearby facilities is inconsistent.', 'high', 'submitted', '2026-12-13 12:15:00'),
  (16, 6, 8, 6, 'Lecture Hall A chairs need tightening', 'Several chairs in the centre rows have loose fasteners and move when students sit down.', 'normal', 'submitted', '2026-12-13 13:00:00'),
  (17, 7, 7, 7, 'Restroom flush valve is not closing', 'The flush valve continues running after use and wastes water in the Student Centre restroom.', 'normal', 'submitted', '2026-12-14 08:55:00'),
  (18, 8, 5, 8, 'Waste collection point needs additional service', 'Waste is accumulating near the library loading area after the usual collection time.', 'normal', 'submitted', '2026-12-14 10:40:00'),
  (19, 9, 5, 9, 'Library printer tray does not feed paper', 'The main reading hall printer fails to feed paper from the lower tray during busy study periods.', 'normal', 'submitted', '2026-12-15 11:30:00'),
  (20, 10, 8, 10, 'Water staining around Lecture Hall A ceiling', 'A new water stain is visible beside the ceiling panel and requires inspection for a roof or pipe leak.', 'high', 'submitted', '2026-12-16 08:10:00');

-- 6. Assignments follow Issues and Users. The first ten are completed work on
-- issues that will be resolved below. Three cancelled assignments remain as
-- history for issues 11-13; each has a different, current active assignment.
-- The ten active_issue_id values are all distinct, satisfying the generated
-- unique key that prevents multiple active assignments for one issue.
-- Assignment INSERT triggers validate each recipient and creator role.
INSERT INTO assignments
  (assignment_id, issue_id, assigned_to_user_id, assigned_by_user_id,
   assigned_at, due_date, assignment_status, notes)
VALUES
  (1, 1, 21, 11, '2026-12-02 08:00:00', '2026-12-05 17:00:00', 'completed', 'Replaced the projector cable and tested the lecture laptop input.'),
  (2, 2, 22, 12, '2026-12-03 08:30:00', '2026-12-06 17:00:00', 'completed', 'Checked power supplies and reimaged the affected laboratory computers.'),
  (3, 3, 23, 13, '2026-12-04 08:15:00', '2026-12-07 17:00:00', 'completed', 'Isolated the damaged cable and replaced the protective cover.'),
  (4, 4, 24, 14, '2026-12-05 09:00:00', '2026-12-08 17:00:00', 'completed', 'Replaced a faulty patch lead and verified network access.'),
  (5, 5, 25, 15, '2026-12-06 08:00:00', '2026-12-09 17:00:00', 'completed', 'Cleared the wash station filter and confirmed normal pressure.'),
  (6, 6, 26, 16, '2026-12-07 08:30:00', '2026-12-10 17:00:00', 'completed', 'Tightened desk fasteners and checked each repaired desk.'),
  (7, 7, 27, 17, '2026-12-08 08:15:00', '2026-12-11 17:00:00', 'completed', 'Replaced the sink trap seal and dried the floor.'),
  (8, 8, 28, 18, '2026-12-09 08:00:00', '2026-12-12 17:00:00', 'completed', 'Cleared the bins and arranged an additional collection.'),
  (9, 9, 29, 19, '2026-12-10 09:00:00', '2026-12-13 17:00:00', 'completed', 'Cleaned the feed rollers and tested double-sided printing.'),
  (10, 10, 30, 20, '2026-12-11 08:30:00', '2026-12-14 17:00:00', 'completed', 'Secured the ceiling panel and completed a visual safety check.'),
  (11, 11, 21, 11, '2026-12-12 08:15:00', '2026-12-15 17:00:00', 'cancelled', 'Reassigned because the original technician was unavailable.'),
  (12, 12, 22, 12, '2026-12-12 09:00:00', '2026-12-15 17:00:00', 'cancelled', 'Reassigned after the initial workstation diagnosis required specialist support.'),
  (13, 13, 23, 13, '2026-12-13 08:00:00', '2026-12-16 17:00:00', 'cancelled', 'Reassigned to an electrician with the required equipment.'),
  (14, 11, 24, 11, '2026-12-13 10:00:00', '2026-12-19 17:00:00', 'assigned', 'Inspect the projector lamp and test the image after warm-up.'),
  (15, 12, 25, 12, '2026-12-13 10:15:00', '2026-12-19 17:00:00', 'assigned', 'Run hardware diagnostics and restore the laboratory workstation.'),
  (16, 13, 26, 13, '2026-12-14 08:30:00', '2026-12-20 17:00:00', 'assigned', 'Inspect the circuit and secure the affected lighting connection.'),
  (17, 14, 27, 14, '2026-12-14 09:00:00', '2026-12-20 17:00:00', 'assigned', 'Check access point placement and test signal strength in the back row.'),
  (18, 15, 28, 15, '2026-12-14 09:15:00', '2026-12-21 17:00:00', 'assigned', 'Inspect the pump and record pressure during a full operating cycle.'),
  (19, 16, 29, 16, '2026-12-14 10:00:00', '2026-12-21 17:00:00', 'assigned', 'Tighten chair fasteners and mark any chair needing replacement.'),
  (20, 17, 30, 17, '2026-12-15 08:00:00', '2026-12-21 17:00:00', 'assigned', 'Inspect and replace the restroom flush valve if required.'),
  (21, 18, 21, 18, '2026-12-15 09:00:00', '2026-12-22 17:00:00', 'assigned', 'Coordinate an additional collection at the library loading area.'),
  (22, 19, 22, 19, '2026-12-15 10:00:00', '2026-12-22 17:00:00', 'assigned', 'Inspect the printer paper tray and test the feed mechanism.'),
  (23, 20, 23, 20, '2026-12-16 08:30:00', '2026-12-23 17:00:00', 'assigned', 'Trace the water staining and inspect the ceiling space for a leak.');

-- Move each issue from its initial submitted status to its sample final status.
-- These are intentionally single-row UPDATE statements: the status-history
-- trigger consumes one actor ID and clears it after each changed row. The
-- resolved-at trigger fills resolved_at for the first ten issues.
SET @campusfix_changed_by_user_id = 11;
UPDATE issues SET status = 'resolved' WHERE issue_id = 1 AND status = 'submitted';
SET @campusfix_changed_by_user_id = 12;
UPDATE issues SET status = 'resolved' WHERE issue_id = 2 AND status = 'submitted';
SET @campusfix_changed_by_user_id = 13;
UPDATE issues SET status = 'resolved' WHERE issue_id = 3 AND status = 'submitted';
SET @campusfix_changed_by_user_id = 14;
UPDATE issues SET status = 'resolved' WHERE issue_id = 4 AND status = 'submitted';
SET @campusfix_changed_by_user_id = 15;
UPDATE issues SET status = 'resolved' WHERE issue_id = 5 AND status = 'submitted';
SET @campusfix_changed_by_user_id = 16;
UPDATE issues SET status = 'resolved' WHERE issue_id = 6 AND status = 'submitted';
SET @campusfix_changed_by_user_id = 17;
UPDATE issues SET status = 'resolved' WHERE issue_id = 7 AND status = 'submitted';
SET @campusfix_changed_by_user_id = 18;
UPDATE issues SET status = 'resolved' WHERE issue_id = 8 AND status = 'submitted';
SET @campusfix_changed_by_user_id = 19;
UPDATE issues SET status = 'resolved' WHERE issue_id = 9 AND status = 'submitted';
SET @campusfix_changed_by_user_id = 20;
UPDATE issues SET status = 'resolved' WHERE issue_id = 10 AND status = 'submitted';
SET @campusfix_changed_by_user_id = 11;
UPDATE issues SET status = 'in_progress' WHERE issue_id = 11 AND status = 'submitted';
SET @campusfix_changed_by_user_id = 12;
UPDATE issues SET status = 'in_progress' WHERE issue_id = 12 AND status = 'submitted';
SET @campusfix_changed_by_user_id = 13;
UPDATE issues SET status = 'in_progress' WHERE issue_id = 13 AND status = 'submitted';
SET @campusfix_changed_by_user_id = 14;
UPDATE issues SET status = 'in_progress' WHERE issue_id = 14 AND status = 'submitted';
SET @campusfix_changed_by_user_id = 15;
UPDATE issues SET status = 'in_progress' WHERE issue_id = 15 AND status = 'submitted';
SET @campusfix_changed_by_user_id = 16;
UPDATE issues SET status = 'in_progress' WHERE issue_id = 16 AND status = 'submitted';
SET @campusfix_changed_by_user_id = 17;
UPDATE issues SET status = 'in_progress' WHERE issue_id = 17 AND status = 'submitted';
SET @campusfix_changed_by_user_id = 18;
UPDATE issues SET status = 'in_progress' WHERE issue_id = 18 AND status = 'submitted';
SET @campusfix_changed_by_user_id = 19;
UPDATE issues SET status = 'in_progress' WHERE issue_id = 19 AND status = 'submitted';
SET @campusfix_changed_by_user_id = 20;
UPDATE issues SET status = 'in_progress' WHERE issue_id = 20 AND status = 'submitted';
SET @campusfix_changed_by_user_id = NULL;

-- 7. Comments follow Issues and Users. Each issue gets a reporter comment and
-- a second relevant update, for 40 comments total. Internal completion notes
-- are authored by maintenance staff; progress notes use current assignees.
INSERT INTO comments
  (comment_id, issue_id, user_id, comment_text, is_internal, created_at)
VALUES
  (1, 1, 1, 'The projector is needed for scheduled lectures this week.', FALSE, '2026-12-01 08:30:00'),
  (2, 2, 2, 'The restart occurred again during the morning programming lab.', FALSE, '2026-12-02 09:40:00'),
  (3, 3, 3, 'The exposed cable is beside the front wall socket.', FALSE, '2026-12-03 10:20:00'),
  (4, 4, 4, 'The network drop affects several computers in the room.', FALSE, '2026-12-04 11:30:00'),
  (5, 5, 5, 'The wash station is used after each laboratory practical.', FALSE, '2026-12-05 12:15:00'),
  (6, 6, 6, 'The loose desks are in the middle row of the classroom.', FALSE, '2026-12-06 08:55:00'),
  (7, 7, 7, 'Please place a warning sign while the floor is wet.', FALSE, '2026-12-07 09:45:00'),
  (8, 8, 8, 'The overflow is affecting the walkway beside the dining hall.', FALSE, '2026-12-08 10:40:00'),
  (9, 9, 9, 'The paper jams happen most often on double-sided print jobs.', FALSE, '2026-12-09 13:20:00'),
  (10, 10, 10, 'The panel is above the rear seats in Lecture Hall A.', FALSE, '2026-12-10 14:30:00'),
  (11, 11, 1, 'The flicker starts after the projector has warmed up.', FALSE, '2026-12-11 08:35:00'),
  (12, 12, 2, 'The workstation remains unavailable for the practical session.', FALSE, '2026-12-11 09:50:00'),
  (13, 13, 3, 'The rear lights still trip when the side switches are used.', FALSE, '2026-12-12 10:25:00'),
  (14, 14, 4, 'The weak signal is strongest at the back row.', FALSE, '2026-12-12 11:40:00'),
  (15, 15, 5, 'The pressure falls most noticeably during peak use.', FALSE, '2026-12-13 12:30:00'),
  (16, 16, 6, 'The loose chairs are in the centre seating rows.', FALSE, '2026-12-13 13:15:00'),
  (17, 17, 7, 'The flush continues running after the handle is released.', FALSE, '2026-12-14 09:10:00'),
  (18, 18, 8, 'The collection point is beside the library loading area.', FALSE, '2026-12-14 10:55:00'),
  (19, 19, 9, 'The lower tray does not feed paper reliably.', FALSE, '2026-12-15 11:45:00'),
  (20, 20, 10, 'The stain appeared after recent rain near the ceiling panel.', FALSE, '2026-12-16 08:25:00'),
  (21, 1, 21, 'Completion note: cable replaced and projector input tested.', TRUE, CURRENT_TIMESTAMP),
  (22, 2, 22, 'Completion note: diagnostics passed after repair and restart.', TRUE, CURRENT_TIMESTAMP),
  (23, 3, 23, 'Completion note: damaged cable isolated and cover secured.', TRUE, CURRENT_TIMESTAMP),
  (24, 4, 24, 'Completion note: patch lead replaced and connectivity verified.', TRUE, CURRENT_TIMESTAMP),
  (25, 5, 25, 'Completion note: filter cleared and water pressure checked.', TRUE, CURRENT_TIMESTAMP),
  (26, 6, 26, 'Completion note: desk legs tightened and checked for stability.', TRUE, CURRENT_TIMESTAMP),
  (27, 7, 27, 'Completion note: sink seal replaced and floor dried.', TRUE, CURRENT_TIMESTAMP),
  (28, 8, 28, 'Completion note: waste cleared and extra collection arranged.', TRUE, CURRENT_TIMESTAMP),
  (29, 9, 29, 'Completion note: rollers cleaned and print test passed.', TRUE, CURRENT_TIMESTAMP),
  (30, 10, 30, 'Completion note: ceiling panel secured and inspected.', TRUE, CURRENT_TIMESTAMP),
  (31, 11, 24, 'Progress note: checking the lamp and image after warm-up.', FALSE, CURRENT_TIMESTAMP),
  (32, 12, 25, 'Progress note: running hardware diagnostics on the workstation.', FALSE, CURRENT_TIMESTAMP),
  (33, 13, 26, 'Progress note: tracing the lighting circuit before repair.', FALSE, CURRENT_TIMESTAMP),
  (34, 14, 27, 'Progress note: measuring wireless signal strength in the room.', FALSE, CURRENT_TIMESTAMP),
  (35, 15, 28, 'Progress note: monitoring pump pressure through an operating cycle.', FALSE, CURRENT_TIMESTAMP),
  (36, 16, 29, 'Progress note: tightening chair fasteners row by row.', FALSE, CURRENT_TIMESTAMP),
  (37, 17, 30, 'Progress note: inspecting the flush valve for replacement.', FALSE, CURRENT_TIMESTAMP),
  (38, 18, 21, 'Progress note: coordinating an additional waste collection.', FALSE, CURRENT_TIMESTAMP),
  (39, 19, 22, 'Progress note: checking the lower tray feed mechanism.', FALSE, CURRENT_TIMESTAMP),
  (40, 20, 23, 'Progress note: inspecting the ceiling space for a water leak.', FALSE, CURRENT_TIMESTAMP);

-- 8. Status_History is populated by trg_issues_initial_status_history_ai
-- (20 initial events) and trg_issues_status_history_au (20 transitions above).
-- Do not INSERT into status_history here; doing so would duplicate trigger rows.

-- 9. Feedback follows the resolved issues. issue_id and user_id match each
-- issue's original reporter; uq_feedback_issue, the composite FK, the direct
-- user FK, and chk_feedback_rating enforce the remaining feedback rules.
INSERT INTO feedback
  (feedback_id, issue_id, user_id, rating, feedback_comment, submitted_at)
VALUES
  (1, 1, 1, 5, 'The projector was restored before the next lecture.', CURRENT_TIMESTAMP),
  (2, 2, 2, 4, 'The laboratory computers are stable again.', CURRENT_TIMESTAMP),
  (3, 3, 3, 5, 'The exposed wiring was secured promptly.', CURRENT_TIMESTAMP),
  (4, 4, 4, 4, 'The network connection is working during class.', CURRENT_TIMESTAMP),
  (5, 5, 5, 4, 'Water pressure at the wash station has returned.', CURRENT_TIMESTAMP),
  (6, 6, 6, 4, 'The repaired desks are stable for classroom use.', CURRENT_TIMESTAMP),
  (7, 7, 7, 5, 'The leak was fixed and the floor is dry.', CURRENT_TIMESTAMP),
  (8, 8, 8, 4, 'The waste was cleared and collection improved.', CURRENT_TIMESTAMP),
  (9, 9, 9, 4, 'The printer completed a double-sided test successfully.', CURRENT_TIMESTAMP),
  (10, 10, 10, 5, 'The ceiling panel was secured and checked.', CURRENT_TIMESTAMP);

COMMIT;

-- Verification: expected counts are Departments 10, Users 30, Locations 10,
-- Categories 10, Issues 20, Assignments 23, Comments 40, Status_History 40,
-- and Feedback 10. Status_History rows are trigger-generated.
SELECT 'departments' AS table_name, COUNT(*) AS record_count FROM departments
UNION ALL SELECT 'users', COUNT(*) FROM users
UNION ALL SELECT 'locations', COUNT(*) FROM locations
UNION ALL SELECT 'categories', COUNT(*) FROM categories
UNION ALL SELECT 'issues', COUNT(*) FROM issues
UNION ALL SELECT 'assignments', COUNT(*) FROM assignments
UNION ALL SELECT 'comments', COUNT(*) FROM comments
UNION ALL SELECT 'status_history', COUNT(*) FROM status_history
UNION ALL SELECT 'feedback', COUNT(*) FROM feedback;

-- Leave no actor context set for a later operation on the same connection.
SET @campusfix_changed_by_user_id = NULL;


-- =====================================================================
-- BEGIN CRUD DEMONSTRATIONS: 04_crud_operations.sql
-- =====================================================================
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


-- =====================================================================
-- BEGIN READ-ONLY QUERY COLLECTION: 05_sql_queries.sql
-- =====================================================================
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


-- =====================================================================
-- BEGIN INDEX REVIEW AND INDEX CREATION: 06_indexing.sql
-- =====================================================================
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


-- =====================================================================
-- BEGIN COMMIT AND ROLLBACK DEMONSTRATIONS: 07_transactions.sql
-- =====================================================================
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


