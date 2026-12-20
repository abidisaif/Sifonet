<?php
include __DIR__ . '/../../connect.php';

$id = filterRequest("id");

if (empty($id)) {
    printFailure("ID is required");
}

$checkResult = getOneData("delivery", "delivery_id = ?", [$id], false);
if ($checkResult['count'] == 0) {
    printFailure("Delivery not found");
}

deleteData("delivery", "delivery_id = ?", [$id], true);
?>
