<?php 

include __DIR__ . '/../../connect.php';

$couponName = filterRequest("couponname");
$now = date("Y-m-d H:i:s");

getOneData(
    "coupon",
    "coupon_name = ? AND coupon_expiredate > ? AND coupon_count > 0",
    [$couponName, $now]
);

?>
