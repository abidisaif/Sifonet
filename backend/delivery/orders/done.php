<?php

include __DIR__ . '/../../connect.php';

$orderid = filterRequest("ordersid");
$userid  = filterRequest("usersid");

$data = array(
    "orders_status" => 4
);

updateData("orders", $data, "orders_id = $orderid AND orders_status = 3");

// إشعار المستخدم
insertNotify(
    "notification_success",
    "notification_order_delivered",
    $userid
);

// إشعار الإدارة
sendGCM(
    "Order Delivered",
    "The order has been delivered to the customer",
    "services",
    "none",
    "none"
);
