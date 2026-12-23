# CampusFix Requirements Analysis

## Project context

CampusFix is a University of The Gambia Database Systems II project. It models the reporting and resolution of maintenance and facilities issues across campus locations. This implementation is a relational database and static reporting dashboard, not a production ticketing application or authentication service.

## Problem statement

Facilities reports can be difficult to coordinate when their descriptions, locations, ownership and progress are scattered across informal channels. CampusFix provides structured records so a report can be classified, assigned to maintenance staff, tracked through status changes and reviewed after resolution.

## Objectives

1. Store campus departments, users, locations, categories and reported issues in related tables.
2. Preserve assignments and discussion as historical records.
3. Track status transitions with database-generated history.
4. Enforce valid user roles, referential integrity, one active assignment per issue, reporter-owned feedback and rating limits.
5. Demonstrate CRUD, joins, aggregates, subqueries, indexing and transaction behavior.
6. Summarize actual database records in a static dashboard.

## User groups

- Students can report issues and provide feedback on their own resolved issues.
- Administrators can create maintenance assignments and may report campus issues.
- Maintenance staff receive assignments and contribute progress notes.

The schema stores user roles and names. Authentication, authorization APIs, password handling, notification delivery and mobile clients are outside this coursework implementation.

## Functional requirements

- Maintain departments, users, locations and issue categories.
- Create issues with a reporter, location, category, priority, status and timestamps.
- Assign a maintenance worker by an administrator and retain completed/cancelled assignments.
- Record comments and status history.
- Permit one feedback record per resolved issue, submitted by the original reporter, with a rating from 1 to 5.
- Provide operational queries and summary metrics.

## Data and integrity requirements

- Use nine interconnected InnoDB tables and foreign keys with RESTRICT deletion/update rules.
- Use controlled ENUM values for roles, priority, status, assignment state and location type.
- Use unique keys for emails, department/category names and codes, location identity, one active assignment per issue, and one feedback row per issue.
- Use triggers to validate assignment roles, protect historical roles and terminal assignments, block user deletion, set resolution timestamps, create status history and enforce resolved-only feedback.

## Quality requirements

- Sample records are synthetic and use reserved `.example` email addresses.
- SQL scripts use explicit insert columns and preserve foreign-key constraints.
- The dashboard reads a snapshot exported from the local database and contains no credentials.
- Reports distinguish measured results from design expectations and list missing manual evidence.

## Scope boundaries

This project demonstrates data modeling and database operations. It does not implement production identity verification, access control at an API boundary, real student accounts, live synchronization, or an online dashboard backend.
