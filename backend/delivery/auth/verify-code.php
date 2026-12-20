<?php
header("Content-Type: application/json; charset=utf-8");

include __DIR__ . '/../../connect.php';

$email = filterRequest("email");
$code  = filterRequest("code");

if (empty($email) || empty($code)) {
    printFailure("EMAIL_OR_CODE_EMPTY");
    exit;
}

$stmt = $con->prepare("SELECT * FROM delivery WHERE delivery_email=? AND delivery_verifycode=?");
$stmt->execute([$email, $code]);

if ($stmt->rowCount() === 0) {
    printFailure("INVALID_EMAIL_OR_CODE");
    exit;
}

$update = updateData(
    "delivery",
    ["delivery_approve" => 1, "delivery_verifycode" => 0],
    "delivery_email='$email' AND delivery_verifycode='$code'",
    false
);

if ($update > 0)
    printSuccess("USER_VERIFIED_SUCCESSFULLY");
else
    printFailure("ERROR_UPDATING_USER_STATUS");

