# CampusFix Presentation Outline

## 1. Title and context

- CampusFix: University Issue Reporting and Resolution Management System.
- Database Systems II, The University of The Gambia.
- Presenters: [add verified team member names and student IDs].

## 2. Problem and objectives

- Explain the difficulty of tracking campus faults, responsibility and progress through informal channels.
- Show how the database structures reports, locations, categories, assignments and audit history.

## 3. Scope and users

- Students, administrators and maintenance staff.
- Explain that this deliverable is a database and static dashboard, not a production authentication/API system.

## 4. ERD and relationships

- Show `erd/campusfix_erd.png`.
- Walk through the nine entities and 13 foreign keys.
- Explain the different administrator and maintenance roles on `assignments`.
- Explain feedback's composite foreign key to the issue reporter.

## 5. Schema, constraints and normalization

- Describe 1NF–3NF decomposition at a high level.
- Show role/status enums, rating check, unique email, one active assignment key, feedback uniqueness and RESTRICT rules.
- Explain the 11 triggers and the generated status-history behavior.

## 6. Sample data

- Show the verified record counts from the final report.
- Use representative UTG scenarios: classroom projection, electrical safety, internet, water and library equipment.
- State that identities and emails are synthetic.

## 7. CRUD and query demonstrations

- Demonstrate temporary issue create/read/update and rollback.
- Demonstrate deletion of the disposable, unreferenced location.
- Present selected join, aggregate, subquery and recent-issue queries.

## 8. Indexing

- Show existing issue indexes and the added `reported_at` index.
- Report the actual `EXPLAIN` results honestly: natural plan remained a table scan for 20 rows; forced plan used reverse index scan.

## 9. Transactions

- Show the committed issue 11 resolution, assignment completion and generated history.
- Show issue 12 and its assignment/history restored by rollback.
- Connect the demonstration to ACID.

## 10. Dashboard

- Show the current dashboard screenshot.
- Explain snapshot refresh, live values, two charts and recent-issue table.
- Note it is static and requires a manual data refresh.

## 11. Team contributions and conclusion

- Add only verified individual responsibilities.
- Summarize what is implemented and list any manual evidence still outstanding.

## Likely admin questions

**Why separate `status_history` from `issues`?** The issue row stores the current state; `status_history` preserves each transition and its actor/time.

**How is one active assignment enforced?** A generated nullable `active_issue_id` equals `issue_id` only for assigned/accepted states and has a unique constraint. Historical completed/cancelled rows generate NULL and remain allowed.

**Why does feedback have a composite foreign key?** It references `(issue_id, reporter_user_id)` so the feedback user must be the original reporter, while a trigger requires the issue status to be resolved.

**Why are there 41 status-history rows now if the sample script expected 40?** The sample script correctly generated 40. The later committed transaction resolved issue 11 and added one transition event, so the current live count is 41.

**Did the new index make the test query faster?** No runtime improvement was measured. With only 20 rows the natural plan still scans and sorts; the forced plan confirms the index can provide reverse ordered access.

**What is missing for production use?** Authentication/authorization, an application API, access controls, deployment, monitoring, backup/recovery operations and live refresh are outside this coursework implementation.
