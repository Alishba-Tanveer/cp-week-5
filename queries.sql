-- ============================================================
-- Week 5 - Assignment 2
-- Query Set
-- ============================================================


-- ============================================================
-- Q1: Get all tasks for Project 1, ordered by due date
--     ascending, with NULL due dates appearing last.
-- ============================================================

SELECT
    id,
    project_id,
    assignee_id,
    title,
    description,
    status,
    priority,
    due_date,
    created_at
FROM tasks
WHERE project_id = 1
ORDER BY due_date ASC NULLS LAST;


-- ============================================================
-- Q2: Count the number of tasks in each task status.
-- ============================================================

SELECT
    status,
    COUNT(*) AS task_count
FROM tasks
GROUP BY status
ORDER BY status;


-- ============================================================
-- Q3: Show every user with the number of tasks assigned to them,
--     including users who have zero assigned tasks.
-- ============================================================

SELECT
    users.id,
    users.name,
    COUNT(tasks.id) AS task_count
FROM users
LEFT JOIN tasks
    ON tasks.assignee_id = users.id
GROUP BY users.id, users.name
ORDER BY users.id;


-- ============================================================
-- Q4: Get all tasks that carry the 'backend' tag.
-- ============================================================

SELECT
    tasks.id,
    tasks.project_id,
    tasks.assignee_id,
    tasks.title,
    tasks.description,
    tasks.status,
    tasks.priority,
    tasks.due_date,
    tasks.created_at
FROM tasks
JOIN task_tags
    ON task_tags.task_id = tasks.id
JOIN tags
    ON tags.id = task_tags.tag_id
WHERE tags.name = 'backend'
ORDER BY tasks.id;


-- ============================================================
-- Q5: Get all overdue tasks that are not done,
--     together with the name of their assignee.
-- ============================================================

SELECT
    tasks.id,
    tasks.title,
    tasks.due_date,
    tasks.status,
    users.name AS assignee_name
FROM tasks
LEFT JOIN users
    ON users.id = tasks.assignee_id
WHERE tasks.due_date < CURRENT_DATE
  AND tasks.status <> 'done'
ORDER BY tasks.due_date ASC;


-- ============================================================
-- Q6: Find the top 3 users by number of completed (done) tasks.
-- ============================================================

SELECT
    users.id,
    users.name,
    COUNT(tasks.id) AS done_count
FROM users
JOIN tasks
    ON tasks.assignee_id = users.id
WHERE tasks.status = 'done'
GROUP BY users.id, users.name
ORDER BY done_count DESC
LIMIT 3;


-- ============================================================
-- Q7: Find all projects that have no tasks.
-- ============================================================

SELECT
    projects.id,
    projects.name,
    projects.description
FROM projects
WHERE NOT EXISTS (
    SELECT 1
    FROM tasks
    WHERE tasks.project_id = projects.id
)
ORDER BY projects.id;


-- ============================================================
-- Q8: Calculate the average number of tags per task,
--     including tasks that have zero tags.
-- ============================================================

SELECT
    COUNT(task_tags.task_id)::DECIMAL
        / COUNT(DISTINCT tasks.id) AS average_tags_per_task
FROM tasks
LEFT JOIN task_tags
    ON task_tags.task_id = tasks.id;


-- ============================================================
-- Q9: Show every task with its number of comments,
--     including tasks with zero comments, sorted highest first.
-- ============================================================

SELECT
    tasks.id,
    tasks.title,
    COUNT(comments.id) AS comment_count
FROM tasks
LEFT JOIN comments
    ON comments.task_id = tasks.id
GROUP BY tasks.id, tasks.title
ORDER BY comment_count DESC, tasks.id;


-- ============================================================
-- Q10: Show every project member together with the project,
--      user, and their role.
-- ============================================================

SELECT
    projects.id AS project_id,
    projects.name AS project_name,
    users.id AS user_id,
    users.name AS user_name,
    project_members.role
FROM projects
JOIN project_members
    ON project_members.project_id = projects.id
JOIN users
    ON users.id = project_members.user_id
ORDER BY projects.id, users.id;


-- ============================================================
-- OPTIONAL CHALLENGES
-- ============================================================

-- ============================================================
-- X1: Return the top 3 users by completed-task count while 
--     keeping every user tied at third place.
-- ============================================================

WITH user_done_counts AS (
    SELECT
        users.id,
        users.name,
        COUNT(tasks.id) AS done_count
    FROM users
    JOIN tasks
        ON tasks.assignee_id = users.id
    WHERE tasks.status = 'done'
    GROUP BY users.id, users.name
),
ranked_users AS (
    SELECT
        id,
        name,
        done_count,
        RANK() OVER (ORDER BY done_count DESC) AS task_rank
    FROM user_done_counts
)
SELECT
    id,
    name,
    done_count
FROM ranked_users
WHERE task_rank <= 3
ORDER BY done_count DESC, id;


-- ============================================================
-- X2: Return one row per project with a separate column for 
--     each project-member role.
-- ============================================================

SELECT
    projects.id AS project_id,
    projects.name AS project_name,
    COUNT(*) FILTER (
        WHERE project_members.role = 'owner'
    ) AS owners,
    COUNT(*) FILTER (
        WHERE project_members.role = 'admin'
    ) AS admins,
    COUNT(*) FILTER (
        WHERE project_members.role = 'member'
    ) AS members,
    COUNT(*) FILTER (
        WHERE project_members.role = 'viewer'
    ) AS viewers
FROM projects
LEFT JOIN project_members
    ON project_members.project_id = projects.id
GROUP BY projects.id, projects.name
ORDER BY projects.id;