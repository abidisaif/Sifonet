<?php

include __DIR__ . '/../../connect.php';

$couponid = filterRequest("coupon_id");
$name = filterRequest("coupon_name");
$count = filterRequest("coupon_count");
$discount = filterRequest("coupon_discount");
$expiredate = filterRequest("coupon_expiredate");

if ($name === "" || $count === "" || $discount === "" || $expiredate === "") {
    printFailure("All coupon fields are required");
}

$data = [
    "coupon_name" => $name,
    "coupon_count" => $count,
    "coupon_discount" => $discount,
    "coupon_expiredate" => $expiredate,
];

if ($couponid !== "") {
    $data["coupon_id"] = $couponid;
}

insertData("coupon", $data);
