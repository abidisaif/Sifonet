<?php
include __DIR__ . '/../connect.php';
include __DIR__ . '/../functions.php';

$usersid = filterRequest("usersid");
$itemsid = filterRequest("itemsid");

$stmt = $con->prepare("
    DELETE FROM cart
    WHERE cart_usersid = ?
      AND cart_itemsid = ?
      AND cart_orders = 0
    LIMIT 1
");

$stmt->execute([$usersid, $itemsid]);

if ($stmt->rowCount() > 0) {
    printSuccess("ITEM_REMOVED");
} else {
    printFailure("ITEM_NOT_FOUND");
}
