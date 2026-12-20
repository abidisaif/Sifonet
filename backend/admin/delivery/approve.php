<?php
include __DIR__ . '/../../connect.php';

$id = filterRequest("id");
$approve = filterRequest("approve");

if (empty($id)) {
    printFailure("ID is required");
}

if (empty($approve)) {
    $approve = 1;
}

if (!in_array($approve, [0, 1, '0', '1'])) {
    printFailure("Invalid approve value. Must be 0 or 1");
}

$checkResult = getOneData("delivery", "delivery_id = ?", [$id], false);
if ($checkResult['count'] == 0) {
    printFailure("Delivery not found");
}

$data = ["delivery_approve" => $approve];
updateData("delivery", $data, "delivery_id = $id", true);
?>
