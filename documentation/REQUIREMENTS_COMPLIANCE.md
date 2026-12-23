# Database Systems II requirements compliance

| Requirement | Evidence | Result |
|---|---|---|
| At least eight interconnected tables; current system has nine | `database/02_create_tables.sql`; live table inventory | PASS |
| At least 10 actual rows in every table | Exact read-only counts in `DATABASE_VERIFICATION_RESULTS.md` | PASS |
| Three final user roles and valid assignment roles | Live enum, role counts, zero-invalid assignment checks, and two assignment triggers in verification results | PASS |
| Primary/foreign/unique/check constraints | Live information-schema constraint inventory; 13 foreign keys and feedback rating check | PASS |
| CRUD create/read/update/delete | `database/04_crud_operations.sql`, run successfully in disposable database; insert/update rollback and isolated temporary location delete | PASS |
| Ten meaningful queries, three joins, two aggregates, ordering and subquery | 18-query `database/05_sql_queries.sql`, executed successfully in disposable database | PASS |
| Meaningful index and explanation | `database/06_indexing.sql`; actual EXPLAIN comparison in report, with no unsupported speed claim | PASS |
| COMMIT and ROLLBACK | Disposable multi-table transaction results in `DISPOSABLE_TRANSACTION_TEST_RESULTS.md` | PASS |
| Database-backed dashboard with two charts and a summary table | Refreshed JSON from MySQL plus visually checked genuine desktop capture. Recapture/review mobile after final copy/layout edit | PARTIAL |
| ERD source and PNG/SVG exports | Two matching current editable draw.io files and regenerated PNG/SVG; PNG visually inspected | PASS |
| Final PDF generation and page inspection | Report rebuilt, opened with `pdfinfo`, all 11 pages rendered and visually reviewed | PASS |
| phpMyAdmin evidence screenshots | No active phpMyAdmin session was available | INCOMPLETE |
| Verified two-person identities/contributions | Initiator named; teammate identity remains a placeholder pending confirmation | INCOMPLETE |
