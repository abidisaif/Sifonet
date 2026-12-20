<?php
include __DIR__ . '/../../connect.php';

$name = filterRequest("name");
$email = filterRequest("email");
$phone = filterRequest("phone");
$password = filterRequest("password");

if (empty($name) || empty($email) || empty($phone) || empty($password)) {
    printFailure("All fields are required");
}

if (!filter_var($email, FILTER_VALIDATE_EMAIL)) {
    printFailure("Invalid email format");
}

$checkResult = getOneData("delivery", "delivery_email = ?", [$email], false);
if ($checkResult['count'] > 0) {
    printFailure("Email already exists");
}

$hashedPassword = password_hash($password, PASSWORD_BCRYPT);
$verifyCode = generateVerifyCode();

$data = [
    "delivery_name" => $name,
    "delivery_email" => $email,
    "delivery_phone" => $phone,
    "delivery_password" => $hashedPassword,
    "delivery_verifycode" => $verifyCode,
    "delivery_approve" => 0,
    "delivery_create" => date('Y-m-d H:i:s')
];

$count = insertData("delivery", $data, false);

if ($count <= 0) {
    printFailure("Failed to add delivery");
}

$subject = "Delivery Account Credentials";
$body = "
<h3>Hello $name,</h3>
<p>Your delivery account has been created.</p>
<p><strong>Email:</strong> $email</p>
<p><strong>Password:</strong> $password</p>
<p><strong>Verification Code:</strong> $verifyCode</p>
<p>Please keep this information secure.</p>
";

$mailResult = sendEmail($email, $subject, $body);

printSuccess("Delivery agent added successfully", [
    "delivery_email" => $email,
    "delivery_password" => $password,
    "delivery_verifycode" => $verifyCode,
    "mail_status" => $mailResult === true ? "success" : "fail",
    "mail_message" => $mailResult === true ? "Email sent successfully" : $mailResult,
]);
?>
