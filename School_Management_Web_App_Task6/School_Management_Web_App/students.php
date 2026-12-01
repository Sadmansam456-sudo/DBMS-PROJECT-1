<?php
require_once __DIR__ . '/config.php';
require_login();
$pdo = db();
if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    verify_csrf();
    $action = $_POST['action'] ?? '';
    if ($action === 'delete') {
        $id = filter_var($_POST['student_id'] ?? null, FILTER_VALIDATE_INT);
        if ($id) {
            $stmt = $pdo->prepare('DELETE FROM Student WHERE Student_ID = ?');
            $stmt->execute([$id]);
            flash($stmt->rowCount() ? 'Student deleted.' : 'Student record not found.');
        } else flash('Invalid student ID.', 'error');
        header('Location: students.php'); exit;
    }
    if ($action === 'save') {
        $id = filter_var($_POST['student_id'] ?? null, FILTER_VALIDATE_INT);
        $name = trim($_POST['full_name'] ?? '');
        $dob = $_POST['dob'] ?? '';
        $gender = $_POST['gender'] ?? '';
        $address = trim($_POST['address'] ?? '');
        $guardian = trim($_POST['guardian_name'] ?? '');
        $phone = trim($_POST['guardian_phone'] ?? '');
        $admission = $_POST['admission_date'] ?? '';
        $status = $_POST['status'] ?? 'Active';
        $edit = ($_POST['mode'] ?? '') === 'edit';
        if (!$id || $id < 1 || $name === '' || strlen($name) > 100 ||
            !in_array($gender, ['Male','Female','Other'], true) ||
            $address === '' || strlen($address) > 250 || $guardian === '' ||
            strlen($guardian) > 100 || $phone === '' || strlen($phone) > 20 ||
            !in_array($status, ['Active','Inactive','Graduated'], true) ||
            !valid_date($dob) || !valid_date($admission)) {
            flash('Please complete all fields with valid values.', 'error');
        } else {
            try {
                if ($edit) {
                    $stmt = $pdo->prepare('UPDATE Student SET Full_Name=?, DOB=?, Gender=?, Address=?, Guardian_Name=?, Guardian_Phone=?, Admission_Date=?, Status=? WHERE Student_ID=?');
                    $stmt->execute([$name,$dob,$gender,$address,$guardian,$phone,$admission,$status,$id]);
                    flash('Student information updated.');
                } else {
                    $stmt = $pdo->prepare('INSERT INTO Student (Student_ID, Full_Name, DOB, Gender, Address, Guardian_Name, Guardian_Phone, Admission_Date, Status) VALUES (?,?,?,?,?,?,?,?,?)');
                    $stmt->execute([$id,$name,$dob,$gender,$address,$guardian,$phone,$admission,$status]);
                    flash('Student added successfully.');
                }
            } catch (PDOException $ex) {
                flash($ex->getCode() === '23000' ? 'Student ID already exists.' : 'Could not save student. Check database setup.', 'error');
            }
        }
        header('Location: students.php'); exit;
    }
}
function valid_date(string $v): bool {
    $d = DateTime::createFromFormat('!Y-m-d', $v);
    return $d && $d->format('Y-m-d') === $v;
}
$editStudent = null;
if (isset($_GET['edit'])) {
    $stmt = $pdo->prepare('SELECT * FROM Student WHERE Student_ID=?');
    $stmt->execute([filter_var($_GET['edit'], FILTER_VALIDATE_INT)]);
    $editStudent = $stmt->fetch() ?: null;
}
$q = trim($_GET['q'] ?? '');
if ($q !== '') {
    $stmt = $pdo->prepare('SELECT * FROM Student WHERE CAST(Student_ID AS CHAR) LIKE ? OR Full_Name LIKE ? ORDER BY Student_ID');
    $like = "%$q%"; $stmt->execute([$like,$like]); $students = $stmt->fetchAll();
} else {
    $students = $pdo->query('SELECT * FROM Student ORDER BY Student_ID')->fetchAll();
}
?>
<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>Student Management</title><link rel="stylesheet" href="style.css"></head>
<body><header class="topbar"><a class="brand" href="students.php">SMS<span>.</span></a><div class="user">Signed in as <strong><?=e($_SESSION['username'] ?? '')?></strong> · <a href="logout.php">Log out</a></div></header>
<main class="container"><div class="heading"><div><p class="eyebrow">SCHOOL MANAGEMENT SYSTEM</p><h1>Student records</h1><p class="muted">Create, view, update and delete student information.</p></div><div class="count"><?=count($students)?> <small>records shown</small></div></div>
<?php show_flash(); ?>
<section class="panel"><h2><?=$editStudent ? 'Update student' : 'Add a student'?></h2>
<form method="post" class="student-form"><input type="hidden" name="csrf" value="<?=e(csrf_token())?>"><input type="hidden" name="action" value="save"><input type="hidden" name="mode" value="<?=$editStudent ? 'edit' : 'create'?>">
<div><label>Student ID</label><input type="number" name="student_id" min="1" required value="<?=e((string)($editStudent['Student_ID'] ?? ''))?>" <?=$editStudent ? 'readonly' : ''?>></div>
<div><label>Full name</label><input name="full_name" maxlength="100" required value="<?=e($editStudent['Full_Name'] ?? '')?>"></div>
<div><label>Date of birth</label><input type="date" name="dob" required value="<?=e($editStudent['DOB'] ?? '')?>"></div>
<div><label>Gender</label><select name="gender" required><option value="">Choose</option><?php foreach(['Male','Female','Other'] as $v): ?><option <?=$v===($editStudent['Gender'] ?? '')?'selected':''?>><?=$v?></option><?php endforeach; ?></select></div>
<div class="wide"><label>Address</label><input name="address" maxlength="250" required value="<?=e($editStudent['Address'] ?? '')?>"></div>
<div><label>Guardian name</label><input name="guardian_name" maxlength="100" required value="<?=e($editStudent['Guardian_Name'] ?? '')?>"></div>
<div><label>Guardian phone</label><input name="guardian_phone" maxlength="20" required value="<?=e($editStudent['Guardian_Phone'] ?? '')?>"></div>
<div><label>Admission date</label><input type="date" name="admission_date" required value="<?=e($editStudent['Admission_Date'] ?? '')?>"></div>
<div><label>Status</label><select name="status"><?php foreach(['Active','Inactive','Graduated'] as $v): ?><option <?=$v===($editStudent['Status'] ?? 'Active')?'selected':''?>><?=$v?></option><?php endforeach; ?></select></div>
<div class="form-actions"><button class="btn"><?= $editStudent ? 'Save changes' : 'Add student' ?></button><?php if($editStudent): ?><a class="btn secondary" href="students.php">Cancel</a><?php endif; ?></div>
</form></section>
<section class="panel"><div class="table-head"><h2>All students</h2><form method="get" class="search"><input name="q" placeholder="Search ID or name" value="<?=e($q)?>"><button class="btn secondary">Search</button><?php if($q!==''): ?><a href="students.php">Clear</a><?php endif; ?></form></div>
<div class="table-wrap"><table><thead><tr><th>ID</th><th>Name</th><th>Date of birth</th><th>Gender</th><th>Guardian</th><th>Phone</th><th>Status</th><th>Actions</th></tr></thead><tbody>
<?php foreach($students as $s): ?><tr><td><?=e((string)$s['Student_ID'])?></td><td><strong><?=e($s['Full_Name'])?></strong><small><?=e($s['Address'])?></small></td><td><?=e($s['DOB'])?></td><td><?=e($s['Gender'])?></td><td><?=e($s['Guardian_Name'])?></td><td><?=e($s['Guardian_Phone'])?></td><td><span class="status"><?=e($s['Status'])?></span></td><td class="actions"><a href="students.php?edit=<?=e((string)$s['Student_ID'])?>">Edit</a><form method="post" onsubmit="return confirm('Delete this student record?')"><input type="hidden" name="csrf" value="<?=e(csrf_token())?>"><input type="hidden" name="action" value="delete"><input type="hidden" name="student_id" value="<?=e((string)$s['Student_ID'])?>"><button class="link danger">Delete</button></form></td></tr><?php endforeach; ?>
<?php if(!$students): ?><tr><td colspan="8" class="empty">No student records found.</td></tr><?php endif; ?>
</tbody></table></div></section>
</main></body></html>
