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

If your local database was created before the role correction, back it up first and run the migration exactly once:

```powershell
Get-Content -Raw database/08_migrate_lecturer_to_admin.sql | & "C:\Program Files\MySQL\MySQL Server 9.6\bin\mysql.exe" --login-path=campusfix
```

The migration changes existing lecturer accounts to admin accounts in place, retaining their user IDs and all related issue, assignment and audit records. It also replaces the assignment role-validation triggers. It contains DDL, which implicitly commits in MySQL; take a backup before running it. Do not rerun it after successful migration.

### Fresh database

For a new, empty MySQL server only, use `01_create_database.sql`, `02_create_tables.sql` and `03_insert_sample_data.sql`, or the consolidated `database/campusfix_complete.sql`. **Do not replay setup or sample-data scripts against an existing populated database.**

### Demonstrations

Run demonstrations individually from the project root:

```powershell
Get-Content -Raw database/04_crud_operations.sql | & "C:\Program Files\MySQL\MySQL Server 9.6\bin\mysql.exe" --login-path=campusfix --database=campusfix_db
Get-Content -Raw database/05_sql_queries.sql | & "C:\Program Files\MySQL\MySQL Server 9.6\bin\mysql.exe" --login-path=campusfix --database=campusfix_db
```

The indexing script adds `idx_issues_reported_at` once. The transaction script demonstrates the documented COMMIT and ROLLBACK. Regenerate the consolidated fresh-install file with `./database/build_complete_sql.ps1`.

## Static dashboard

Refresh the database snapshot and view the dashboard using the instructions in `dashboard/README.md`. The dashboard is static and read-only; its JSON snapshot is exported from MySQL and contains no credentials.

## Documentation and submission notes

Start with `documentation/CampusFix_Final_Report.md`, then review the presentation outline and supporting design, query, indexing, transaction, dashboard and team-contribution notes. The report PDF and ERD image exports must be regenerated after source changes when required. Add genuine phpMyAdmin screenshots and replace the teammate identity placeholder before final submission.

## Team roles and contributions

Yunusa Bah initiated the project. Both team members share substantial technical and academic contributions; see `documentation/06_team_roles_contributions.md`. Add the second student's verified name and ID and ensure the stated contributions accurately reflect the work performed.
