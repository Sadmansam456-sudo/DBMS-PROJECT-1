# 02 - Build Guide

Written so each step can be explained in one or two sentences during the demo.
Code here is a skeleton. Table and column names follow the *assumed* schema and get
renamed to match the real SQL once `db/schema.sql` is in the repo.

Examples use Node 20+, Express 5 and PostgreSQL (`pg`). If the SQL is MySQL, see the
dialect table at the end.

## Step 0 - Prerequisites
- Node.js 20+ and npm
- The database engine (or Docker)
- Git

## Step 1 - Database
1. Put the course SQL in `db/schema.sql` and load it.
2. Add `db/auth.sql`. It adds logins **without touching your existing tables**:
```sql
CREATE TABLE app_users (
  user_id     SERIAL PRIMARY KEY,
  username    VARCHAR(50) UNIQUE NOT NULL,
  password    VARCHAR(100) NOT NULL,            -- plain text is fine for this project
  role        VARCHAR(10) NOT NULL CHECK (role IN ('student','teacher','admin')),
  student_id  INT UNIQUE REFERENCES students(student_id),
  teacher_id  INT UNIQUE REFERENCES teachers(teacher_id),
  CHECK (
    (role = 'student' AND student_id IS NOT NULL AND teacher_id IS NULL) OR
    (role = 'teacher' AND teacher_id IS NOT NULL AND student_id IS NULL) OR
    (role = 'admin'   AND student_id IS NULL     AND teacher_id IS NULL)
  )
);
```
3. Add `db/seed.sql` with a few students, teachers, courses, marks and demo accounts
   (for example `student1 / demo`, `teacher1 / demo`).
4. **Prove the constraints work**: try inserting a mark above the maximum, a duplicate
   attendance row, and a student with a missing class. Each must fail. Keep these
   statements in `db/constraint-tests.sql` for the demo.

## Step 2 - Project setup
```bash
npm init -y
npm install express@5 pg dotenv cookie-parser
```
`.env`
```
DATABASE_URL=postgres://postgres:postgres@localhost:5432/school
PORT=3000
```

## Step 3 - Database helper
`server/db.js`
```js
const { Pool } = require('pg');
const pool = new Pool({
  connectionString: process.env.DATABASE_URL,
  ssl: process.env.DB_SSL === 'true' ? { rejectUnauthorized: false } : false,
});

const query = (text, params) => pool.query(text, params);

// Run several statements as one all-or-nothing unit.
async function tx(fn) {
  const client = await pool.connect();
  try {
    await client.query('BEGIN');
    const result = await fn(client);
    await client.query('COMMIT');
    return result;
  } catch (err) {
    await client.query('ROLLBACK');
    throw err;
  } finally {
    client.release();
  }
}

module.exports = { query, tx };
```

## Step 4 - Simple login
Sessions are kept in memory. This is fine for a demo (restarting the server logs
everyone out).

`server/auth.js`
```js
const crypto = require('crypto');
const db = require('./db');

const sessions = new Map(); // sessionId -> { role, studentId, teacherId, name }

async function login(req, res) {
  const { username, password } = req.body || {};
  const { rows } = await db.query(
    'SELECT user_id, role, student_id, teacher_id FROM app_users WHERE username = $1 AND password = $2',
    [username, password]
  );
  if (!rows.length) return res.status(401).json({ error: 'Wrong username or password' });

  const u = rows[0];
  const sid = crypto.randomUUID();
  sessions.set(sid, { userId: u.user_id, role: u.role, studentId: u.student_id, teacherId: u.teacher_id });
  res.cookie('sid', sid, { httpOnly: true });
  res.json({ role: u.role });
}

function logout(req, res) {
  sessions.delete(req.cookies.sid);
  res.clearCookie('sid');
  res.json({ ok: true });
}

// Use as: router.use(requireRole('student'))
function requireRole(...roles) {
  return (req, res, next) => {
    const s = sessions.get(req.cookies.sid);
    if (!s) return res.status(401).json({ error: 'Please log in' });
    if (!roles.includes(s.role)) return res.status(403).json({ error: 'Not allowed for your role' });
    req.user = s;
    next();
  };
}

module.exports = { login, logout, requireRole };
```

## Step 5 - Student API (read-only: joins and aggregates)
`server/routes/student.js`
```js
const router = require('express').Router();
const db = require('../db');
const { requireRole } = require('../auth');

router.use(requireRole('student'));

router.get('/marks', async (req, res) => {
  const { rows } = await db.query(
    `SELECT c.course_name, m.exam_type, m.score, m.max_score,
            ROUND(100.0 * m.score / m.max_score, 1) AS percent
       FROM marks m JOIN courses c ON c.course_id = m.course_id
      WHERE m.student_id = $1
      ORDER BY c.course_name, m.exam_type`,
    [req.user.studentId]
  );
  res.json(rows);
});

router.get('/attendance', async (req, res) => {
  const { rows } = await db.query(
    `SELECT c.course_name,
            COUNT(*) AS total,
            COUNT(*) FILTER (WHERE a.status = 'present') AS present,
            ROUND(100.0 * COUNT(*) FILTER (WHERE a.status = 'present') / COUNT(*), 1) AS percent
       FROM attendance a JOIN courses c ON c.course_id = a.course_id
      WHERE a.student_id = $1
      GROUP BY c.course_name`,
    [req.user.studentId]
  );
  res.json(rows);
});

module.exports = router;
```
Talking point: the student id comes from the session, never from the URL, so a student
only ever sees their own rows.

## Step 6 - Teacher API (writes: insert, update, transaction)
`server/routes/teacher.js`
```js
const router = require('express').Router();
const db = require('../db');
const { requireRole } = require('../auth');

router.use(requireRole('teacher'));

router.get('/courses', async (req, res) => {
  const { rows } = await db.query(
    'SELECT course_id, course_name FROM courses WHERE teacher_id = $1 ORDER BY course_name',
    [req.user.teacherId]
  );
  res.json(rows);
});

// Roster of the class for one of this teacher's courses
router.get('/courses/:id/students', async (req, res) => {
  const { rows } = await db.query(
    `SELECT s.student_id, s.roll_no, s.full_name
       FROM courses c JOIN students s ON s.class_id = c.class_id
      WHERE c.course_id = $1 AND c.teacher_id = $2
      ORDER BY s.roll_no`,
    [req.params.id, req.user.teacherId]
  );
  res.json(rows);
});

// Save a whole attendance sheet: either every row is saved or none.
router.post('/courses/:id/attendance', async (req, res) => {
  const { date, entries } = req.body; // entries: [{ student_id, status }]
  await db.tx(async (client) => {
    for (const e of entries) {
      const r = await client.query(
        `INSERT INTO attendance (student_id, course_id, att_date, status)
         SELECT s.student_id, c.course_id, $3::date, $4::text
           FROM courses c JOIN students s ON s.class_id = c.class_id
          WHERE c.course_id = $1 AND c.teacher_id = $2 AND s.student_id = $5
         ON CONFLICT (student_id, course_id, att_date) DO UPDATE SET status = EXCLUDED.status`,
        [req.params.id, req.user.teacherId, date, e.status, e.student_id]
      );
      if (r.rowCount === 0) throw new Error('Student is not in this course');
    }
  });
  res.json({ saved: entries.length });
});

module.exports = router;
```
Marks work the same way: one `INSERT ... ON CONFLICT DO UPDATE` per student. The table's
`CHECK (score >= 0 AND score <= max_score)` rejects bad values, so the API does not need
its own validation.

## Step 7 - Server entry
`server/index.js`
```js
require('dotenv').config();
const express = require('express');
const cookieParser = require('cookie-parser');
const auth = require('./auth');

const app = express();
app.use(express.json());
app.use(cookieParser());
app.use(express.static('public'));

app.post('/api/login', auth.login);
app.post('/api/logout', auth.logout);
app.use('/api/student', require('./routes/student'));
app.use('/api/teacher', require('./routes/teacher'));

// Turn database constraint errors into readable messages
app.use((err, req, res, next) => {
  const map = {
    '23514': 'That value breaks a rule (for example score above the maximum).',
    '23505': 'That record already exists.',
    '23503': 'That refers to something that does not exist.',
    '23502': 'A required field is missing.',
  };
  console.error(err.message);
  res.status(map[err.code] ? 400 : 500).json({ error: map[err.code] || err.message });
});

app.listen(process.env.PORT || 3000, () => console.log('Running on port ' + (process.env.PORT || 3000)));
```
Run with `node server/index.js`.

## Step 8 - Frontend
Three plain pages in `public/`:
- `login.html`: username and password form, `fetch('/api/login')`, then redirect to
  `student.html` or `teacher.html` by the returned role.
- `student.html`: on load, fetch `/api/student/marks` and `/api/student/attendance`,
  render two tables. A 401 sends the user back to the login page.
- `teacher.html`: course dropdown, roster table with a present/absent select per row,
  date picker, and a Save button that posts the sheet. A second form handles marks.

Basic fetch helper used by all pages:
```js
async function api(path, options = {}) {
  const res = await fetch(path, {
    headers: { 'Content-Type': 'application/json' },
    ...options,
    body: options.body ? JSON.stringify(options.body) : undefined,
  });
  if (res.status === 401) location.href = '/login.html';
  const data = await res.json();
  if (!res.ok) throw new Error(data.error);
  return data;
}
```

## Step 9 - Run locally
1. Start the database and load `schema.sql`, `auth.sql`, `seed.sql`.
2. `npm install` then `node server/index.js`.
3. Open `http://localhost:3000/login.html`.
4. Log in as the student account in one browser and the teacher account in a private
   window, so both are visible side by side.

## Step 10 - Optional short-term hosting (Render)
1. Push the repo to GitHub.
2. Render: New > PostgreSQL (free), then load the three SQL files using the external
   connection string with `psql`.
3. Render: New > Web Service from the repo. Build `npm install`, start
   `node server/index.js`.
4. Environment variables: `DATABASE_URL` (the database's connection string),
   `DB_SSL=true`.
5. Open the `onrender.com` URL. Warm it up a few minutes before the demo, because the
   free service sleeps after 15 minutes idle. The free database expires after 30 days.

## Step 11 - Demo script (5 minutes)
1. Show the schema diagram and name the constraints.
2. Run `db/constraint-tests.sql` and show the failures.
3. Log in as a teacher, save attendance, enter a mark above the maximum (rejected).
4. Log in as a student, show marks and attendance percentage updated.
5. Point at the SQL behind each screen (join, GROUP BY, transaction).

## Checklist
- [ ] Schema loads from scratch on an empty database
- [ ] Constraint tests fail as expected
- [ ] Both logins work and land on different pages
- [ ] Student cannot open teacher URLs (403)
- [ ] One transaction demo (bad row in a sheet saves nothing)
- [ ] README has run instructions

## Dialect cheat sheet (if the SQL is not PostgreSQL)
| PostgreSQL | MySQL / MariaDB |
|---|---|
| `SERIAL` | `INT AUTO_INCREMENT` |
| `$1, $2` placeholders (`pg`) | `?` placeholders (`mysql2`) |
| `COUNT(*) FILTER (WHERE x)` | `SUM(x)` or `SUM(CASE WHEN x THEN 1 ELSE 0 END)` |
| `ON CONFLICT (...) DO UPDATE` | `ON DUPLICATE KEY UPDATE` |
| `::date`, `::text` casts | not needed |
Oracle is possible too but needs a different driver and sequences; tell me if that is the case.
