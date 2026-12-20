<?php
header("Content-Type: application/json; charset=utf-8");

include __DIR__ . '/../../connect.php';
include __DIR__ . '/../../functions.php';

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
$stmt = $con->prepare("SELECT * FROM admin WHERE admin_email=? LIMIT 1");
$stmt->execute([$email]);

if ($stmt->rowCount() > 0) {

    $user = $stmt->fetch(PDO::FETCH_ASSOC);

    // ✅ الحساب موجود لكنه غير مفعل
    if ($user['admin_approve'] == 0) {

        // توليد كود جديد
        $verifycode = generateVerifyCode(5);

        updateData(
            "admin",
            ["admin_verifycode" => $verifycode],
            "admin_email='$email'",
            false
        );

        // إعادة إرسال الكود
        sendEmail(
            $email,
            "Code de vérification - Racines",
            "Votre code de vérification est : <b>$verifycode</b>"
        );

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
    'admin_name'       => $username,
    'admin_password'   => $hashedPassword,   // ✅ هنا التشفير الصحيح
    'admin_email'      => $email,
    'admin_phone'      => $phone,
    'admin_verifycode' => $verifycode,
    'admin_approve'    => 0
];

$inserted = insertData("admin", $data, false);

if ($inserted <= 0) {
    printFailure("ERROR_INSERTING_USER");
    exit;
}

// ✅ إرسال كود التفعيل
$subject = "Code de vérification - Racines";
$body    = "Votre code de vérification est : <b>$verifycode</b>";
$result  = sendEmail($email, $subject, $body);

// نحاول إرسال الإيميل (حتى لو فشل لا نكسر الفلو)
sendEmail($email, $subject, $body);

// دائما نرجع success + email
echo json_encode([
    "status" => "success",
    "message" => "ACCOUNT_CREATED_NEED_VERIFY",
    "email" => $email
]);
