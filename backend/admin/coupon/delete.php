<?php

include __DIR__ . '/../../connect.php';

$id = filterRequest("coupon_id");

if ($id === "") {
    printFailure("Coupon ID is required");
}

deleteData("coupon", "coupon_id = ?", [$id]);
