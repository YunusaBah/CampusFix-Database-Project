# CampusFix
## University Issue Reporting and Resolution Management System

### Database Systems II — Final Project Report

**Institution:** The University of The Gambia  
**Programme:** School of Information Technology and Communication  
**Course:** Database Systems II  
**Prepared by:** [Insert verified student name and ID]  
**Team member(s):** [Insert verified teammate name(s) and ID(s)]  
**Submission date:** [Insert course submission date]

> Replace the identity and contribution placeholders with verified student information before submission. Do not claim unverified team contributions.

## Table of Contents

1. [Introduction](#1-introduction)
2. [Background and Problem Statement](#2-background-and-problem-statement)
3. [Objectives and Scope](#3-objectives-and-scope)
4. [Requirements and Features](#4-requirements-and-features)
5. [ERD and Database Design](#5-erd-and-database-design)
6. [Tables and Relationships](#6-tables-and-relationships)
7. [Normalization](#7-normalization)
8. [Constraints and Business Rules](#8-constraints-and-business-rules)
9. [Sample Data](#9-sample-data)
10. [CRUD Operations](#10-crud-operations)
11. [SQL Query Collection](#11-sql-query-collection)
12. [Indexing and Query Plans](#12-indexing-and-query-plans)
13. [Transactions and ACID](#13-transactions-and-acid)
14. [Static Dashboard](#14-static-dashboard)
15. [Testing and Verification](#15-testing-and-verification)
16. [Team Roles and Contributions](#16-team-roles-and-contributions)
17. [Challenges and Recommendations](#17-challenges-and-recommendations)
18. [Conclusion](#18-conclusion)
19. [References](#19-references)
20. [Evidence Still to Capture](#20-evidence-still-to-capture)

## 1. Introduction

CampusFix is a relational database project for organizing university maintenance reports from first submission through assignment, progress updates, resolution and feedback. The implementation uses MySQL 9.6.0 and contains nine interconnected InnoDB tables, foreign keys, unique/check constraints, indexes and 11 triggers. A static dashboard presents an exported snapshot of actual database records.

## 2. Background and Problem Statement

Campus facilities issues such as damaged classroom furniture, unstable networks, electrical faults and water problems need clear ownership and progress records. When reports are distributed across informal channels, it is difficult to identify their location, category, assigned technician, current state or resolution history. CampusFix models those relationships in a structured database and provides queries for operational review.

## 3. Objectives and Scope

The project objectives are to design a normalized schema; preserve relationships and historical records; enforce assignment, status and feedback rules; demonstrate CRUD, reporting queries, indexes and transaction behavior; and present real database summaries through a static dashboard.

The deliverable is a database coursework system with read-only static reporting. It does not implement production user authentication, a REST API, role-based application authorization, notification delivery, or a continuously connected web application.

## 4. Requirements and Features

Users are represented as students, admins and maintenance staff. Reports reference a reporter, campus location and category. Administrators create assignments for maintenance staff. Comments and status changes retain authorship. Feedback is allowed only after resolution and belongs to the original reporter. The database contains 11 triggers that validate role/history rules, create status events, set resolution timestamps and guard user/feedback operations.

## 5. ERD and Database Design

The design has nine entities and 13 foreign-key relationships. The editable diagram is `erd/CampusFix ERD.drawio`.

![CampusFix entity relationship diagram](../erd/campusfix_erd.png)

The two assignment relationships to `users` are role-specific: one identifies the maintenance recipient and one identifies the admin who created the assignment. The feedback relationship uses `(issue_id, user_id)` to reference `(issues.issue_id, issues.reporter_user_id)`.

## 6. Tables and Relationships

| Table | Role in the system |
|---|---|
| `departments` | Department lookup and user grouping |
| `users` | Students, admins and maintenance personnel |
| `locations` | Campus/building/room descriptions |
| `categories` | Classification of maintenance reports |
| `issues` | Report content, priority, current status and timestamps |
| `assignments` | Assignment and reassignment history |
| `comments` | Public and internal issue discussion |
| `status_history` | Initial status and later status transitions |
| `feedback` | One reporter rating/comment for a resolved issue |

Departments, locations and categories are parent/look-up entities. Users depend on departments. Issues depend on users, locations and categories. Assignments, comments, status history and feedback depend on issues and/or users. All 13 foreign keys use `ON DELETE RESTRICT` and `ON UPDATE RESTRICT`, protecting referenced and historical data.

## 7. Normalization

The design separates repeating descriptive data into departments, users, locations and categories. Issues reference those records rather than copying their names. Assignments, comments and status history are one-to-many child records, avoiding repeating groups in the issue row. Optional one-per-issue feedback has a separate table and unique issue key. Each table has a single-column primary key; non-key fields describe their row. These choices support an intended Third Normal Form design and reduce update anomalies.

## 8. Constraints and Business Rules

- Controlled ENUM columns constrain user roles, issue priority/status, assignment state and location type.
- Unique constraints protect user email, department/category identifiers and location identity.
- `active_issue_id` is generated for `assigned` or `accepted` assignments and uniquely indexed, allowing only one active assignment per issue while preserving completed/cancelled history.
- Assignment insert/update triggers require a maintenance worker as recipient and admin as creator.
- A trigger prevents changing completed/cancelled assignment status; a user-delete trigger requires deactivation instead of deletion.
- Feedback has a rating `CHECK` from 1 to 5, unique `issue_id`, a composite reporter foreign key and a resolved-status trigger.
- Issue status changes require `@campusfix_changed_by_user_id`; an AFTER trigger writes history within the same transaction. Issue inserts create an initial event attributed to the reporter.
- Resolution triggers populate `resolved_at` when an issue enters resolved status.

## 9. Sample Data

The one-time sample script contains realistic synthetic scenarios on Faraba and Kanifing campuses. Names are sample data and all emails use the reserved `.example` domain. The script ran against a verified empty database and committed successfully. Initial actual row counts were:

| Table | Sample rows |
|---|---:|
| departments | 10 |
| users | 30 |
| locations | 10 |
| categories | 10 |
| issues | 20 |
| assignments | 23 |
| comments | 40 |
| status_history | 40 |
| feedback | 10 |
| **Total** | **193** |

The separately audited populated database currently has 41 status-history rows (one more than the fresh sample). The read-only audit did not change or attribute that existing row. Exact live counts are recorded in `documentation/DATABASE_VERIFICATION_RESULTS.md`.

## 10. CRUD Operations

`database/04_crud_operations.sql` creates a temporary projector issue using existing valid parent records, adds a role-valid temporary assignment, reads it with reporter/location/category/assignment joins, updates priority and status, and reads both trigger-generated history rows. It rolls back the issue, assignment and history. The DELETE demonstration creates a unique, unreferenced temporary location, deletes only that row and commits. The runtime script completed with exit code 0; the rolled-back issue count and post-delete location count were both zero. User deletion is intentionally not attempted because a trigger requires deactivation.

## 11. SQL Query Collection

`database/05_sql_queries.sql` contains 18 read-only queries, exceeding the minimum requirement. They include five-table issue/assignment joins, active maintenance workload, status/category/location aggregates, average feedback, resolution durations, newest reports with `ORDER BY/LIMIT`, urgent open issues, two average-based subqueries, comments and history timelines, assignment outcomes and issues without active assignments. The full query script ran with exit code 0 in the isolated disposable database.

## 12. Indexing and Query Plans

Existing indexes cover reporter/date, status/date, location, category, assignment issue history and recipient/status, comment issue/time, and status-history issue/time patterns. Inspection showed no index begins with `issues.reported_at`, which the global recent-issues feed orders by. `database/06_indexing.sql` added the nonredundant `idx_issues_reported_at` index.

In the disposable test database, the baseline `EXPLAIN` used a table scan and sort (estimated 21 rows, cost 2.35). After index creation the optimizer retained the same plan and estimated cost because only 20 issues exist. A forced plan demonstrated a reverse scan on `idx_issues_reported_at` (estimated 10 rows, cost 3.1). The result establishes index usability, not measured latency improvement. The index adds storage and write-maintenance cost; larger production-sized data should be benchmarked before adding further indexes.

## 13. Transactions and ACID

`database/07_transactions.sql` was run in disposable schema `campusfix_transaction_test_codex`. The committed transaction moved issue 11 from `in_progress` to `resolved`, the trigger populated `resolved_at` and inserted a status-history event, and assignment 14 changed from `assigned` to `completed`. Both related changes persisted.

The rollback transaction attempted to change issue 12 to `acknowledged`, raise its priority, and move assignment 15 to `accepted`. After rollback, issue 12 remained `in_progress` with `high` priority, assignment 15 remained `assigned`, and its history count remained two. The trigger-created status event was rolled back with the issue update.

InnoDB transaction boundaries demonstrate atomicity of related work, consistency through constraints and triggers, isolation of uncommitted changes, and durability after COMMIT.

## 14. Static Dashboard

The dashboard in `dashboard/` contains key metrics, two Chart.js visualizations (issues by status and by category), a searchable/filterable recent-issues table and a snapshot timestamp. The browser loads `dashboard/data/dashboard_data.json`; the PowerShell export helper queries MySQL using the configured login path. No credential appears in the dashboard files.

The verified snapshot reports 20 total issues, 11 resolved, 0 pending, 9 in progress, 30 registered users, 23 total assignment records and 4.40 average feedback. Pending is defined as submitted, acknowledged or on hold. Status counts and category counts each sum to 20. The dashboard is static; the user must re-run the export helper to refresh data.

![CampusFix dashboard captured from the static page](../screenshots/dashboard/campusfix_dashboard.png)

## 15. Testing and Verification

| Verification | Actual result |
|---|---|
| MySQL version/database | MySQL 9.6.0, `campusfix_db` |
| Tables and engine | Exactly nine approved tables; InnoDB |
| Triggers | 11 remain present |
| Initial sample script | Exit 0; expected counts 10/30/10/10/20/23/40/40/10 |
| CRUD demonstration | Exit 0; temporary issue rolled back; disposable location deleted |
| Operational query collection | 18 queries; script exit 0 |
| Index script | Exit 0; index created; actual EXPLAIN plans recorded above |
| Transaction script | Exit 0; issue 11 completion committed; issue 12 changes rolled back |
| Foreign-key/business-rule audit | Zero orphan or rule violations in the checks run |
| Dashboard export | JSON generated from live MySQL data; metrics/status/category totals reconcile |
| Dashboard JavaScript | `node --check` passed |
| Consolidated setup and demonstrations | Executed successfully in the isolated `campusfix_transaction_test_codex` schema; not executed against the populated database |
| Exact live table counts | Read-only `COUNT(*)` results for every table are recorded in `documentation/DATABASE_VERIFICATION_RESULTS.md` |
| Disposable transactions | COMMIT persisted issue 11/assignment 14 changes; ROLLBACK preserved issue 12/assignment 15 and history. Results: `documentation/DISPOSABLE_TRANSACTION_TEST_RESULTS.md` |

Current live counts after all demonstrations:

| Table | Current rows |
|---|---:|
| departments | 10 |
| users | 30 |
| locations | 10 |
| categories | 10 |
| issues | 20 |
| assignments | 23 |
| comments | 40 |
| status_history | 41 |
| feedback | 10 |
| **Total** | **194** |

No sample-data script was rerun after its first successful commit. The CRUD issue insert was rolled back. The indexing script added one index. The transaction script made one intentional issue/assignment completion update and rolled back its second example.

## 16. Team Roles and Contributions

The project was completed collaboratively by two students. Yunusa Bah initiated CampusFix by proposing the system concept and coordinating its initial direction. Both members shared substantial technical and academic responsibilities across requirements analysis, database design, SQL implementation, testing, dashboard validation, documentation and presentation.

### Student 1: Yunusa Bah — Project Initiator and Database Development

Yunusa Bah proposed the CampusFix concept and helped define its objectives, scope and requirements. He contributed to project planning, requirements analysis, ERD and relational schema design, normalization, MySQL table creation, keys, constraints and triggers. He also developed and tested sample data, CRUD operations and SQL queries, and contributed to indexing, transaction demonstrations, integrity testing, dashboard validation, documentation and presentation preparation.

### Student 2: [Insert Student Name and ID] — Database Design and Implementation

The second team member participated in requirements analysis, definition of system workflows, ERD review, normalization and relational database design. The member contributed to implementing tables, relationships, constraints and triggers; developing and testing SQL operations, joins, aggregates and subqueries; validating sample data, CRUD operations and transactions; and validating dashboard summaries. The member also contributed to report preparation, documentation and presentation.

### Shared Responsibilities

Both students jointly reviewed the database design, validated all nine interconnected tables, tested constraints and business rules, checked query results, identified and corrected errors, prepared project documentation and explained the system during the presentation. The second student's name and ID must be completed, and the contribution description should be adjusted if any listed activity does not accurately reflect the work performed.

## 17. Challenges and Recommendations

The project needed careful ordering around trigger-generated status-history records, the assignment role checks and feedback eligibility. One-time setup/sample/index scripts must not be replayed against the populated database. The measured index example also shows why plan output on a tiny dataset should not be presented as a performance gain.

Recommended next steps are to capture the required phpMyAdmin and query screenshots, add verified team details, test with a larger workload for query-plan comparison, and build an authenticated application layer before any real student data is used. Backups, access control, privacy review and recovery procedures would be required for production deployment.

## 18. Conclusion

CampusFix demonstrates a normalized relational design with nine interconnected InnoDB tables, constraints and triggers; a synthetic sample dataset; CRUD and SQL reporting examples; index analysis; transaction commit/rollback behavior; and a static snapshot dashboard. Runtime checks confirmed the actual records and business-rule checks described here. Remaining submission work is chiefly manual evidence capture and verified team information.

## 19. References

- MySQL 9.6 Reference Manual, [CREATE INDEX](https://dev.mysql.com/doc/refman/9.6/en/create-index.html).
- MySQL 9.6 Reference Manual, [InnoDB transaction model](https://dev.mysql.com/doc/refman/9.6/en/innodb-transaction-model.html).
- Chart.js documentation, [Installation and CDN usage](https://www.chartjs.org/docs/latest/getting-started/installation.html).
- Project schema, constraints and triggers: `database/02_create_tables.sql`.
- Entity-relationship source: `erd/CampusFix ERD.drawio`.

## 20. Evidence Still to Capture

The environment contains genuine desktop/mobile dashboard screenshots and current PNG/SVG ERD exports. It did not provide a phpMyAdmin session, so no phpMyAdmin evidence is claimed. Before submission, capture genuine images of the database/table list and records, CRUD/query output, index/EXPLAIN and disposable COMMIT/ROLLBACK in phpMyAdmin. Store them in `screenshots/database/` and `screenshots/queries/`.
