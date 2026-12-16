# Evidence capture status

## Captured

- `dashboard/campusfix_dashboard.png` — genuine desktop screenshot from Microsoft Edge headless rendering of the static dashboard served from the project files. It shows the JSON snapshot exported from the live database.
- `dashboard/campusfix_dashboard_mobile.png` — genuine narrow viewport screenshot of the same dashboard.
- `../erd/campusfix_erd.png` — existing ERD export from the editable Draw.io source.

## Manual captures still required

This environment did not include an active phpMyAdmin session or a GUI session for MySQL Workbench. Capture the following from the database client the team actually uses; do not make mockups:

- `database/` — database/table list, table structure and representative records.
- `queries/` — successful JOIN, aggregate, subquery and CRUD output.
- `queries/` — before/after `EXPLAIN`, plus COMMIT and ROLLBACK output.

Save genuine images in the matching folders and update the final report if the evidence changes.
