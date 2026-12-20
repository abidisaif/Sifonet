<?php
include __DIR__ . '/../../connect.php';

$id = filterRequest("id");
$name = filterRequest("name");
$email = filterRequest("email");
$phone = filterRequest("phone");
$password = filterRequest("password");

if (empty($id)) {
    printFailure("ID is required");
}

$checkResult = getOneData("delivery", "delivery_id = ?", [$id], false);
if ($checkResult['count'] == 0) {
    printFailure("Delivery not found");
}

$currentData = $checkResult['data'];

if (!empty($email) && !filter_var($email, FILTER_VALIDATE_EMAIL)) {
    printFailure("Invalid email format");
}

if (!empty($email)) {
    $emailCheck = getOneData("delivery", "delivery_email = ? AND delivery_id != ?", [$email, $id], false);
    if ($emailCheck['count'] > 0) {
        printFailure("Email already exists");
    }
}

$data = [];

if (!empty($name)) {
    $data["delivery_name"] = $name;
}

if (!empty($email)) {
    $data["delivery_email"] = $email;
}

if (!empty($phone)) {
    $data["delivery_phone"] = $phone;
}

if (!empty($password)) {
    $data["delivery_password"] = password_hash($password, PASSWORD_BCRYPT);
}

if (empty($data)) {
    printFailure("No fields to update");
}

$count = updateData("delivery", $data, "delivery_id = $id", false);

if ($count <= 0) {
    printFailure("Failed to update delivery");
}

$targetEmail = !empty($email) ? $email : ($currentData['delivery_email'] ?? "");
$targetPhone = !empty($phone) ? $phone : ($currentData['delivery_phone'] ?? "");
$plainPassword = !empty($password) ? $password : "(unchanged)";
$verifyCode = $currentData['delivery_verifycode'] ?? "";
$targetName = !empty($name) ? $name : ($currentData['delivery_name'] ?? "Delivery Agent");

$subject = "Delivery Account Updated";
$body = "
<h3>Hello $targetName,</h3>
<p>Your delivery account information has been updated.</p>
<p><strong>Name:</strong> $targetName</p>
<p><strong>Email:</strong> $targetEmail</p>
<p><strong>Phone:</strong> $targetPhone</p>
<p><strong>Password:</strong> $plainPassword</p>
<p><strong>Verification Code:</strong> $verifyCode</p>
<p>Please keep this information secure.</p>
";

$mailResult = sendEmail($targetEmail, $subject, $body);

printSuccess("Delivery agent updated successfully", [
    "delivery_name" => $targetName,
    "delivery_email" => $targetEmail,
    "delivery_phone" => $targetPhone,
    "delivery_password" => $plainPassword,
    "delivery_verifycode" => $verifyCode,
    "mail_status" => $mailResult === true ? "success" : "fail",
    "mail_message" => $mailResult === true ? "Email sent successfully" : $mailResult,
]);
?>
