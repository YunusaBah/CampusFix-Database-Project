# CAMPUSFIX
## Complete Entity and Attribute Design

### 1. Departments

**Purpose:** Stores university department information.

| Attribute | Data Type | Constraints |
|---|---|---|
| department_id | INT UNSIGNED | PRIMARY KEY, AUTO_INCREMENT |
| department_name | VARCHAR(100) | NOT NULL, UNIQUE |
| department_code | VARCHAR(20) | NOT NULL, UNIQUE |
| description | VARCHAR(255) | NULL |
| created_at | TIMESTAMP | DEFAULT CURRENT_TIMESTAMP |

### 2. Users

**Purpose:** Stores students, lecturers and maintenance personnel.

| Attribute | Data Type | Constraints |
|---|---|---|
| user_id | INT UNSIGNED | PRIMARY KEY, AUTO_INCREMENT |
| department_id | INT UNSIGNED | NOT NULL, FOREIGN KEY |
| first_name | VARCHAR(50) | NOT NULL |
| last_name | VARCHAR(50) | NOT NULL |
| email | VARCHAR(120) | NOT NULL, UNIQUE |
| phone | VARCHAR(20) | NULL |
| role | ENUM('student', 'lecturer', 'maintenance_staff') | NOT NULL |
| is_active | BOOLEAN | NOT NULL, DEFAULT TRUE |
| created_at | TIMESTAMP | DEFAULT CURRENT_TIMESTAMP |

### 3. Locations

**Purpose:** Stores university locations where problems can occur.

| Attribute | Data Type | Constraints |
|---|---|---|
| location_id | INT UNSIGNED | PRIMARY KEY, AUTO_INCREMENT |
| location_name | VARCHAR(120) | NOT NULL |
| campus_name | VARCHAR(100) | NOT NULL |
| building_name | VARCHAR(100) | NOT NULL |
| room_number | VARCHAR(30) | NULL |
| location_type | ENUM('classroom', 'laboratory', 'office', 'library', 'restroom', 'lecture_hall', 'outdoor', 'other') | NOT NULL |
| description | VARCHAR(255) | NULL |
| created_at | TIMESTAMP | DEFAULT CURRENT_TIMESTAMP |

**Unique constraint:** UNIQUE(campus_name, building_name, location_name).

### 4. Categories

**Purpose:** Stores categories used to classify reported issues.

| Attribute | Data Type | Constraints |
|---|---|---|
| category_id | INT UNSIGNED | PRIMARY KEY, AUTO_INCREMENT |
| category_name | VARCHAR(100) | NOT NULL, UNIQUE |
| category_code | VARCHAR(20) | NOT NULL, UNIQUE |
| description | VARCHAR(255) | NULL |
| is_active | BOOLEAN | NOT NULL, DEFAULT TRUE |
| created_at | TIMESTAMP | DEFAULT CURRENT_TIMESTAMP |

### 5. Issues

**Purpose:** Stores problems reported by students and university staff.

| Attribute | Data Type | Constraints |
|---|---|---|
| issue_id | INT UNSIGNED | PRIMARY KEY, AUTO_INCREMENT |
| reporter_user_id | INT UNSIGNED | NOT NULL, FOREIGN KEY |
| location_id | INT UNSIGNED | NOT NULL, FOREIGN KEY |
| category_id | INT UNSIGNED | NOT NULL, FOREIGN KEY |
| title | VARCHAR(150) | NOT NULL |
| description | TEXT | NOT NULL |
| priority | ENUM('low', 'normal', 'high', 'urgent') | NOT NULL, DEFAULT 'normal' |
| status | ENUM('submitted', 'acknowledged', 'in_progress', 'on_hold', 'resolved', 'closed', 'rejected') | NOT NULL, DEFAULT 'submitted' |
| reported_at | TIMESTAMP | DEFAULT CURRENT_TIMESTAMP |
| updated_at | TIMESTAMP | DEFAULT CURRENT_TIMESTAMP, ON UPDATE CURRENT_TIMESTAMP |
| resolved_at | DATETIME | NULL |

### 6. Assignments

**Purpose:** Records personnel assigned to reported issues and preserves assignment history.

| Attribute | Data Type | Constraints |
|---|---|---|
| assignment_id | INT UNSIGNED | PRIMARY KEY, AUTO_INCREMENT |
| issue_id | INT UNSIGNED | NOT NULL, FOREIGN KEY |
| assigned_to_user_id | INT UNSIGNED | NOT NULL, FOREIGN KEY |
| assigned_by_user_id | INT UNSIGNED | NOT NULL, FOREIGN KEY |
| assigned_at | TIMESTAMP | DEFAULT CURRENT_TIMESTAMP |
| due_date | DATETIME | NULL |
| assignment_status | ENUM('assigned', 'accepted', 'completed', 'cancelled') | NOT NULL, DEFAULT 'assigned' |
| notes | VARCHAR(255) | NULL |

### 7. Comments

**Purpose:** Stores communication associated with reported issues.

| Attribute | Data Type | Constraints |
|---|---|---|
| comment_id | INT UNSIGNED | PRIMARY KEY, AUTO_INCREMENT |
| issue_id | INT UNSIGNED | NOT NULL, FOREIGN KEY |
| user_id | INT UNSIGNED | NOT NULL, FOREIGN KEY |
| comment_text | TEXT | NOT NULL |
| is_internal | BOOLEAN | NOT NULL, DEFAULT FALSE |
| created_at | TIMESTAMP | DEFAULT CURRENT_TIMESTAMP |

### 8. Status_History

**Purpose:** Maintains historical records of issue status changes.

| Attribute | Data Type | Constraints |
|---|---|---|
| history_id | INT UNSIGNED | PRIMARY KEY, AUTO_INCREMENT |
| issue_id | INT UNSIGNED | NOT NULL, FOREIGN KEY |
| changed_by_user_id | INT UNSIGNED | NOT NULL, FOREIGN KEY |
| previous_status | ENUM('submitted', 'acknowledged', 'in_progress', 'on_hold', 'resolved', 'closed', 'rejected') | NULL |
| new_status | ENUM('submitted', 'acknowledged', 'in_progress', 'on_hold', 'resolved', 'closed', 'rejected') | NOT NULL |
| change_note | VARCHAR(255) | NULL |
| changed_at | TIMESTAMP | DEFAULT CURRENT_TIMESTAMP |

### 9. Feedback

**Purpose:** Stores feedback submitted after issues have been resolved.

| Attribute | Data Type | Constraints |
|---|---|---|
| feedback_id | INT UNSIGNED | PRIMARY KEY, AUTO_INCREMENT |
| issue_id | INT UNSIGNED | NOT NULL, UNIQUE, FOREIGN KEY |
| user_id | INT UNSIGNED | NOT NULL, FOREIGN KEY |
| rating | TINYINT UNSIGNED | NOT NULL, CHECK (rating BETWEEN 1 AND 5) |
| feedback_comment | TEXT | NULL |
| submitted_at | TIMESTAMP | DEFAULT CURRENT_TIMESTAMP |

---

## 10. Database Relationships

| Parent Entity | Child Entity | Relationship |
|---|---|---|
| Departments | Users | One-to-Many |
| Users | Issues | One-to-Many |
| Locations | Issues | One-to-Many |
| Categories | Issues | One-to-Many |
| Issues | Assignments | One-to-Many |
| Users | Assignments | One-to-Many |
| Issues | Comments | One-to-Many |
| Users | Comments | One-to-Many |
| Issues | Status_History | One-to-Many |
| Users | Status_History | One-to-Many |
| Issues | Feedback | One-to-Zero-or-One |
| Users | Feedback | One-to-Many |

## 11. Referential Integrity

Foreign keys will be used to maintain relationships between entities.

For most relationships, the proposed deletion rule is ON DELETE RESTRICT, preventing referenced records from being deleted accidentally.

ON UPDATE CASCADE will be used where appropriate.

Historical records such as assignments, comments, status changes and feedback should be preserved.

## 12. Normalization

The database design aims to satisfy Third Normal Form (3NF).

**First Normal Form (1NF):**
- Each attribute contains atomic values.
- Each table has a primary key.
- Repeating groups are avoided.

**Second Normal Form (2NF):**
- Each table has a primary key.
- Non-key attributes depend on the complete primary key.

**Third Normal Form (3NF):**
- Non-key attributes depend on their table's primary key.
- Department, category and location information are stored separately.
- Related information is referenced through foreign keys rather than duplicated.

## 13. Design Considerations

1. User roles are stored in a controlled ENUM field.
2. Issue priorities and statuses use controlled values.
3. Categories are stored separately to allow future changes.
4. Locations use a composite unique constraint.
5. Assignments preserve reassignment history.
6. Status_History preserves issue progress.
7. Feedback allows one submission per issue.
8. Foreign keys protect referential integrity.
9. CHECK constraints enforce valid feedback ratings.
10. Business rules involving user roles and issue status transitions will be validated during implementation.
