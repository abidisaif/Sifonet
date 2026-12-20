<?php 
include __DIR__ . '/../connect.php';

$ordersid = filterRequest("id");

getAllData(
    "ordersdetailsview",
    "cart_orders = ?",
    [$ordersid]
);

?>