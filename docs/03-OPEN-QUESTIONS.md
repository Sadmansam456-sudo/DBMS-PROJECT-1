# 03 - Open Questions

Answers here decide the schema mapping and the code. Reply with short answers; "your call" is fine.

## Blocking
1. **The SQL file.** It is not in the repo or the upload yet. Please add it as `db/schema.sql`
   (or paste it). Everything below is guessed until we see it.
2. **Dialect.** MySQL/MariaDB (XAMPP), PostgreSQL, or Oracle? Look for `AUTO_INCREMENT`
   (MySQL), `SERIAL` / `GENERATED` (Postgres) or `NUMBER` / `VARCHAR2` (Oracle).

## Scope
3. **Which two roles** should log in? Default plan is Student and Teacher. Does your schema
   suggest others (Parent, Admin, Librarian, Accountant)?
4. **What should each role do?** Default is read marks and attendance for students, enter marks
   and attendance for teachers. Anything the course brief requires (reports, fees, timetable)?
5. **Does the schema already have login data** (username/password columns)? If not, we add
   the `app_users` table from the guide.

## Delivery
6. **Hosted or local?** Local only, or does the marker need a link? (Hosting means about a minute
   wake-up delay on the free tier, and Postgres only.)
7. **Deadline and demo format**: live demo, video, or written report? This sets how much polish is worth it.
8. **Team size and strongest language.** Node is the default; Python (Flask) or PHP (XAMPP) are
   easy swaps if the team prefers them.

## Repo
9. **Can I push directly?** I can prepare commits but need a way to push, or you can copy the
   `docs/` folder and `README.md` in yourself.
