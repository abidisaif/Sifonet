<?php
include __DIR__ . '/../../connect.php';

$id = filterRequest("id");

if (empty($id)) {
    printFailure("ID is required");
}

$checkResult = getOneData("users", "users_id = ?", [$id], false);
if ($checkResult['count'] == 0) {
    printFailure("User not found");
}

deleteData("users", "users_id = ?", [$id], true);
