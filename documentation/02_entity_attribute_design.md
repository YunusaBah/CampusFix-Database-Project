# CampusFix Entity and Attribute Design

## 1. Departments

**Purpose:** Stores university department information.

| Attribute | Data Type | Constraints |
|---|---|---|
| department_id | INT UNSIGNED | PRIMARY KEY, AUTO_INCREMENT |
| department_name | VARCHAR(100) | NOT NULL, UNIQUE |
| department_code | VARCHAR(20) | NOT NULL, UNIQUE |
| description | VARCHAR(255) | NULL |
| created_at | TIMESTAMP | DEFAULT CURRENT_TIMESTAMP |

## 2. Users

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

## 3. Relationship

Departments and Users have a one-to-many relationship.

- One department can have multiple users.
- Each user belongs to one department.
- Users.department_id references Departments.department_id.

## 4. Referential Integrity

The relationship will use:

- ON UPDATE CASCADE
- ON DELETE RESTRICT

This prevents departments with associated users from being deleted accidentally.

## 5. Normalization

The design separates department information from user information to reduce duplication and improve data consistency. The proposed structures support the principles of First, Second and Third Normal Forms.