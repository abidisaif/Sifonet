<?php

include __DIR__ . '/../connect.php';

/* =========================
   GET DATA FROM REQUEST
========================= */

$usersid        = filterRequest("usersid");
$addressid      = filterRequest("addressid");
$orderstype     = filterRequest("orderstype");
$pricedelivery  = filterRequest("pricedelivery");
$ordersprice    = filterRequest("ordersprice");
$couponid       = filterRequest("couponid");
$paymentmethod  = filterRequest("paymentmethod");

/* =========================
   DELIVERY
========================= */

if ($orderstype == "1") {
    $pricedelivery = 0;
}

/* =========================
   TOTAL PRICE
========================= */

$discountedProductPrice = (float) $ordersprice;

/* =========================
   CHECK COUPON
========================= */

if ($couponid != "" && $couponid != "0") {

    $now = date("Y-m-d H:i:s");

    $coupon = getOneData(
        "coupon",
        "coupon_id = ? AND coupon_expiredate > ? AND coupon_count > 0",
        [$couponid, $now],
        false
    );

    if ($coupon['count'] > 0) { 
        $couponData = $coupon['data'];
        $coupondiscount = $couponData['coupon_discount'] ?? 0;

        $discountedProductPrice = (float) $ordersprice - ((float) $ordersprice * (float) $coupondiscount / 100);

        $stmt = $con->prepare("
            UPDATE coupon
            SET coupon_count = coupon_count - 1
            WHERE coupon_id = ?
        ");

        $stmt->execute([$couponid]);
    }
}

$totalprice = round($discountedProductPrice + (float) $pricedelivery, 2);

/* =========================
   INSERT ORDER
========================= */

$data = array(
    "orders_usersid"       => $usersid,
    "orders_address"       => $addressid,
    "orders_type"          => $orderstype,
    "orders_pricedelivery" => $pricedelivery,
    "orders_price"         => $ordersprice,
    "orders_coupon"        => $couponid,
    "orders_totalprice"    => $totalprice,
    "orders_paymentmethod" => $paymentmethod
);

$count = insertData("orders", $data, false);

/* =========================
   UPDATE CART
========================= */

if ($count > 0) {

    $orderid = $con->lastInsertId();

    $data = array(
        "cart_orders" => $orderid
    );

    updateData("cart", $data, "cart_usersid = $usersid AND cart_orders = 0", false);

    printSuccess("Order Created", [
        "orderid" => $orderid
    ]);

} else {

    printFailure("Order Failed");
}