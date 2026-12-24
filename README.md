# CampusFix — University Issue Reporting and Resolution Management System

CampusFix is a Database Systems II project for The University of The Gambia. It stores campus maintenance reports, assignment history, discussion, status changes and reporter feedback in a normalized MySQL database.

## User roles

The database supports exactly three roles:

- **Student:** reports campus issues, tracks submitted reports and provides feedback on resolved issues.
- **Admin:** oversees the system, reviews issues and creates maintenance assignments.
- **Maintenance staff:** receives assignments, works on reported problems and updates progress.

All three roles are stored in the central `users` table. The `assignments` table references `users` twice: `assigned_by_user_id` must identify an admin, while `assigned_to_user_id` must identify maintenance staff.

## Project contents

- `database/` — schema, sample data, CRUD examples, 18 operational queries, indexing, transaction examples and migration.
- `erd/CampusFix ERD.drawio` — editable ERD and preview images.
- `dashboard/` — static dashboard, database export helper and snapshot data.
- `documentation/` — requirements, schema description, report source and presentation.
- `screenshots/` — dashboard evidence and folders for remaining manual GUI captures.

## Database workflow

The database is `campusfix_db` on MySQL 9.6.0. Connect using the local MySQL login path `campusfix`; the password is not stored in this project.

### Existing database

The legacy migration is only for a database created from the pre-admin schema. It converts lecturer accounts to admin in place. Historical `lecturer` strings remain in this migration so it can identify the old enum value, and in this section of the README to explain its purpose. The current role model is only `student`, `admin`, and `maintenance_staff`. Do not run this migration against the already migrated database.

For the populated, already migrated database, run only the read-only audit:

```powershell
Get-Content -Raw documentation/database_verification.sql | & "C:\Program Files\MySQL\MySQL Server 9.6\bin\mysql.exe" --login-path=campusfix
```

Exact results from the audit are recorded in `documentation/DATABASE_VERIFICATION_RESULTS.md`.

For an older, not-yet-migrated database only, back it up first and run the migration exactly once:

```powershell
Get-Content -Raw database/08_migrate_lecturer_to_admin.sql | & "C:\Program Files\MySQL\MySQL Server 9.6\bin\mysql.exe" --login-path=campusfix
```

The migration changes existing lecturer accounts to admin accounts in place, retaining their user IDs and all related issue, assignment and audit records. It also replaces the assignment role-validation triggers. It contains DDL, which implicitly commits in MySQL; take a backup before running it. Do not rerun it after successful migration.

### Fresh database

For a new, empty MySQL server only, use `01_create_database.sql`, `02_create_tables.sql` and `03_insert_sample_data.sql`, or the consolidated `database/campusfix_complete.sql`. **Do not replay setup or sample-data scripts against an existing populated database.**

### Demonstrations

Do not run demonstrations against the populated shared database; CRUD and transaction scripts make changes. They were run against the isolated disposable schema `campusfix_transaction_test_codex` during verification. For a new installation, run the complete file only against a clean disposable database first. To verify an existing database, use the read-only audit above.

The SELECT-only query collection can be run against the current database from the project root:

```powershell
Get-Content -Raw database/05_sql_queries.sql | & "C:\Program Files\MySQL\MySQL Server 9.6\bin\mysql.exe" --login-path=campusfix --database=campusfix_db
```

The indexing script adds `idx_issues_reported_at` and should be run once per database. The transaction script demonstrates COMMIT and ROLLBACK using seeded IDs and should only be run in a disposable test database. Regenerate the consolidated fresh-install file with `./database/build_complete_sql.ps1`.

## Static dashboard

Refresh the database snapshot and view the dashboard using the instructions in `dashboard/README.md`. The dashboard is static and read-only; its JSON snapshot is exported from MySQL and contains no credentials.

## Documentation and submission notes

The updated submission report is `documentation/CampusFix_Final_Project_Report.pdf`; its editable source is `documentation/CampusFix_Final_Project_Report.md`. Rebuild it with `python documentation/build_final_project_report.py`. The original 21-page draft PDF is preserved as `documentation/CampusFix_Final_Project_Report_Draft.pdf`. The previous report files remain separate. Insert genuine screenshots into the numbered placeholders in the new report before final submission.

## Team roles and contributions

Yunusa Bah initiated the project. Both team members share substantial technical and academic contributions; see `documentation/06_team_roles_contributions.md`. Add the second student's verified name and ID and ensure the stated contributions accurately reflect the work performed.
