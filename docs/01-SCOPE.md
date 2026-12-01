# 01 - Scope

## Goal
Turn the course SQL database into a working demo: a backend that talks to the
database and a basic frontend with at least two separate user logins and usage screens.

## Ground rules (from the brief)
- University project. Security and data protection are **not** a priority.
- Database **constraints are a priority** (PK, FK, UNIQUE, NOT NULL, CHECK, DEFAULT).
- Frontend stays basic. No framework needed.
- Data is either hosted briefly for the demo or kept fully local.

## Assumptions (to confirm, see 03-OPEN-QUESTIONS)
- Domain is a school (README says "School DBMS").
- The SQL schema covers roughly: students, teachers, classes, courses, marks, attendance.
- Dialect is not yet known (MySQL, PostgreSQL or Oracle).

## Users and screens (minimum 2 separate logins)
| Role | Login | Screens |
|---|---|---|
| Student | own username | Dashboard: profile, my courses, my marks with percentage, my attendance % per course |
| Teacher | own username | Dashboard: my courses, class roster, enter or edit marks, mark attendance for a date |
| Admin (stretch) | own username | Add or remove students, teachers, courses; summary report |

Both roles share one login page. After login the server sends each role to its own page.

## In scope
- Login page and role-based redirect
- Student read-only screens (joins and aggregates)
- Teacher screens with insert and update (marks and attendance)
- DB constraints doing the validation, with friendly error messages in the UI
- A seed script with demo data and demo accounts
- Local run **and** a short-term hosted option

## Out of scope
- Password hashing, HTTPS hardening, rate limiting, audit trails
- Mobile design, frameworks, automated test suites
- Email, file upload, payments

## DBMS concepts to show in the demo
| Concept | Where it appears |
|---|---|
| Normalization (3NF) | Schema walkthrough |
| PK / FK / UNIQUE / NOT NULL / DEFAULT | Table definitions |
| CHECK constraints | Marks between 0 and max, attendance status values |
| Joins | Student marks and course lists |
| GROUP BY + aggregates | Attendance percentage, class averages |
| View | Attendance summary view |
| Transaction | Saving a whole attendance sheet all-or-nothing |
| Index | Lookups on student and course ids |
| Trigger (stretch) | Log mark changes |

## Architecture
```
Browser (HTML/JS)  --fetch JSON-->  Express API  --SQL-->  Database
  login.html                         /api/login
  student.html                       /api/student/*
  teacher.html                       /api/teacher/*
```

## Stack (proposed)
Node.js + Express, a SQL driver for the chosen dialect, plain HTML/CSS/JS served by
Express. One process serves both API and pages, so there is one thing to run and explain.

## Hosting options
| Option | Good for | Catch |
|---|---|---|
| Local (Docker or local install) | Safest for a live demo, no internet needed | Only on your machine or LAN |
| Render free web service + Render Postgres (Postgres only) | Shareable link for the marker | Free web service sleeps after 15 min idle and takes about a minute to wake; free Postgres expires 30 days after creation (per Render docs, check before relying on it) |

Recommendation: build local first, deploy to Render only if the marker needs a link.

## Milestones
1. Schema loaded and seeded, constraints verified
2. Backend: login plus the two role APIs
3. Frontend: login plus two role pages
4. Polish: error messages, demo accounts, demo script
5. Optional deploy and final write-up
