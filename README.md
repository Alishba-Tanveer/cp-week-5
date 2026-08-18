# Week 5 — Assignment 1: Schema & Seed

## Overview

Built the **Task Management database** in PostgreSQL using raw SQL. The assignment covers database schema design, constraints, relationships, seed data, cascading deletes, PostgreSQL ENUMs, and case-insensitive email uniqueness.

## Implemented Requirements

# Required

* Created all **7 tables**:

  * `users`
  * `projects`
  * `project_members`
  * `tasks`
  * `tags`
  * `task_tags`
  * `comments`
* Added primary keys and required `NOT NULL` columns.
* Added `CHECK` constraints for:

  * Task status
  * Task priority `1–5`
  * Project member roles
* Added `UNIQUE` constraints for user emails and tag names.
* Added all foreign keys with appropriate `ON DELETE` behavior.
* Added composite primary keys to:

  * `project_members(user_id, project_id)`
  * `task_tags(task_id, tag_id)`
* Added seed data exceeding all minimum requirements.
* Included required special cases:

  * Unassigned task
  * Overdue incomplete tasks
  * Project with no tasks
  * User with no tasks
* Verified cascade deletion.
* Verified invalid values and duplicate records are rejected.
* Verified both SQL files run successfully on a fresh database.

# Optional Challenges

* Replaced task status `CHECK` with PostgreSQL `ENUM`:

  * `todo`
  * `in_progress`
  * `done`
* Added a case-insensitive unique index on `users.email` using `LOWER(email)`.

# Seed Data

| Table           | Records |
| --------------- | ------: |
| Users           |       6 |
| Projects        |       3 |
| Project Members |       6 |
| Tasks           |      15 |
| Tags            |       6 |
| Task Tags       |      25 |
| Comments        |      10 |

All tables, constraints, relationships, seed data, cascade behavior, ENUM validation, and case-insensitive email uniqueness were verified successfully.

X1 — ENUM: Using a PostgreSQL ENUM gives the database a strongly typed set of allowed task statuses, preventing invalid values at the database level. It also makes the schema more self-documenting because status has an explicit domain type. The main downside is that adding or renaming a status later requires an ALTER TYPE migration instead of simply changing a CHECK expression. This makes frequent status changes more involved in production environments.