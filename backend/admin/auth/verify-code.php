<?php
header("Content-Type: application/json; charset=utf-8");

include __DIR__ . '/../../connect.php';

$email = filterRequest("email");
$code  = filterRequest("code");

if (empty($email) || empty($code)) {
    printFailure("EMAIL_OR_CODE_EMPTY");
    exit;
}

$stmt = $con->prepare("SELECT * FROM admin WHERE admin_email=? AND admin_verifycode=?");
$stmt->execute([$email, $code]);

if ($stmt->rowCount() === 0) {
    printFailure("INVALID_EMAIL_OR_CODE");
    exit;
}

$update = updateData(
    "admin",
    ["admin_approve" => 1, "admin_verifycode" => 0],
    "admin_email='$email' AND admin_verifycode='$code'",
    false
);

if ($update > 0)
    printSuccess("USER_VERIFIED_SUCCESSFULLY");
else
    printFailure("ERROR_UPDATING_USER_STATUS");

