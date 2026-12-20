<?php
header("Content-Type: application/json; charset=utf-8");

include __DIR__ . '/../connect.php';
include __DIR__ . '/../functions.php';

$email = filterRequest("email");
$code  = filterRequest("code");

if (empty($email) || empty($code)) {
    printFailure("EMAIL_OR_CODE_EMPTY");
    exit;
}

// ✅ التحقق من الكود والبريد معًا
$stmt = $con->prepare("
    SELECT users_id 
    FROM users 
    WHERE users_email = ? 
      AND users_verifycode = ?
    LIMIT 1
");
$stmt->execute([$email, $code]);

if ($stmt->rowCount() == 0) {
    printFailure("INVALID_CODE");
    exit;
}

// ✅ تصفير كود التحقق فقط (بدون المساس بحالة التفعيل)
$update = updateData(
    "users",
    ["users_verifycode" => 0],
    "users_email = '$email'",
    false
);

if ($update > 0) {
    printSuccess("CODE_VERIFIED");
} else {
    printFailure("UPDATE_ERROR");
}
