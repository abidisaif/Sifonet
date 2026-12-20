<?php
include __DIR__ . '/../connect.php';
include __DIR__ . '/../functions.php';

$usersid = filterRequest("usersid");
$itemsid = filterRequest("itemsid");

$result = getOneData(
    "cart",
    "cart_usersid = ? AND cart_itemsid = ? AND cart_orders = 0",
    [$usersid, $itemsid],
    false
);

insertData("cart", [
    "cart_usersid" => $usersid,
    "cart_itemsid" => $itemsid,
    "cart_orders"  => 0
], false);

printSuccess("ITEM_ADDED_TO_CART");

