# School Management Web Application (Task 6)

A PHP + MySQL application implementing the Task 6 requirements:
- User registration (username, email, password)
- Secure login and logout
- Authenticated student management page
- Student CRUD: Create, Read, Update, Delete
- Persistent MySQL storage

## Requirements
- PHP 8.0+ with PDO MySQL enabled
- MySQL 5.7+ / MariaDB
- Apache or another PHP-capable web server

## Setup (XAMPP / cPanel)
1. Upload/extract this folder into your web root (for example `public_html/school-app/`).
2. Open phpMyAdmin and import `schema.sql`.
3. In `config.php`, set `DB_HOST`, `DB_NAME`, `DB_USER`, and `DB_PASS` to the database credentials from your hosting control panel. The default database name is `School`; shared hosting may require a prefixed name such as `account_School`.
4. If you did not create the database user by importing `schema.sql`, create a MySQL user in cPanel and grant it SELECT, INSERT, UPDATE and DELETE privileges on the School database. Use that account in `config.php`.
5. Visit `/school-app/register.php` and create your own account.
6. Log in. You will be redirected to the student management page.

## Included student fields
Student ID, full name, date of birth, gender, address, guardian name, guardian phone, admission date, and status.

## Security included
- Passwords stored using PHP `password_hash()` and checked using `password_verify()`
- PDO prepared statements
- Session ID regeneration after successful login
- CSRF tokens on all state-changing forms
- HTML output escaping
- Authenticated access to student records
- Least-privilege database account guidance

## Notes
- Change the database password in `schema.sql` before creating the application database user, and use the same value in `config.php`.
- Do not expose `config.php` or database credentials in screenshots or public repositories.
- Use HTTPS when deployed publicly.
- The app intentionally does not include teacher, attendance, examination, or fee pages because Task 6 specifically asks for registration, login, and student CRUD.
