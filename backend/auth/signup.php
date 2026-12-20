<?php
header("Content-Type: application/json; charset=utf-8");

include __DIR__ . '/../connect.php';
include __DIR__ . '/../functions.php';

$username = filterRequest("username");
$password = filterRequest("password");   // ✅ بدون sha1
$email    = filterRequest("email");
$phone    = filterRequest("phone");

// ✅ التحقق من الحقول
if (empty($username) || empty($password) || empty($email) || empty($phone)) {
    printFailure("MISSING_FIELDS");
    exit;
}

// ✅ تشفير آمن وحديث
$hashedPassword = password_hash($password, PASSWORD_DEFAULT);

// ✅ توليد كود التحقق
$verifycode = generateVerifyCode(5);
//
$stmt = $con->prepare("SELECT * FROM users WHERE users_email=? LIMIT 1");
$stmt->execute([$email]);

if ($stmt->rowCount() > 0) {

    $user = $stmt->fetch(PDO::FETCH_ASSOC);

    // ✅ الحساب موجود لكنه غير مفعل
    if ($user['users_approve'] == 0) {

        // توليد كود جديد
        $verifycode = generateVerifyCode(5);

        updateData(
            "users",
            ["users_verifycode" => $verifycode],
            "users_email='$email'",
            false
        );

        // إعادة إرسال الكود
        $mailResult = sendEmail(
            $email,
            "Code de vérification - Racines",
            "Votre code de vérification est : <b>$verifycode</b>"
        );

        if ($mailResult !== true) {
            printFailure("EMAIL_SEND_FAILED");
            exit;
        }

        // نرجع success حتى ينتقل لصفحة verify
        echo json_encode([
            "status" => "success",
            "message" => "ACCOUNT_ALREADY_EXISTS_NOT_VERIFIED",
            "email" => $email
        ]);
        exit;
    }

    // ❌ الحساب موجود ومفعل
    printFailure("PHONE_OR_EMAIL_EXIST");
    exit;
}
//

// ✅ إدخال البيانات
$data = [
    'users_name'       => $username,
    'users_password'   => $hashedPassword,   // ✅ هنا التشفير الصحيح
    'users_email'      => $email,
    'users_phone'      => $phone,
    'users_verifycode' => $verifycode,
    'users_approve'    => 0
];

$inserted = insertData("users", $data, false);

if ($inserted <= 0) {
    printFailure("ERROR_INSERTING_USER");
    exit;
}

// ✅ إرسال كود التفعيل
$subject = "Code de vérification - Racines";
$body    = "Votre code de vérification est : <b>$verifycode</b>";
$result  = sendEmail($email, $subject, $body);

if ($result !== true) {
    $deleteStmt = $con->prepare("DELETE FROM users WHERE users_email = ? AND users_approve = 0");
    $deleteStmt->execute([$email]);
    printFailure("EMAIL_SEND_FAILED");
    exit;
}

// دائما نرجع success + email
echo json_encode([
    "status" => "success",
    "message" => "ACCOUNT_CREATED_NEED_VERIFY",
    "email" => $email
]);
