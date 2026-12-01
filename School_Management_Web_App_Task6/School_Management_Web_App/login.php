<?php
require_once __DIR__ . '/config.php';
if (!empty($_SESSION['user_id'])) { header('Location: students.php'); exit; }
$error = '';
if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    verify_csrf();
    $identity = trim($_POST['identity'] ?? '');
    $password = $_POST['password'] ?? '';
    $stmt = db()->prepare('SELECT User_ID, Username, Email, Password_Hash FROM App_User WHERE Email = ? OR Username = ? LIMIT 1');
    $stmt->execute([$identity, $identity]);
    $user = $stmt->fetch();
    if ($user && password_verify($password, $user['Password_Hash'])) {
        session_regenerate_id(true);
        $_SESSION['user_id'] = (int)$user['User_ID'];
        $_SESSION['username'] = $user['Username'];
        header('Location: students.php'); exit;
    }
    $error = 'Incorrect username/email or password.';
}
?>
<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>Log in</title><link rel="stylesheet" href="style.css"></head>
<body class="auth"><main class="auth-card"><div class="brand">SMS<span>.</span></div><h1>Welcome back</h1><p class="muted">Log in to manage student records.</p>
<?php show_flash(); ?><?php if ($error): ?><div class="alert error"><?=e($error)?></div><?php endif; ?>
<form method="post"><input type="hidden" name="csrf" value="<?=e(csrf_token())?>">
<label>Username or email</label><input name="identity" required autocomplete="username" value="<?=e($_POST['identity'] ?? '')?>">
<label>Password</label><input type="password" name="password" required autocomplete="current-password">
<button class="btn full">Log in</button></form><p class="foot">New user? <a href="register.php">Create an account</a></p></main></body></html>
