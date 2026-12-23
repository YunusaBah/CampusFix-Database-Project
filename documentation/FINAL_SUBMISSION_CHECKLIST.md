# CampusFix Database Systems II — final submission
## 1. Pull the final source
In PowerShell, from the project folder:
```powershell
git pull --ff-only origin main
git status --short --branch
```
## 2. Verify the existing database
The role migration has already been applied to the populated database. Do not rerun the migration, seed data or complete setup on it. In phpMyAdmin, select campusfix_db and run:
```sql
SELECT role, COUNT(*) AS user_count FROM Users GROUP BY role;
SELECT a.assignment_id FROM Assignments a JOIN Users u ON u.user_id = a.assigned_by_user_id WHERE u.role <> 'admin';
SELECT a.assignment_id FROM Assignments a JOIN Users u ON u.user_id = a.assigned_to_user_id WHERE u.role <> 'maintenance_staff';
```
Expected for the current sample: 10 students, 10 admins, 10 maintenance staff; both assignment checks return no rows. Capture actual results.
## 3. Capture evidence
Capture the table list, sample records, CRUD results, three JOINs, aggregates, ORDER BY/LIMIT, subquery, index/EXPLAIN and transaction COMMIT/ROLLBACK in phpMyAdmin. Follow the scripts' transaction and one-time execution instructions; do not rerun seed data on the live database. Save screenshots in screenshots/database and screenshots/queries.
## 4. Check the ERD and dashboard
Open erd/CampusFix ERD.drawio. Users has student, admin and maintenance_staff roles. Assignment creator is an admin; assignee is maintenance staff. Export the final diagram as PNG and SVG from draw.io, replacing the existing exports if needed. Refresh dashboard data using dashboard/export_dashboard_data.ps1 according to dashboard/README.md; check the dashboard against the database and capture screenshots.
## 5. Finish the report
Confirm both students' names, IDs and actual contributions in documentation/06_team_roles_contributions.md and the final report. Insert genuine screenshots, the updated ERD and dashboard evidence. Rebuild the report using the report source and documentation/build_report.py or print the updated HTML to PDF; inspect every page, including embedded images. Update the PDF in documentation before submission.
## 6. Final review and submission
Verify the complete SQL file and the modular scripts use the same roles. For a clean installation only, test the setup on a separate empty database; never overwrite the populated database. Submit the final PDF and database/campusfix_complete.sql on Google Classroom by 27 December 2026, 11:59 pm. Prepare to demonstrate the ERD, queries, indexing, transactions and dashboard. Commit and push verified final assets to main.
