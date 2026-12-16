# CampusFix — University Issue Reporting and Resolution Management System

CampusFix is a Database Systems II project for The University of The Gambia. It stores campus maintenance reports, assignment history, discussion, status changes and reporter feedback in a normalized MySQL database.

## Project contents

- [`database/`](database/) — schema, sample data, CRUD examples, 18 operational queries, indexing and transaction examples.
- [`erd/CampusFix ERD.drawio`](erd/CampusFix%20ERD.drawio) — editable ERD. Preview: [`campusfix_erd.png`](erd/campusfix_erd.png) or [`campusfix_erd.svg`](erd/campusfix_erd.svg).
- [`dashboard/`](dashboard/) — static dashboard, live database export helper and snapshot data.
- [`documentation/`](documentation/) — requirements, schema description, report source and presentation.
- [`screenshots/`](screenshots/) — captured dashboard evidence and folders for remaining manual GUI captures.

## Database workflow

The live database is `campusfix_db` on MySQL 9.6.0. Connect using the local MySQL login path `campusfix`; the password is not stored in this project. The one-time setup scripts are `01_create_database.sql`, `02_create_tables.sql`, and `03_insert_sample_data.sql`. **Do not replay these scripts against the populated database.**

Run demonstrations individually from the project root:

```powershell
Get-Content -Raw database/04_crud_operations.sql | mysql.exe --login-path=campusfix --database=campusfix_db
Get-Content -Raw database/05_sql_queries.sql | mysql.exe --login-path=campusfix --database=campusfix_db
```

The indexing script adds `idx_issues_reported_at` once. The transaction script commits the documented completion for issue 11 and rolls back the issue 12 example. Regenerate the consolidated file with `./database/build_complete_sql.ps1`. `database/campusfix_complete.sql` is for a new, empty server only and must not be run against this populated database.

## Static dashboard

Refresh the actual database snapshot and view the dashboard with the instructions in [`dashboard/README.md`](dashboard/README.md). The refresh script uses the configured MySQL login path and writes no credentials to the JSON file.

## Documentation

Start with the [final report source](documentation/CampusFix_Final_Report.md) and [generated PDF](documentation/CampusFix_Final_Report.pdf), then review the [presentation outline](documentation/CampusFix_Presentation.md) and supporting design, query, indexing, transaction, dashboard, and team-contribution notes.

## Current verified state

Nine InnoDB tables and 11 triggers exist. The Phase A sample dataset was executed and verified. The transaction demonstration committed one resolved issue transition, so the current status-history count is 41 (the original sample-data count was 40). See the final report for exact current counts, runtime evidence, limitations, and screenshots still requiring manual capture.

## Team roles and contributions

Actual teammate identities and contributions have not been supplied. The documentation uses explicit placeholders; replace them with verified details before submission.
