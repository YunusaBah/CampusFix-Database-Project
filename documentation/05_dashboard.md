# Dashboard Guide

The static dashboard in [`../dashboard/`](../dashboard/) presents only data exported from `campusfix_db`. Its snapshot contains calculated key metrics, issue status/category totals, and the ten most recently reported issues. The refresh helper uses the preconfigured local `campusfix` MySQL login path and does not write credentials.

Refresh with `./dashboard/export_dashboard_data.ps1` from the project root, then serve the static files with `py -m http.server 8000 --directory dashboard`. Chart.js and web fonts come from public CDNs. The dashboard is read-only and has no application backend or live database connection in the browser.

At the captured snapshot, the metrics are 20 issues, 11 resolved, 0 pending (submitted/acknowledged/on hold), 9 in progress, 30 users, 23 assignments and a 4.40 average feedback rating. Category counts sum to 20. Dashboard source JSON was generated from actual read-only SQL query results.

The dashboard screenshot is in [`../screenshots/dashboard/campusfix_dashboard.png`](../screenshots/dashboard/campusfix_dashboard.png). Refresh the snapshot and recapture it before submission if the live database changes.
