<?php
header("Content-Type: application/json; charset=utf-8");

include __DIR__ . '/../../connect.php';
include __DIR__ . '/../../functions.php';

$email    = filterRequest("email");
$password = filterRequest("password");

if (empty($email) || empty($password)) {
    printFailure("EMAIL_OR_PASSWORD_EMPTY");
    exit;
}

// ✅ 1. نبحث عن المستخدم بالإيميل فقط
$stmt = $con->prepare("
    SELECT admin_id, admin_password, admin_approve 
    FROM admin 
    WHERE admin_email = ?
    LIMIT 1
");
$stmt->execute([$email]);

if ($stmt->rowCount() == 0) {
    printFailure("EMAIL_NOT_FOUND");
    exit;
}

$user = $stmt->fetch(PDO::FETCH_ASSOC);

// ✅ 2. التحقق من كلمة المرور بالطريقة الصحيحة
if (!password_verify($password, $user['admin_password'])) {
    printFailure("PASSWORD_INCORRECT");
    exit;
}


// ✅ 3. التحقق من حالة التفعيل
if ($user['admin_approve'] != 1) {

    // توليد كود جديد
    $verifycode = generateVerifyCode(5);

    updateData(
        "admin",
        ["admin_verifycode" => $verifycode],
        "admin_email='$email'",
        false
    );

    // إرسال الكود
    sendEmail(
        $email,
        "Code de vérification - Racines",
        "Votre code de vérification est : <b>$verifycode</b>"
    );

    // نرجع success حتى ينتقل لصفحة التفعيل
    echo json_encode([
        "status" => "success",
        "message" => "ACCOUNT_NOT_APPROVED_NEED_VERIFY",
        "email" => $email
    ]);
    exit;
}


// ✅ 4. جلب كل بيانات المستخدم بعد التأكد
$stmt = $con->prepare("SELECT * FROM admin WHERE admin_id = ?");
$stmt->execute([$user['admin_id']]);
$data = $stmt->fetch(PDO::FETCH_ASSOC);

printSuccess("LOGIN_SUCCESS", ["data" => $data]);

