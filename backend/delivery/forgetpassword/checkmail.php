<?php
header("Content-Type: application/json; charset=utf-8");

include __DIR__ . '/../../connect.php';
include __DIR__ . '/../../functions.php';;


$email = filterRequest("email");

if (empty($email)) {
    printFailure("EMAIL_EMPTY");
    exit;
}

// التأكد من وجود المستخدم
$stmt = $con->prepare("SELECT delivery_id FROM delivery WHERE delivery_email=? LIMIT 1");
$stmt->execute([$email]);

if ($stmt->rowCount() == 0) {
    printFailure("EMAIL_NOT_FOUND");
    exit;
}

// توليد كود
$verifyCode = generateVerifyCode(5);

// تخزين الكود
updateData(
    "delivery",
    ["delivery_verifycode" => $verifyCode],
    "delivery_email='$email'",
    false
);

// محاولة إرسال الإيميل (بدون شرط)
$subject = "Password Reset Code";
$body    = "Your verification code is: <b>$verifyCode</b>";
sendEmail($email, $subject, $body);

// ✅ دائمًا success طالما الكود في DB
printSuccess("VERIFY_CODE_CREATED", ["email" => $email]);

