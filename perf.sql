-- W1/W2: Required indexes
DROP INDEX IF EXISTS idx_tasks_project_id;
DROP INDEX IF EXISTS idx_tasks_assignee_id;
DROP INDEX IF EXISTS idx_tasks_status;
DROP INDEX IF EXISTS idx_task_tags_task_id;
DROP INDEX IF EXISTS idx_tasks_project_status;

CREATE INDEX idx_tasks_project_id
ON tasks(project_id);

CREATE INDEX idx_tasks_assignee_id
ON tasks(assignee_id);

CREATE INDEX idx_tasks_status
ON tasks(status);

CREATE INDEX idx_task_tags_task_id
ON task_tags(task_id);

-- X1: Composite index
CREATE INDEX idx_tasks_project_status
ON tasks(project_id, status);

ANALYZE tasks;
ANALYZE task_tags;

-- C1: Reassign tasks and remove membership
BEGIN;

UPDATE tasks
SET assignee_id = (
    SELECT id
    FROM users
    WHERE email = 'alice@example.com'
)
WHERE assignee_id = (
    SELECT id
    FROM users
    WHERE email = 'emma@example.com'
);

DELETE FROM project_members
WHERE user_id = (
    SELECT id
    FROM users
    WHERE email = 'emma@example.com'
);

COMMIT;

-- C2: Rollback test
BEGIN;

SELECT COUNT(*) AS tasks_before_rollback
FROM tasks;

UPDATE tasks
SET status = 'done'
WHERE id = (
    SELECT MIN(id)
    FROM tasks
);

ROLLBACK;

SELECT COUNT(*) AS tasks_after_rollback
FROM tasks;

-- C3/X2: Large table for measurable query-plan comparison
CREATE TEMP TABLE perf_test_tasks
AS
SELECT *
FROM tasks
WITH NO DATA;

INSERT INTO perf_test_tasks (
    id,
    project_id,
    assignee_id,
    title,
    description,
    status,
    priority,
    due_date,
    created_at
)
SELECT
    10000 + g,
    ((g - 1) % 100) + 1,
    ((g - 1) % 6) + 1,
    'Performance test task ' || g,
    'Generated performance test task',
    CASE
        WHEN g % 3 = 0 THEN 'todo'::task_status
        WHEN g % 3 = 1 THEN 'in_progress'::task_status
        ELSE 'done'::task_status
    END,
    CASE
        WHEN g % 3 = 0 THEN 1
        WHEN g % 3 = 1 THEN 3
        ELSE 5
    END,
    CURRENT_DATE + (g % 30),
    CURRENT_TIMESTAMP
FROM generate_series(1, 20000) AS g;

ANALYZE perf_test_tasks;

-- C3: Before index
EXPLAIN ANALYZE
SELECT *
FROM perf_test_tasks
WHERE project_id = 50;

-- C3: Add relevant index
CREATE INDEX idx_perf_test_project_id
ON perf_test_tasks(project_id);

ANALYZE perf_test_tasks;

-- C3: After index
EXPLAIN ANALYZE
SELECT *
FROM perf_test_tasks
WHERE project_id = 50;

-- X1: Composite index behavior
EXPLAIN ANALYZE
SELECT *
FROM perf_test_tasks
WHERE project_id = 50
AND status = 'done'::task_status;

EXPLAIN ANALYZE
SELECT *
FROM perf_test_tasks
WHERE status = 'done'::task_status;

DROP TABLE perf_test_tasks;