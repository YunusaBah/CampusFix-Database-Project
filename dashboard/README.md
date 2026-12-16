# CampusFix dashboard

This is a static, read-only dashboard. Its JSON snapshot is exported from the live `campusfix_db` database; no metrics or report rows are synthesized in the browser. The project uses the configured MySQL login path named `campusfix`. Credentials are not stored in dashboard files.

## Refresh the database snapshot

From the project root in PowerShell, run:

```powershell
./dashboard/export_dashboard_data.ps1
```

The script runs read-only aggregate and detail queries through the MySQL CLI and writes `dashboard/data/dashboard_data.json`. It fails if the MySQL client or login path cannot connect.

## View the static dashboard

From the project root, start a static file server:

```powershell
py -m http.server 8000 --directory dashboard
```

Open `http://localhost:8000/`. The lightweight static server serves HTML, CSS, JavaScript, and JSON only; it is not an application backend. Chart.js and the selected fonts load from public CDNs, so those visual assets need an internet connection.

Pending means an issue in `submitted`, `acknowledged`, or `on_hold` status. In-progress issues are shown separately. Closed and rejected records are terminal and are not included in pending.
