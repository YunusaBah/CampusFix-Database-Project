# CampusFix final submission checklist

## Verified in the repository and local MySQL database

- [x] Fetched `origin/main` and fast-forwarded from `2aef22d` to `ba08487`.
- [x] Read-only role check: 10 students, 10 admins and 10 maintenance staff.
- [x] Read-only assignment checks: zero invalid creators, zero invalid recipients and zero orphaned creator/recipient references.
- [x] `Users.role` is `ENUM('student','admin','maintenance_staff')`.
- [x] Both assignment validation triggers exist. They require an admin creator and maintenance staff recipient.
- [x] Nine base tables are present. MySQL's `TABLE_ROWS` estimates show at least 10 rows in each; use `COUNT(*)` queries for exact counts if evidence is needed. There are 13 foreign-key constraints and 44 index entries in `information_schema.statistics` (includes one entry per indexed column).
- [x] Rebuilt `database/campusfix_complete.sql` from the seven fresh-install/demo components. Migration 08 remains separate.
- [x] Refreshed `dashboard/data/dashboard_data.json` through the read-only MySQL export script.
- [x] Regenerated report HTML and PDF with `python documentation/build_report.py`.
- [x] Current role terminology in schema and current editable ERDs matches the three-role model. Remaining `lecturer` references are confined to the legacy migration and README instructions explaining that migration.

## Still required before calling the submission complete

- [ ] Test complete SQL, COMMIT and ROLLBACK on a clearly named disposable database. No write demonstration was run against populated `campusfix_db`.
- [ ] Export and visually inspect current ERD PNG and SVG from the editable draw.io source. Existing exports have not been verified as current in this pass.
- [ ] Open dashboard at desktop and mobile widths, confirm charts/table render, and capture genuine refreshed screenshots. Existing screenshots were not replaced.
- [ ] Capture genuine phpMyAdmin evidence for schema, records, queries, index plans and transaction demonstrations. Save under `screenshots/database` and `screenshots/queries`.
- [ ] Visually inspect every page of the regenerated PDF, especially embedded ERD/dashboard images and page breaks.
- [ ] Replace the teammate name/ID placeholder using confirmed information and confirm contribution statements with the team. No identity was invented.
- [ ] Review the final diff and commit/push the verified result.

## Safe verification commands

From the repository root in PowerShell:

```powershell
git pull --ff-only origin main
./dashboard/export_dashboard_data.ps1
python documentation/build_report.py
```

Do not run `database/08_migrate_lecturer_to_admin.sql`, the seed script, the complete SQL file, or the indexing/transaction demonstrations against the populated database without first checking their effects. The setup and demonstrations include writes; use an isolated disposable database for them.
