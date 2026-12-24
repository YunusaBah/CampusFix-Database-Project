# THE UNIVERSITY OF THE GAMBIA
## SCHOOL OF INFORMATION AND COMMUNICATION TECHNOLOGY
### DEPARTMENT OF COMPUTER SCIENCE

## DATABASE SYSTEMS II
### FINAL SEMESTER PROJECT REPORT

# CAMPUSFIX
## University Issue Reporting and Resolution Management System

| Submitted by | Student 1: Yunusa Bah — 22423255; Student 2: Wisdom Uchenna Awoke — 22326034 |
|---|---|
| Course | Database Systems II |
| Course code | [Insert confirmed course code, if applicable] |
| Lecturer | [Insert lecturer name only if required and confirmed] |
| Submission date | 27 December 2026 |
| Academic year | 2026 |

Submitted in partial fulfilment of the requirements for Database Systems II at The University of The Gambia.

## Declaration

We declare that this report describes the CampusFix database project developed for Database Systems II at The University of The Gambia. The student contribution descriptions are a proposed division and must be confirmed by both students before submission. Project evidence and test results are identified according to what was actually inspected or executed.

| Student | Signature | Date |
|---|---|---|
| Yunusa Bah | ______________________________ | ______________ |
| Wisdom Uchenna Awoke | ______________________________ | ______________ |

## Acknowledgement

We acknowledge The University of The Gambia and the Department of Computer Science for the academic setting in which this Database Systems II project was completed. We also acknowledge the collaboration of both project members in planning, implementation, review and documentation.

## Table of Contents

1. Introduction
2. Project Objectives
3. Problem Statement
4. Project Scope and Requirements
5. Tools and Technologies
6. Database Design
7. Entity Relationship Diagram (ERD)
8. Database Tables and Attributes
9. Database Normalization
10. Constraints and Data Integrity
11. Database Implementation
12. Sample Data
13. SQL Operations and Queries
14. CRUD Operations
15. JOIN Queries
16. Aggregate Queries, Sorting and Subqueries
17. Indexing
18. Transaction Management
19. Dashboard and Data Visualization
20. Testing and Validation
21. Team Roles & Contributions
22. Challenges Encountered
23. Lessons Learned
24. Recommendations
25. Conclusion
26. References
27. Appendices

## 1. Introduction

Campus facilities need a dependable way to record maintenance problems, identify their locations, assign work and retain the outcome. CampusFix is a Database Systems II project that models that process in MySQL. It stores departments, user profiles and roles, campus locations, issue categories, maintenance issues, assignments, comments, status history and feedback. A static dashboard displays a snapshot exported from the database.

The database contains nine interconnected InnoDB tables and enforces referential integrity through keys, constraints and triggers. The project demonstrates schema design, CRUD operations, reporting queries, indexing and transactions. Its static dashboard is a reporting interface; it is not an authenticated application connected continuously to MySQL.

## 2. Project Objectives

### 2.1 General objective

Design and implement a normalized relational database for reporting, assigning, monitoring and documenting university maintenance issues.

### 2.2 Specific objectives

- Model the maintenance workflow in an editable ERD and relational schema.
- Implement nine related tables with appropriate data types, primary keys and foreign keys.
- Apply uniqueness, nullability, check and business-rule constraints.
- Add representative records and verify relationships.
- Demonstrate INSERT, SELECT, UPDATE and DELETE with controlled test data.
- Execute JOIN, aggregate, ordering and nested-query examples.
- Add a relevant index and inspect query plans without overstating performance.
- Demonstrate COMMIT and ROLLBACK in a disposable database.
- Present exported MySQL data through a static dashboard with charts and a summary table.

## 3. Problem Statement

When maintenance reports are scattered across informal channels, staff may have difficulty identifying the responsible team, locating the problem, checking current progress or reviewing prior work. The lack of structured history can also make recurring issue categories harder to identify. CampusFix provides a relational structure for recording those details and querying their relationships. The project demonstrates the database foundation; it does not claim to provide a deployed user-facing workflow or authentication service.

## 4. Project Scope and Requirements

### 4.1 Scope

The scope covers departments, user roles, campus locations, categories, reported issues, assignment history, comments, status history, feedback and read-only dashboard summaries. It includes a MySQL schema, sample data, SQL demonstrations and supporting documentation.

The schema stores role and contact data but does not implement registration screens, login, password storage, application-level access control, notifications or a live API. Features below describe the database model and SQL-enforced capabilities rather than an implemented web application.

### 4.2 User roles and supported responsibilities

- **Student:** represented by the `student` role and can be an issue reporter. Feedback is linked to the original reporter and can be inserted only after the issue is resolved. Comments are stored with their author and issue; the schema does not enforce a student-only comment rule.
- **Admin:** represented by the `admin` role. Assignment triggers require an admin as the assignment creator. The project does not implement a separate application screen for user, department, category or location administration.
- **Maintenance staff:** represented by `maintenance_staff`. Assignment triggers require this role for the recipient. Assignments and issue status provide records for work allocation and progress; application workflows for receiving or updating tasks are outside this database deliverable.

The legacy `lecturer` role appears only in `database/08_migrate_lecturer_to_admin.sql` and its README explanation. It is not an active role in the final schema.

### 4.3 Functional and quality requirements

The database stores users, departments, locations and categories; records issues and assignment history; associates comments and status events with users; and permits one feedback record per resolved issue from its reporter. Foreign keys and triggers protect relationships and key rules. The static dashboard reads an exported JSON snapshot. The design aims for data consistency, low duplication, maintainability and reliable transactional changes.

## 5. Tools and Technologies

| Technology | Use in this project |
|---|---|
| MySQL 9.6 | Relational database, constraints, triggers and transactions |
| phpMyAdmin | Required coursework database environment; student evidence screenshots remain to be inserted |
| SQL | Schema, seed data, CRUD, reporting, indexing and transaction demonstrations |
| draw.io | Editable entity relationship diagrams and image exports |
| HTML and CSS | Static dashboard presentation |
| JavaScript and Chart.js | Dashboard rendering and interactive charts |
| PowerShell and JSON | Read-only database snapshot export |
| Microsoft Edge | PDF generation from the editable report source |

## 6. Database Design

The database is named `campusfix_db`. It contains nine InnoDB tables. Each table has a primary key. Thirteen foreign-key constraints connect the entities and protect referenced records with restrictive update/delete behavior. Exact live record counts and the schema inventory are in `DATABASE_VERIFICATION_RESULTS.md`.

| No. | Table | Purpose |
|---:|---|---|
| 1 | `departments` | Department names, codes and descriptions |
| 2 | `users` | Student, admin and maintenance-staff records |
| 3 | `locations` | Campus, building, room and location type |
| 4 | `categories` | Maintenance issue categories |
| 5 | `issues` | Reporter, category, location, description, priority, status and dates |
| 6 | `assignments` | Issue assignment history, recipient, creator and status |
| 7 | `comments` | User-authored comments on issues |
| 8 | `status_history` | Previous/new issue status, actor and event time |
| 9 | `feedback` | Reporter rating and comment for a resolved issue |

### 6.1 Key attributes and relationships

`users.department_id` references `departments.department_id`. Issues reference a reporter in `users`, a location and a category. Assignments reference an issue and two user rows: `assigned_to_user_id` must identify maintenance staff and `assigned_by_user_id` must identify an admin. Comments and status history reference both their issue and the responsible user. Feedback references the issue and its original reporter using a composite issue/reporter relationship and also references `users` directly.

One department can have many users; one user can report many issues; and one location/category can be used by many issues. Issues can have multiple assignment, comment and status-history rows. Each issue has zero or one feedback record; a user can give feedback only for an issue they reported. There are 13 foreign keys in the live schema.

## 7. Entity Relationship Diagram (ERD)

The ERD shows the nine entities, their keys and the relationship cardinalities. Both current editable sources, `erd/CampusFix ERD.drawio` and `erd/campusfix_erd.drawio`, represent the three-role enum and the admin/maintenance assignment rules. PNG and SVG exports were regenerated from the editable source.

<figure class="evidence-placeholder"><strong>Figure 1 — Database structure and table list</strong><span>Insert a genuine phpMyAdmin view showing `campusfix_db` and its nine tables.</span></figure>

### 7.1 Main relationships

- A department has zero or many users; each user belongs to one department.
- A user can report many issues; each issue has one reporter.
- A location and category can each be associated with many issues; each issue references one of each.
- An issue can have assignment history. Each assignment references one issue, one maintenance recipient and one admin creator.
- An issue and a user can each be associated with multiple comments and status-history events.
- An issue has zero or one feedback row. Feedback belongs to that issue's original reporter.

## 8. Database Tables and Attributes

### 8.1 Departments

Primary key: `department_id`. `department_name` and `department_code` are required and unique. A department can group multiple user rows.

### 8.2 Users

Primary key: `user_id`; foreign key: `department_id`. Names, email and role are required. Email is unique. The role enum is exactly `student`, `admin`, or `maintenance_staff`; `phone` is nullable and `is_active` supports deactivation.

### 8.3 Locations

Primary key: `location_id`. Campus, building and location name are required. A unique constraint covers the campus/building/location identity; room number and description can be null. `location_type` is a controlled enum.

### 8.4 Categories

Primary key: `category_id`. Category name and code are required and unique. Description is optional; the active flag controls whether a category is in use.

### 8.5 Issues

Primary key: `issue_id`; foreign keys: `reporter_user_id`, `location_id` and `category_id`. Title, description, priority and status are required. `resolved_at` is nullable and populated by triggers when appropriate.

### 8.6 Assignments

Primary key: `assignment_id`; foreign keys: `issue_id`, `assigned_to_user_id` and `assigned_by_user_id`. The recipient and creator both reference `users`. Role-validation triggers enforce maintenance staff as recipient and admin as creator. A generated unique active-issue key prevents more than one assigned/accepted assignment per issue while preserving completed/cancelled history.

### 8.7 Comments

Primary key: `comment_id`; foreign keys: `issue_id` and `user_id`. Comment text and internal/public flag are stored with creation time.

### 8.8 Status history

Primary key: `history_id`; foreign keys: `issue_id` and `changed_by_user_id`. The trigger mechanism writes initial status and subsequent transitions, including actor and time.

### 8.9 Feedback

Primary key: `feedback_id`; foreign keys: `issue_id` and `user_id`, including the composite issue/reporter foreign key. `UNIQUE(issue_id)` limits an issue to one feedback row. A check constraint limits rating to 1–5; triggers require a resolved issue.

## 9. Database Normalization

The schema separates departments, users, locations and categories so their descriptive details are maintained once. Issues reference those entities by keys instead of repeating their names. Assignments, comments and status events are separate child tables because each issue can have multiple related records. Feedback is separate and constrained to one row per issue. This removes repeating groups and reduces update anomalies. Each entity has a single-column primary key and its non-key attributes describe that record, supporting the intended Third Normal Form design.

## 10. Constraints and Data Integrity

- Primary keys uniquely identify rows. Foreign keys maintain valid references across all nine tables.
- `NOT NULL` protects required identity, relationship and status fields. Nullable fields represent optional details such as phone, room number, due date, feedback comment and resolution time.
- Unique constraints protect user email, department and category names/codes, location identity, one active assignment per issue and one feedback row per issue.
- `chk_feedback_rating` limits rating to 1 through 5.
- Two assignment triggers validate creator and recipient roles on insert and update. Other triggers preserve terminal assignment history, protect users with assignment history from incompatible role changes, block user deletion, enforce resolved-issue feedback, set resolution timestamps and record issue status history.
- All 13 foreign keys use restrictive update/delete rules to protect related and historical rows.

The live audit found the final three-value role enum, 11 triggers, zero invalid assignment creators/recipients and zero orphaned assignment references. See `documentation/DATABASE_VERIFICATION_RESULTS.md` for exact results.

## 11. Database Implementation

Fresh installation uses `database/01_create_database.sql`, `02_create_tables.sql` and `03_insert_sample_data.sql`, or the generated `database/campusfix_complete.sql`. The latter was built from seven ordered components; migration 08 remains separate. The complete file, CRUD examples, 18-query collection, index example and transaction script were executed in the disposable schema `campusfix_transaction_test_codex`. No setup or demonstration write was run against the populated `campusfix_db` during this audit.

## 12. Sample Data

The initial sample script defines 10 departments, 30 users, 10 locations, 10 categories, 20 issues, 23 assignments, 40 comments, 40 status-history rows and 10 feedback records (193 rows total). The current populated database was audited read-only and now contains 41 status-history rows; the extra existing row is not attributed to the disposable tests.

| Table | Exact live rows | Requirement | Result |
|---|---:|---:|---|
| departments | 10 | >= 10 | PASS |
| users | 30 | >= 10 | PASS |
| locations | 10 | >= 10 | PASS |
| categories | 10 | >= 10 | PASS |
| issues | 20 | >= 10 | PASS |
| assignments | 23 | >= 10 | PASS |
| comments | 40 | >= 10 | PASS |
| status_history | 41 | >= 10 | PASS |
| feedback | 10 | >= 10 | PASS |

<figure class="evidence-placeholder"><strong>Figure 2 — CampusFix entity relationship diagram</strong><span>Insert the final high-resolution ERD export. Keep all nine tables, field labels and relationship endpoints legible.</span></figure>
<figure class="evidence-placeholder"><strong>Figure 3 — Table structures</strong><span>Insert genuine table structure views showing column names, types, primary keys and foreign keys.</span></figure>
<figure class="evidence-placeholder"><strong>Figure 4 — Representative sample records</strong><span>Insert genuine table browse results with representative rows and no exposed credentials.</span></figure>

## 13. SQL Operations and Queries

The SQL scripts use the live schema's exact names and types. `04_crud_operations.sql` demonstrates controlled writes. `05_sql_queries.sql` contains 18 read-only queries, including multiple joins, aggregates, an ordering/limit example and nested selects. All were executed in the disposable test database.

## 14. CRUD Operations

### 14.1 CREATE

The script inserts a temporary issue using existing valid parent keys, then inserts a related assignment with a maintenance-staff recipient and admin creator. The operation runs inside a transaction and is rolled back after the read/update examples.

```sql
INSERT INTO issues
  (reporter_user_id, location_id, category_id, title, description, priority, status)
VALUES (1, 1, 1, 'Temporary projector check', 'CRUD demonstration row.', 'normal', 'submitted');
```

<figure class="evidence-placeholder"><strong>Figure 5 — CREATE operation</strong><span>Insert genuine SQL output showing the temporary issue INSERT and generated key.</span></figure>

### 14.2 READ

The read example joins the issue to its reporter, location, category and assignment parties. It demonstrates the two user relationships on `assignments` without treating them as separate user tables.

```sql
SELECT i.issue_id, i.title, i.status,
       CONCAT(u.first_name, ' ', u.last_name) AS reporter,
       l.location_name, c.category_name
FROM issues AS i
JOIN users AS u ON u.user_id = i.reporter_user_id
JOIN locations AS l ON l.location_id = i.location_id
JOIN categories AS c ON c.category_id = i.category_id
WHERE i.issue_id = @crud_issue_id;
```

<figure class="evidence-placeholder"><strong>Figure 6 — READ operation</strong><span>Insert genuine SELECT output for the created issue and related entities.</span></figure>

### 14.3 UPDATE

The script changes priority and then status. It sets `@campusfix_changed_by_user_id` before the status update so the trigger can record the actor and transition.

```sql
UPDATE issues SET priority = 'high' WHERE issue_id = @crud_issue_id;
SET @campusfix_changed_by_user_id = 11;
UPDATE issues
SET status = 'acknowledged'
WHERE issue_id = @crud_issue_id AND status = 'submitted';
```

<figure class="evidence-placeholder"><strong>Figure 7 — UPDATE operation</strong><span>Insert genuine before/after output and the associated status-history event.</span></figure>

### 14.4 DELETE

The delete demonstration creates a unique disposable location with no references and deletes that exact row. It does not delete seeded rows or users. User deletion is blocked by a trigger; deactivation is the supported database path.

```sql
DELETE FROM locations WHERE location_id = @crud_location_id;
```

<figure class="evidence-placeholder"><strong>Figure 8 — DELETE operation</strong><span>Insert genuine output showing the disposable location count is zero after deletion.</span></figure>

## 15. JOIN Queries

### 15.1 Issue, reporter, location and category

This query joins four real tables to display issue context.

```sql
SELECT i.issue_id, i.title, CONCAT(u.first_name, ' ', u.last_name) AS reporter,
       l.campus_name, l.building_name, l.location_name, c.category_name
FROM issues AS i
JOIN users AS u ON u.user_id = i.reporter_user_id
JOIN locations AS l ON l.location_id = i.location_id
JOIN categories AS c ON c.category_id = i.category_id;
```

### 15.2 Assignment creator and recipient

```sql
SELECT a.assignment_id, i.title, a.assignment_status,
       CONCAT(assignee.first_name, ' ', assignee.last_name) AS maintenance_staff,
       CONCAT(assigner.first_name, ' ', assigner.last_name) AS created_by
FROM assignments AS a
JOIN issues AS i ON i.issue_id = a.issue_id
JOIN users AS assignee ON assignee.user_id = a.assigned_to_user_id
JOIN users AS assigner ON assigner.user_id = a.assigned_by_user_id;
```

### 15.3 Status history with actor

```sql
SELECT h.issue_id, i.title, h.previous_status, h.new_status,
       CONCAT(u.first_name, ' ', u.last_name) AS changed_by, h.changed_at
FROM status_history AS h
JOIN issues AS i ON i.issue_id = h.issue_id
JOIN users AS u ON u.user_id = h.changed_by_user_id;
```

<figure class="evidence-placeholder"><strong>Figure 9 — JOIN query results</strong><span>Insert genuine results for the issue-context and assignment-party joins.</span></figure>

## 16. Aggregate Queries, Sorting and Subqueries

### 16.1 Aggregate examples

Issue counts by status and category use `COUNT` and `GROUP BY`. The category version uses a `LEFT JOIN` so categories with zero issues remain visible.

```sql
SELECT status, COUNT(*) AS issue_count
FROM issues
GROUP BY status
ORDER BY issue_count DESC, status;
```

```sql
SELECT c.category_name, COUNT(i.issue_id) AS issue_count
FROM categories AS c
LEFT JOIN issues AS i ON i.category_id = c.category_id
GROUP BY c.category_id, c.category_name
ORDER BY issue_count DESC, c.category_name;
```

<figure class="evidence-placeholder"><strong>Figure 10 — Aggregate query results</strong><span>Insert genuine status and category aggregate outputs.</span></figure>

### 16.2 ORDER BY and LIMIT

```sql
SELECT issue_id, title, priority, status, reported_at
FROM issues
ORDER BY reported_at DESC
LIMIT 10;
```

### 16.3 Nested SELECT

The query compares each reporter's issue count to the average per-user count. The derived table includes users with no reports, so the average is not restricted to active reporters.

```sql
SELECT u.user_id, COUNT(i.issue_id) AS reported_issues
FROM users AS u
JOIN issues AS i ON i.reporter_user_id = u.user_id
GROUP BY u.user_id
HAVING COUNT(i.issue_id) > (
  SELECT AVG(issue_count)
  FROM (
    SELECT COUNT(i2.issue_id) AS issue_count
    FROM users AS u2
    LEFT JOIN issues AS i2 ON i2.reporter_user_id = u2.user_id
    GROUP BY u2.user_id
  ) AS reporter_totals
);
```

<figure class="evidence-placeholder"><strong>Figure 11 — Nested SELECT result</strong><span>Insert genuine execution output for the reporter-average subquery.</span></figure>

## 17. Indexing

The schema already indexes commonly joined foreign keys and status/date patterns. `database/06_indexing.sql` adds `idx_issues_reported_at` on `issues(reported_at)` for the global newest-issue feed and date-ordered reads. The baseline plan scanned and sorted the small table. After index creation MySQL retained that plan for its estimated cost; a `FORCE INDEX` plan demonstrated a reverse index scan. This proves the index can serve the ordering but does not prove a measured latency improvement. The index costs storage and adds write maintenance, so larger workloads should be benchmarked.

<figure class="evidence-placeholder"><strong>Figure 12 — Index inspection</strong><span>Insert genuine output showing `idx_issues_reported_at` in the index list.</span></figure>
<figure class="evidence-placeholder"><strong>Figure 13 — EXPLAIN comparison</strong><span>Insert genuine baseline and after-index plans, including the forced plan if captured.</span></figure>

## 18. Transaction Management

Both transaction examples were run in the disposable schema `campusfix_transaction_test_codex`, not against populated `campusfix_db`.

### 18.1 COMMIT

Issue 11 changed from `in_progress` to `resolved`, and assignment 14 changed from `assigned` to `completed` in one transaction. After `COMMIT`, both persisted and the trigger populated `resolved_at` and recorded the status event.

<figure class="evidence-placeholder"><strong>Figure 14 — COMMIT demonstration</strong><span>Insert genuine disposable-database output showing the committed issue, assignment and status-history event.</span></figure>

### 18.2 ROLLBACK

The test attempted to change issue 12 to `acknowledged`/`urgent` and assignment 15 to `accepted`. After `ROLLBACK`, issue 12 remained `in_progress`/`high`, assignment 15 remained `assigned`, and its history count remained two.

<figure class="evidence-placeholder"><strong>Figure 15 — ROLLBACK demonstration</strong><span>Insert genuine disposable-database before/after output showing the original values and history count.</span></figure>

### 18.3 ACID properties

- **Atomicity:** issue, assignment and trigger-written history changes commit or roll back together.
- **Consistency:** keys, checks and triggers preserve defined rules.
- **Isolation:** uncommitted work remains within the transaction context.
- **Durability:** committed changes persist in the database.

## 19. Dashboard and Data Visualization

The dashboard uses `dashboard/export_dashboard_data.ps1` to run read-only queries against MySQL and write `dashboard/data/dashboard_data.json`. It does not create metrics in the browser or write back to the database. The current snapshot contains 20 issues, 11 resolved, zero pending, nine in progress, 30 users, 23 assignments and average feedback 4.40. It also exports role counts: 10 students, 10 admins and 10 maintenance staff.

Two charts show issue status and issue category. The summary table lists up to ten recent issues with reporter, category, location, priority, status and date. These views use the exported database snapshot. A new export is required after data changes.

<figure class="evidence-placeholder"><strong>Figure 16 — Dashboard key metrics and users by role</strong><span>Insert a genuine desktop dashboard capture showing database-backed metrics and the student/admin/maintenance-staff counts.</span></figure>
<figure class="evidence-placeholder"><strong>Figure 17 — Dashboard charts</strong><span>Insert genuine captures of both Chart.js visualizations: issue status and issue category.</span></figure>
<figure class="evidence-placeholder"><strong>Figure 18 — Recent issues summary table</strong><span>Insert a genuine capture showing recent issue fields, priorities and statuses.</span></figure>
<figure class="evidence-placeholder"><strong>Figure 19 — Complete desktop dashboard</strong><span>Insert a genuine full-page desktop capture after refreshing the MySQL snapshot.</span></figure>
<figure class="evidence-placeholder"><strong>Figure 20 — Mobile dashboard</strong><span>Insert a genuine mobile-width capture after checking that the layout and labels remain readable.</span></figure>

## 20. Testing and Validation

The live populated database was audited with read-only queries. The final role enum and role counts matched the three-role model; all nine tables had at least 10 actual rows; there were zero invalid assignment roles and zero orphaned assignment references. The two assignment-validation triggers existed and enforced the correct creator/recipient roles. Exact results are in `DATABASE_VERIFICATION_RESULTS.md`.

The consolidated SQL, CRUD/query/index scripts and both transaction cases completed in the separate disposable database. COMMIT persisted its paired changes; ROLLBACK retained the original values and status-history count. The dashboard export was refreshed from MySQL; JavaScript syntax passed `node --check`. The report was generated from this editable source and will be checked after PDF generation. phpMyAdmin evidence images have not been inserted; the labeled spaces in this report are for the students' genuine captures.

## 21. TEAM ROLES & CONTRIBUTIONS

The responsibilities below are the proposed division supplied for this report. Both students should review and confirm the listed work before final submission; revise any item that does not reflect work actually performed.

### 21.1 Student 1 — Yunusa Bah

**Student ID:** 22423255

**Role:** Project Initiator, Database Design and Implementation Coordinator

- Initiated CampusFix and helped define its objectives and requirements.
- Coordinated project direction and database design discussions.
- Designed the relational structure, identified entities and relationships, and developed the ERD.
- Coordinated implementation of the MySQL database, nine tables, keys, constraints and triggers.
- Worked on indexing and query-plan review, and developed/reviewed transaction demonstrations.
- Coordinated database/dashboard integration and participated in testing, documentation and report preparation.

### 21.2 Student 2 — Wisdom Uchenna Awoke

**Student ID:** 22326034

**Role:** SQL Operations, Data Management and Dashboard Development

- Participated in requirements analysis and database design review.
- Prepared and reviewed sample records and tested CRUD operations.
- Wrote and executed SQL JOIN, aggregate, sorting and subquery examples.
- Participated in testing constraints, relationships and data integrity.
- Assisted with dashboard development, exported data and visualizations.
- Assisted with screenshot/evidence organization, documentation and presentation preparation.

### 21.3 Team collaboration

Both members participated in project discussions, design review, testing and documentation. Yunusa Bah is recognized as project initiator while Wisdom Uchenna Awoke is assigned substantive SQL, data-management and dashboard responsibilities. The proposed division requires confirmation by both students.

## 22. Challenges Encountered

The implementation required careful ordering of foreign keys, sample records and triggers. Assignment creators and recipients both reference `users`, so role checks are enforced by triggers. Status-history triggers must share the transaction context of the status update. The feedback rule combines reporter identity with resolved-status eligibility. One-time setup, seed and indexing scripts must not be replayed blindly on a populated database.

## 23. Lessons Learned

The project demonstrates why an ERD and relationship review should precede table creation, why foreign keys and constraints complement application rules, and why trigger-generated history must be tested with transaction boundaries. Query-plan output on a small dataset establishes access paths but cannot substitute for a measured performance benchmark. Database snapshots must be refreshed before dashboard evidence is captured.

## 24. Recommendations

- Add an authenticated application layer with role-based authorization before using real student data.
- Add assignment notifications and date-based operational reporting in a future application.
- Benchmark queries with representative larger data before adding more indexes.
- Establish tested backup, restore and access-control procedures before production use.
- Insert genuine phpMyAdmin and dashboard evidence and verify all figure labels before submission.

## 25. Conclusion

CampusFix models university maintenance issues in nine interconnected MySQL tables. Its final user roles are student, admin and maintenance staff. Keys, constraints and triggers maintain relationships and enforce assignment, feedback and status-history rules. SQL examples demonstrate CRUD, joins, aggregates, nested queries, indexing and transaction behavior. A static dashboard visualizes a read-only export of the MySQL records. The report is ready for the students to insert the genuine screenshots in the numbered placeholders and confirm the proposed contribution statements.

## 26. References

- Oracle, *MySQL 9.6 Reference Manual*, CREATE INDEX and InnoDB transaction model.
- The University of The Gambia, Database Systems II project requirements, 30 November 2026.
- phpMyAdmin documentation, database administration and SQL execution.
- Chart.js documentation, installation and chart configuration.
- CampusFix project schema and triggers: `database/02_create_tables.sql`.
- CampusFix SQL query collection: `database/05_sql_queries.sql`.

## 27. Appendices

### Appendix A — Database SQL scripts

The repository contains database creation, table creation, sample data, CRUD examples, 18 read-only queries, indexing and transaction scripts. `database/campusfix_complete.sql` is generated from the fresh-install/demo components; the legacy migration remains separate.

### Appendix B — Additional evidence spaces

Figures 1–20 provide labeled screenshot areas for the ERD, database structure, sample rows, CRUD operations, joins, aggregates, subquery, index, EXPLAIN, COMMIT, ROLLBACK and dashboard views. Insert genuine evidence and keep figure numbers consistent.

### Appendix C — Project repository

CampusFix Database Project: `YunusaBah/CampusFix-Database-Project`.

### Final submission check

Before submission, insert genuine screenshots into Figures 1–20, confirm both students' contribution statements, add the course code/lecturer only if confirmed and required, verify the latest dashboard snapshot, and proofread the exported PDF.
