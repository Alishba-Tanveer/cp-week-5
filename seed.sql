-- ============================================
-- Week 5 - Assignment 1
-- Task Management Domain
-- Seed Data
-- ============================================


-- ============================================
-- C3: USERS
-- Minimum required: 6
-- ============================================

INSERT INTO users (name, email) VALUES
('Alice Johnson', 'alice@example.com'),
('Bob Smith', 'bob@example.com'),
('Carol Davis', 'carol@example.com'),
('David Wilson', 'david@example.com'),
('Emma Brown', 'emma@example.com'),
('Frank Miller', 'frank@example.com');


-- ============================================
-- C3: PROJECTS
-- Minimum required: 3
--
-- Project 3 intentionally has ZERO tasks.
-- ============================================

INSERT INTO projects (name, description) VALUES
(
    'Website Redesign',
    'Redesign the company website and improve user experience.'
),
(
    'Mobile Application',
    'Build a mobile application for customers.'
),
(
    'Future Ideas',
    'Ideas and planning for future projects with no tasks yet.'
);


-- ============================================
-- C3: PROJECT MEMBERS
-- Minimum required: 6
-- Mix of owner/member/viewer roles
-- ============================================

INSERT INTO project_members (user_id, project_id, role) VALUES
(1, 1, 'owner'),
(2, 1, 'member'),
(3, 1, 'viewer'),
(2, 2, 'owner'),
(4, 2, 'member'),
(5, 2, 'viewer');


-- ============================================
-- C3: TAGS
-- Minimum required: 6
-- ============================================

INSERT INTO tags (name) VALUES
('frontend'),
('backend'),
('database'),
('urgent'),
('bug'),
('feature');


-- ============================================
-- C3: TASKS
-- Minimum required: 15
--
-- Special cases:
--
-- 1. Task 4 has assignee_id = NULL
-- 2. Tasks 2, 3 and 13 are overdue
--    and are NOT done
-- 3. Project 3 has zero tasks
-- 4. User 6 has zero assigned tasks
-- ============================================

INSERT INTO tasks (
    project_id,
    assignee_id,
    title,
    description,
    status,
    priority,
    due_date
)
VALUES

(
    1,
    1,
    'Create wireframes',
    'Create initial wireframes for all website pages.',
    'done',
    3,
    '2026-07-01'
),

(
    1,
    2,
    'Build homepage',
    'Develop the main homepage layout and sections.',
    'in_progress',
    5,
    '2026-08-10'
),

(
    1,
    3,
    'Fix navigation bug',
    'Fix the navigation menu issue on mobile devices.',
    'todo',
    4,
    '2026-08-05'
),

(
    1,
    NULL,
    'Review accessibility',
    'Review website accessibility and improve keyboard navigation.',
    'todo',
    3,
    '2026-09-15'
),

(
    1,
    1,
    'Optimize images',
    'Compress and optimize all website images.',
    'done',
    2,
    '2026-07-20'
),

(
    1,
    2,
    'Add contact form',
    'Create and validate the contact form.',
    'in_progress',
    4,
    '2026-08-25'
),

(
    1,
    4,
    'Update footer',
    'Update footer links and company information.',
    'todo',
    1,
    '2026-09-01'
),

(
    1,
    5,
    'Write SEO metadata',
    'Add titles, descriptions and metadata for SEO.',
    'todo',
    2,
    '2026-08-12'
),

(
    2,
    2,
    'Design login screen',
    'Create the mobile login screen design.',
    'done',
    3,
    '2026-07-15'
),

(
    2,
    4,
    'Implement authentication',
    'Implement user authentication for the mobile application.',
    'in_progress',
    5,
    '2026-08-20'
),

(
    2,
    5,
    'Create user profile',
    'Build the user profile screen.',
    'todo',
    3,
    '2026-09-10'
),

(
    2,
    1,
    'Add notifications',
    'Implement push notification support.',
    'todo',
    4,
    '2026-09-20'
),

(
    2,
    3,
    'Fix API error',
    'Investigate and fix the API response error.',
    'in_progress',
    5,
    '2026-08-01'
),

(
    2,
    4,
    'Write API documentation',
    'Document all application API endpoints.',
    'todo',
    2,
    '2026-09-05'
),

(
    2,
    5,
    'Perform final testing',
    'Test the complete mobile application before release.',
    'todo',
    4,
    '2026-10-01'
);


-- ============================================
-- C3: TASK TAGS
-- Minimum required: 20
-- We are inserting 25.
-- ============================================

INSERT INTO task_tags (task_id, tag_id) VALUES
(1, 1),
(1, 6),
(2, 1),
(2, 4),
(3, 5),
(3, 1),
(4, 1),
(4, 6),
(5, 1),
(6, 1),
(6, 6),
(7, 1),
(8, 1),
(8, 4),
(9, 1),
(9, 6),
(10, 2),
(10, 6),
(11, 1),
(12, 6),
(13, 2),
(13, 5),
(14, 2),
(14, 3),
(15, 5);


-- ============================================
-- C3: COMMENTS
-- Minimum required: 10
-- ============================================

INSERT INTO comments (task_id, user_id, content) VALUES
(
    1,
    1,
    'Wireframes are complete and ready for review.'
),
(
    2,
    2,
    'Homepage development is currently in progress.'
),
(
    2,
    1,
    'Please make sure the layout works on mobile screens.'
),
(
    3,
    3,
    'I found the issue in the mobile navigation menu.'
),
(
    4,
    5,
    'Accessibility review should include keyboard testing.'
),
(
    6,
    2,
    'Contact form validation has been started.'
),
(
    9,
    2,
    'Login screen design has been approved.'
),
(
    10,
    4,
    'Authentication flow is being implemented.'
),
(
    13,
    3,
    'The API error happens with invalid response data.'
),
(
    15,
    5,
    'Final testing checklist needs to be completed.'
);