# CampusFix Entity and Attribute Design

## Entities

| Table | Purpose | Important attributes |
|---|---|---|
| `departments` | Academic/administrative units | `department_id`, unique name and code |
| `users` | Students, lecturers and maintenance workers | `user_id`, `department_id`, unique email, role, `is_active` |
| `locations` | Campus places where issues occur | campus, building, location name, room and type |
| `categories` | Issue classifications | unique category name/code, active flag |
| `issues` | Reports and current state | reporter, location, category, title, priority, status, timestamps |
| `assignments` | Assignment history | issue, recipient, creator, dates, status and notes |
| `comments` | Issue discussion and internal notes | issue, author, text, internal flag, creation time |
| `status_history` | Audit trail of issue status changes | issue, actor, previous/new status, note, timestamp |
| `feedback` | Reporter feedback after resolution | unique issue, reporter, 1–5 rating and comment |

## Relationship and cardinality summary

| Parent | Child | Cardinality | Referential rule |
|---|---|---|---|
| Departments | Users | One department to zero or many users | User belongs to one department |
| Users (reporter) | Issues | One user to zero or many issues | Issue has one reporter |
| Locations | Issues | One location to zero or many issues | Issue has one location |
| Categories | Issues | One category to zero or many issues | Issue has one category |
| Issues | Assignments | One issue to zero or many assignment history rows | Assignment belongs to one issue |
| Users (assignee) | Assignments | One user to zero or many assignments | Recipient role must be maintenance_staff |
| Users (assigner) | Assignments | One user to zero or many assignments | Creator role must be lecturer |
| Issues | Comments | One issue to zero or many comments | Comment belongs to one issue |
| Users (author) | Comments | One user to zero or many comments | Comment has one author |
| Issues | Status_History | One issue to one or many history rows | Trigger creates initial row and transition rows |
| Users (actor) | Status_History | One user to zero or many history rows | History event has one actor |
| Issues | Feedback | One issue to zero or one feedback row | Unique `issue_id` limits feedback to one |
| Users (feedback reporter) | Feedback | One user to zero or many feedback rows | Composite FK matches issue reporter |

The schema contains 13 foreign-key constraints. All foreign keys use `ON DELETE RESTRICT` and `ON UPDATE RESTRICT`. The composite unique key on `(issues.issue_id, issues.reporter_user_id)` supports the feedback composite foreign key.

## Normalization

The design separates departments, users, locations, categories and issues instead of repeating their descriptions in every report. A report references one reporter, one location and one category. Assignment history is a separate relation because an issue can be reassigned over time. Comments and status changes are separate relations because each issue may have many of them. Feedback is separate because it is optional and limited to one row per issue.

Every table has a single-column primary key. Non-key attributes describe the row identified by that key. Stable department, category and location details are not copied into issues. This provides an intended Third Normal Form design: attributes depend on the key, the whole key, and no non-key attribute is intentionally used to determine another non-key attribute. The composite feedback key is an additional integrity key, not the table's primary key.

## Constraints and controlled values

- User role: `student`, `lecturer`, `maintenance_staff`.
- Issue priority: `low`, `normal`, `high`, `urgent`.
- Issue status: `submitted`, `acknowledged`, `in_progress`, `on_hold`, `resolved`, `closed`, `rejected`.
- Assignment state: `assigned`, `accepted`, `completed`, `cancelled`.
- Feedback rating check: inclusive range 1–5.
- A stored generated `active_issue_id` is non-NULL only for assigned/accepted rows and has a unique index, enforcing no more than one active assignment per issue.
- Completed and cancelled assignments are preserved; a trigger blocks changing a terminal assignment to another status.
- User deletion is blocked by a trigger; deactivate users with `is_active` instead.

## Indexes

Primary keys and unique constraints support identity and uniqueness. Foreign-key and workload indexes support joins and common filters, including issue status/date, category, location, reporter/date, assignment issue history, assignee/state, comments by issue/time, history by issue/time and feedback lookup. `idx_issues_reported_at` was added for the unfiltered global recent-issues feed because the existing composite indexes do not begin with `reported_at`.

The authoritative DDL is [`../database/02_create_tables.sql`](../database/02_create_tables.sql); this document summarizes the implemented schema.
