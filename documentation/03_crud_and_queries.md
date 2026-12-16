# CRUD and SQL Query Guide

## CRUD demonstrations

[`database/04_crud_operations.sql`](../database/04_crud_operations.sql) creates a temporary issue using existing student, location and category records, adds a role-valid temporary assignment, and reads the issue through reporter/location/category/assignment joins. It updates priority and status and reads trigger-generated history rows, then rolls back the issue, assignment and history. The DELETE example creates a unique, unreferenced disposable location and deletes only that inserted row before committing. Existing sample records are not deleted. User deletion is excluded because the schema requires deactivation.

## Operational query collection

[`database/05_sql_queries.sql`](../database/05_sql_queries.sql) contains 18 read-only queries:

1. Issues with reporter names.
2. Issues with location and category.
3. Assignment history with both user roles.
4. Maintenance-worker active workload.
5. Status totals.
6. Category totals.
7. Campus/building totals.
8. Feedback count and average rating.
9. Feedback averages by category.
10. Ten newest issues (`ORDER BY` and `LIMIT`).
11. Urgent unresolved reports.
12. Reporters above the average issue count (subquery).
13. Categories above average report count (subquery).
14. Resolution duration in hours.
15. Recent comments with authors.
16. Status change timeline with actors.
17. Assignment outcomes by status.
18. Issues without an active assignment.

The query script ran against MySQL 9.6.0 with exit code 0. It uses inner joins where related rows are required and left joins for zero-count category, location and maintenance workload reports.
