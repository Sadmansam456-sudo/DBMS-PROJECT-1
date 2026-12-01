# DBMS-PROJECT-1
School DBMS (CSE303) course project.

A small web app on top of the project's SQL database: a Node/Express backend,
a plain HTML/JS frontend, and **two separate end-user logins** (Student and Teacher),
each with its own screens.

## Status
| Phase | State |
|---|---|
| Scope and planning | Done, see `docs/01-SCOPE.md` |
| Build guide | Draft, see `docs/02-BUILD-GUIDE.md` |
| SQL schema | Waiting: not yet in the repo (`db/schema.sql`) |
| Backend / frontend code | Starts once the schema is in |
| Open questions | See `docs/03-OPEN-QUESTIONS.md` |

## Docs
1. [Scope](docs/01-SCOPE.md): what is in and out, roles, screens, DBMS concepts shown
2. [Build guide](docs/02-BUILD-GUIDE.md): step by step, written to be easy to explain
3. [Open questions](docs/03-OPEN-QUESTIONS.md): what we need decided before coding

## Planned layout
```
db/        schema.sql, auth.sql, seed.sql
server/    index.js, db.js, auth.js, routes/
public/    login.html, student.html, teacher.html, js/, css/
docs/
```
