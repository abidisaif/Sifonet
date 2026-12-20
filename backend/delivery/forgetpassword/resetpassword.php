<?php
header("Content-Type: application/json; charset=utf-8");

include __DIR__ . '/../../connect.php';
include __DIR__ . '/../../functions.php';


$email       = filterRequest("email");
$newPassword = filterRequest("password");

if (empty($email) || empty($newPassword)) {
    printFailure("EMAIL_OR_PASSWORD_EMPTY");
    exit;
}

// ✅ تشفير كلمة المرور
$hashedPassword = password_hash($newPassword, PASSWORD_DEFAULT);

// ✅ تحديث كلمة المرور فقط بدون المساس بحالة التفعيل
$stmt = $con->prepare("
    UPDATE delivery 
    SET delivery_password = ? 
    WHERE delivery_email = ?
      AND delivery_approve = 1
");
$stmt->execute([$hashedPassword, $email]);

if ($stmt->rowCount() > 0) {
    printSuccess("PASSWORD_RESET_SUCCESSFULLY");
} else {
    printFailure("ERROR_UPDATING_PASSWORD");
}
