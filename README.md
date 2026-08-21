# Week 5 — Assignment 3

## Indexing, Transactions & Query Plans

This assignment focuses on improving PostgreSQL query performance and maintaining data consistency using transactions and row locking.

### Completed

* Created indexes for frequently queried columns.
* Added a composite `(project_id, status)` index.
* Implemented a multi-statement transaction.
* Demonstrated `ROLLBACK`.
* Used `EXPLAIN ANALYZE` to compare query plans.
* Performed a 20,000-row performance test.
* Demonstrated concurrent updates using `FOR UPDATE`.