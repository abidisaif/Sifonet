<?php
header("Content-Type: application/json; charset=utf-8");

include __DIR__ . '/../connect.php';
include __DIR__ . '/../functions.php';

$email = filterRequest("email");

if (empty($email)) {
    printFailure("EMAIL_EMPTY");
    exit;
}

// التأكد من وجود المستخدم
$stmt = $con->prepare("SELECT users_id FROM users WHERE users_email=? LIMIT 1");
$stmt->execute([$email]);

if ($stmt->rowCount() == 0) {
    printFailure("EMAIL_NOT_FOUND");
    exit;
}

// توليد كود جديد
$verifyCode = generateVerifyCode(5);

// تحديث الكود
updateData(
    "users",
    ["users_verifycode" => $verifyCode],
    "users_email='$email'",
    false
);

// إرسال الإيميل (بدون شرط)
$subject = "Verification Code";
$body    = "Your verification code is: <b>$verifyCode</b>";
sendEmail($email, $subject, $body);

// ✅ نجاح دائم
printSuccess("CODE_RESENT");
