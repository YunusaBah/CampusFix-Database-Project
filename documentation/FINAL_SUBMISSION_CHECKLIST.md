# CampusFix final submission checklist

## Verified in the repository and local MySQL database

- [x] Fetched `origin/main`; working branch was synchronized with `origin/main` at `19d0793` before this audit.
- [x] Read-only role check: 10 students, 10 admins and 10 maintenance staff.
- [x] Read-only assignment checks: zero invalid creators, zero invalid recipients and zero orphaned creator/recipient references.
- [x] `Users.role` is `ENUM('student','admin','maintenance_staff')`.
- [x] Both assignment validation triggers exist. They require an admin creator and maintenance staff recipient.
- [x] Nine base tables are present. Exact per-table counts and the 13 foreign keys are recorded in `documentation/DATABASE_VERIFICATION_RESULTS.md`; there are 44 index-column entries in `information_schema.statistics`.
- [x] Rebuilt `database/campusfix_complete.sql` from the seven fresh-install/demo components. Migration 08 remains separate.
- [x] Refreshed `dashboard/data/dashboard_data.json` through the read-only MySQL export script.
- [x] Regenerated report HTML and PDF with `python documentation/build_report.py`.
- [x] Current role terminology in schema and current editable ERDs matches the three-role model. Remaining `lecturer` references are confined to the legacy migration and README instructions explaining that migration.

## Still required before calling the submission complete

- [x] Updated `CampusFix_Final_Project_Report.md` and generated `CampusFix_Final_Project_Report.pdf` while preserving the supplied draft's 27-section academic structure and navy/blue table styling. The source draft PDF is retained separately.
- [x] Added both supplied student names and IDs, a proposed contributions section requiring team confirmation, and 20 numbered screenshot placeholders.
- [x] Opened the PDF, rendered and reviewed all 17 pages. It intentionally retains screenshot placeholders for genuine evidence insertion.

- [x] Exact `COUNT(*)` results saved in `documentation/DATABASE_VERIFICATION_RESULTS.md`; runnable read-only queries are in `documentation/database_verification.sql`.
- [x] Tested consolidated setup, CRUD/query/index scripts and COMMIT/ROLLBACK on the new disposable schema `campusfix_transaction_test_codex`. The populated `campusfix_db` was not written.
- [x] Exported current PNG and SVG from `erd/campusfix_erd.drawio` using installed draw.io. Both output files exist; PNG visually checked for all nine tables, role enum and relationship layout.
- [x] Refreshed snapshot and captured genuine Edge desktop/mobile dashboard screenshots. Desktop view showed both charts, role counts and the recent-issues table.
- [ ] Recapture and inspect the mobile screenshot after the final copy/layout adjustment; the current mobile capture predates that adjustment and does not show the role summary.
- [x] The earlier `CampusFix_Final_Report.pdf` was rendered and reviewed in the previous audit. The new 17-page `CampusFix_Final_Project_Report.pdf` was also opened, rendered and reviewed page by page.
- [ ] Capture genuine phpMyAdmin evidence for schema, records, queries, index plans and transaction demonstrations. phpMyAdmin was unavailable in this environment; do not substitute CLI/browser screenshots for phpMyAdmin evidence.
- [ ] Both students should confirm the proposed contribution statements. Course code and lecturer name remain placeholders only if required and verified.
- [x] Review the report diff, preserve local unrelated PDF/JSON changes, and commit/push the report deliverables.

## Safe verification commands

From the repository root in PowerShell:

```powershell
git pull --ff-only origin main
./dashboard/export_dashboard_data.ps1
python documentation/build_report.py
```

Do not run `database/08_migrate_lecturer_to_admin.sql`, the seed script, the complete SQL file, or the indexing/transaction demonstrations against the populated database without first checking their effects. The setup and demonstrations include writes; use an isolated disposable database for them.
