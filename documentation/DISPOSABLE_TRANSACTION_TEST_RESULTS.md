# Disposable database and transaction test

Executed on 2026-12-23 using MySQL 9.6. The preflight checked `information_schema.schemata` and confirmed `campusfix_transaction_test_codex` did not exist. The test built the seven-component consolidated SQL after replacing its target schema name with the disposable schema. It then ran `database/07_transactions.sql` with the same target-name substitution. The populated `campusfix_db` was not targeted.

## COMMIT result

- Starting state: issue 11 `in_progress`; assignment 14 `assigned`.
- In one transaction, issue 11 was changed to `resolved` and assignment 14 to `completed`.
- After `COMMIT`, both changes persisted. The resolution trigger populated `resolved_at`, and the status-history trigger recorded `in_progress` to `resolved` by user 11.

## ROLLBACK result

- Starting state: issue 12 `in_progress`, priority `high`; assignment 15 `assigned`; two status-history rows.
- In one transaction, the test attempted to set issue 12 to `acknowledged`/`urgent` and assignment 15 to `accepted`.
- After `ROLLBACK`, issue 12 remained `in_progress`/`high`, assignment 15 remained `assigned`, and the history count remained two.

Both multi-table transaction scenarios completed without SQL errors. The complete fresh-install, CRUD, SELECT, indexing, and transaction suite also exited successfully in this disposable database. The database remains available as a disposable test schema; no production records were changed.
