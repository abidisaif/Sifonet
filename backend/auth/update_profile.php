<?php
header("Content-Type: application/json; charset=utf-8");

include __DIR__ . '/../connect.php';
include __DIR__ . '/../functions.php';

$id       = filterRequest("id");
$username = filterRequest("username");
$email    = filterRequest("email");
$phone    = filterRequest("phone");

if (empty($id) || empty($username) || empty($email) || empty($phone)) {
    printFailure("MISSING_FIELDS");
    exit;
}

if (!filter_var($email, FILTER_VALIDATE_EMAIL)) {
    printFailure("INVALID_EMAIL_FORMAT");
    exit;
}

$currentUser = getOneData("users", "users_id = ?", [$id], false);
if ($currentUser['count'] == 0) {
    printFailure("USER_NOT_FOUND");
    exit;
}

$emailCheck = getOneData(
    "users",
    "users_email = ? AND users_id != ?",
    [$email, $id],
    false
);

if ($emailCheck['count'] > 0) {
    printFailure("EMAIL_ALREADY_EXISTS");
    exit;
}

$data = [
    "users_name" => $username,
    "users_email" => $email,
    "users_phone" => $phone,
];

$count = updateData("users", $data, "users_id = $id", false);

if ($count <= 0) {
    printFailure("ERROR_UPDATING_USER");
    exit;
}

$updatedUser = getOneData("users", "users_id = ?", [$id], false);

printSuccess("USER_UPDATED_SUCCESSFULLY", ["data" => $updatedUser['data']]);