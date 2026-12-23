# Live database verification results

Executed the read-only queries in `database_verification.sql` against `campusfix_db` through the configured `campusfix` MySQL login path on 2026-12-23. No live rows were inserted, updated, or deleted.

## Exact row counts

| Table | Exact Record Count | Requirement | Result |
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

## Roles and integrity

| Check | Actual result |
|---|---|
| User role counts | student 10; admin 10; maintenance_staff 10 |
| `users.role` | `ENUM('student','admin','maintenance_staff') NOT NULL` |
| Assignment creators with non-admin role | 0 |
| Assignment recipients with non-maintenance_staff role | 0 |
| Orphaned assignment creator/recipient references | 0 |
| Base tables | 9 |
| Foreign-key constraints | 13 |
| Assignment role triggers | `trg_assignments_validate_roles_bi`, `trg_assignments_validate_roles_bu` |
| Total triggers | 11 |

All nine tables have primary keys. The live schema reports unique constraints for user email, department/category names and codes, location identity, one active assignment per issue, and one feedback row per issue. The feedback rating check is present. The foreign keys cover the user/department, issue/reporter/location/category, assignment/issue/creator/recipient, comment/issue/user, status-history/issue/user and feedback/issue-reporter/user relationships. Index inventory is available from the final query in `database_verification.sql`; it contains 44 index-column entries (this is not the count of distinct index names).

## Scope

These are live read-only verification results. They do not constitute a fresh-install SQL test or COMMIT/ROLLBACK test. Those write demonstrations must run in a separate disposable database.
