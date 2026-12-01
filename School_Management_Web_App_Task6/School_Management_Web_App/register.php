<?php
require_once __DIR__ . '/config.php';
if (!empty($_SESSION['user_id'])) { header('Location: students.php'); exit; }
$error = '';
if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    verify_csrf();
    $username = trim($_POST['username'] ?? '');
    $email = strtolower(trim($_POST['email'] ?? ''));
    $password = $_POST['password'] ?? '';
    if (!preg_match('/^[A-Za-z0-9_.-]{3,50}$/', $username)) {
        $error = 'Username must be 3–50 characters (letters, numbers, dot, underscore or hyphen).';
    } elseif (!filter_var($email, FILTER_VALIDATE_EMAIL) || strlen($email) > 100) {
        $error = 'Enter a valid email address.';
    } elseif (strlen($password) < 8) {
        $error = 'Password must contain at least 8 characters.';
    } else {
        try {
            $stmt = db()->prepare('INSERT INTO App_User (Username, Email, Password_Hash) VALUES (?, ?, ?)');
            $stmt->execute([$username, $email, password_hash($password, PASSWORD_DEFAULT)]);
            flash('Account created. You can now log in.');
            header('Location: login.php'); exit;
        } catch (PDOException $ex) {
            $error = $ex->getCode() === '23000' ? 'That username or email is already registered.' : 'Registration failed. Check database setup.';
        }
    }
}
?>
<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>Create account</title><link rel="stylesheet" href="style.css"></head>
<body class="auth"><main class="auth-card"><div class="brand">SMS<span>.</span></div><h1>Create account</h1><p class="muted">Register to access the School Management System.</p>
<?php if ($error): ?><div class="alert error"><?=e($error)?></div><?php endif; ?>
<form method="post"><input type="hidden" name="csrf" value="<?=e(csrf_token())?>">
<label>Username</label><input name="username" required minlength="3" maxlength="50" autocomplete="username" value="<?=e($_POST['username'] ?? '')?>">
<label>Email</label><input type="email" name="email" required maxlength="100" autocomplete="email" value="<?=e($_POST['email'] ?? '')?>">
<label>Password</label><input type="password" name="password" required minlength="8" autocomplete="new-password">
<button class="btn full">Create account</button></form><p class="foot">Already registered? <a href="login.php">Log in</a></p></main></body></html>
