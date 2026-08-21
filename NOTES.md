# Assignment 3 — Indexing, Transactions & Query Plans

## W1 — Index on `tasks.project_id`

Created an index on `tasks.project_id`:

CREATE INDEX idx_tasks_project_id
ON tasks(project_id);

This index helps queries that filter or join tasks using `project_id`.

PostgreSQL does not automatically create an index for a foreign key because a foreign key is a referential-integrity rule, not an indexing requirement.

The index was verified using `\di`.

## W2 — Additional Indexes

### `tasks.assignee_id`

CREATE INDEX idx_tasks_assignee_id
ON tasks(assignee_id);

This index supports queries that filter or join tasks by `assignee_id`.

### `tasks.status`

CREATE INDEX idx_tasks_status
ON tasks(status);

This index supports queries that filter tasks by their status.

### `task_tags.task_id`

CREATE INDEX idx_task_tags_task_id
ON task_tags(task_id);

This index supports lookups and joins between `task_tags` and `tasks`.

Indexes consume storage and add overhead to INSERT, UPDATE, and DELETE operations, so each index was created for a specific query pattern.

## C1 — Multi-Statement Transaction

The transaction reassigns all tasks of a departing user and removes that user's project membership.

BEGIN;

UPDATE tasks
SET assignee_id = 1
WHERE assignee_id = 5;

DELETE FROM project_members
WHERE user_id = 5;

COMMIT;

During the initial successful test, the transaction produced:

UPDATE: 3 rows

DELETE: 1 row

COMMIT: successful

This confirmed that three tasks were reassigned and one project membership row was deleted within the same transaction.

When the final `perf.sql` was executed later, the output was:

UPDATE: 0 rows

DELETE: 0 rows

COMMIT: successful

This happened because the earlier successful transaction had already reassigned the tasks and removed the membership row. Therefore, there were no remaining matching rows during the later repeat execution.

## C2 — Rollback Demonstration

The rollback test checked the task count before and after an update that was intentionally rolled back.

The recorded results were:

Tasks before rollback: 15

Tasks after rollback: 15

The before and after counts were identical.

This demonstrates that `ROLLBACK` discarded the uncommitted update and restored the previous database state.

## C3 — EXPLAIN ANALYZE

Two queries were measured before and after adding their relevant indexes.

Because the seed database contains only 15 tasks, PostgreSQL preferred sequential scans. This is expected because scanning a very small table can be cheaper than using an index.

### Pair 1 — `tasks.project_id`

Query:

SELECT *
FROM tasks
WHERE project_id = 1;

### Before Index

Plan node: Seq Scan on tasks

Cost: 0.00..1.19

Actual rows: 8

Rows removed by filter: 7

Planning time: 0.629 ms

Execution time: 0.112 ms

### After Index

The index was created with:

CREATE INDEX idx_tasks_project_id
ON tasks(project_id);

The resulting plan remained:

Plan node: Seq Scan on tasks

Cost: 0.00..1.19

Actual rows: 8

Rows removed by filter: 7

Planning time: 0.746 ms

Execution time: 0.064 ms

PostgreSQL continued to use a `Seq Scan`.

The estimated cost remained `0.00..1.19`.

Execution time changed from 0.112 ms to 0.064 ms.

The important observation is that creating an index does not guarantee that PostgreSQL will use it. With only 15 rows, a sequential scan was still considered inexpensive.

### Pair 2 — `tasks.assignee_id`

Query:

SELECT *
FROM tasks
WHERE assignee_id = 1;

### Before Index

Plan node: Seq Scan on tasks

Cost: 0.00..1.19

Actual rows: 6

Rows removed by filter: 9

Planning time: 0.385 ms

Execution time: 0.060 ms

### After Index

The index was created with:

CREATE INDEX idx_tasks_assignee_id
ON tasks(assignee_id);

The resulting plan remained:

Plan node: Seq Scan on tasks

Cost: 0.00..1.19

Actual rows: 6

Rows removed by filter: 9

Planning time: 0.549 ms

Execution time: 0.062 ms

PostgreSQL again retained a `Seq Scan`.

The estimated cost remained `0.00..1.19`.

Execution time changed from 0.060 ms to 0.062 ms.

This shows that PostgreSQL may correctly choose a sequential scan when the table is very small.

## X1 — Composite Index

A composite index was created:

CREATE INDEX idx_tasks_project_status
ON tasks(project_id, status);

The column order is `(project_id, status)`.

It supports queries such as:

SELECT *
FROM tasks
WHERE project_id = 1
AND status = 'done';

This works because `project_id` is the leftmost column of the index.

A query using only:

SELECT *
FROM tasks
WHERE status = 'done';

does not benefit from the composite index as effectively because it skips the leftmost column.

This demonstrates the leftmost-prefix rule for B-tree composite indexes.

On the small 15-row table, PostgreSQL continued to prefer sequential scans.

## X2 — Large-Table Performance Test

A temporary table containing 20,000 generated rows was created using `generate_series`.

Rows inserted: 20,000

Each project received approximately 200 rows.

The table was analyzed before the performance test using:

ANALYZE perf_test_tasks;

### Before Index

The following query was tested:

EXPLAIN ANALYZE
SELECT *
FROM perf_test_tasks
WHERE project_id = 50;

Plan node: Seq Scan on perf_test_tasks

Cost: 0.00..558.00

Actual rows: 200

Rows removed by filter: 19800

Execution time: 2.428 ms

The sequential scan examined the complete table and filtered out 19,800 rows.

### After Index

The index was created:

CREATE INDEX idx_perf_test_project_id
ON perf_test_tasks(project_id);

The table was analyzed again:

ANALYZE perf_test_tasks;

The same query then produced:

Plan node: Bitmap Heap Scan on perf_test_tasks

Supporting node: Bitmap Index Scan on idx_perf_test_project_id

Index condition: `(project_id = 50)`

Cost: 5.84..295.15

Actual rows: 200

Execution time: 0.419 ms

The important measurements were:

Cost: 0.00..558.00 → 5.84..295.15

Execution time: 2.428 ms → 0.419 ms

Execution time improved from 2.428 ms to 0.419 ms.

The plan changed from a `Seq Scan` to a `Bitmap Heap Scan` backed by a `Bitmap Index Scan`.

This demonstrates that indexes become much more useful as table size increases.

## X3 — Concurrency and `FOR UPDATE`

Task ID 1 was used for the concurrency experiment.

The initial priority was 3.

### Lost Update

Two transactions can read the same priority value before either transaction commits.

Both sessions can initially observe:

Priority: 3

If both transactions calculate their new value from the same old value, one update can overwrite the other.

Example:

Initial value: 3

Session 1 reads: 3

Session 2 reads: 3

Session 1 writes: 4

Session 2 writes based on the stale value

The result can be 4 instead of the expected 5, meaning one increment was lost.

### Fix Using `FOR UPDATE`

The row was locked using:

BEGIN;

SELECT id, priority
FROM tasks
WHERE id = 1
FOR UPDATE;

The priority was then incremented:

UPDATE tasks
SET priority = priority + 1
WHERE id = 1;

COMMIT;

`FOR UPDATE` locks the selected row until the transaction commits or rolls back.

The second transaction must wait for the first transaction to finish before it can obtain the row lock.

In the successful test:

Initial priority: 3

First transaction: 3 → 4

Second transaction: 4 → 5

Final priority: 5

The final value was 5, demonstrating that both increments were preserved.

## Final Verification

Assignment 3 includes:

* Index on `tasks.project_id`
* Index on `tasks.assignee_id`
* Index on `tasks.status`
* Index on `task_tags.task_id`
* Composite index on `(project_id, status)`
* Multi-statement transaction using `BEGIN` and `COMMIT`
* Rollback demonstration
* Before/after row-count verification
* Two `EXPLAIN ANALYZE` before/after comparisons
* Large-table performance test using 20,000 generated rows
* Composite-index leftmost-prefix demonstration
* Concurrent update demonstration
* `FOR UPDATE` solution for safe concurrent updates

The rollback test confirmed:

Before: 15

After: 15

The large-table performance test demonstrated:

Seq Scan → Bitmap Heap Scan → Bitmap Index Scan

with execution time improving from 2.428 ms to 0.419 ms.

The concurrency test demonstrated that without row locking, concurrent updates can lose an increment, while `FOR UPDATE` serializes access to the row and preserves both increments.