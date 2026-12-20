<?php
include __DIR__ . '/../connect.php';
include __DIR__ . '/../functions.php';

$usersid = filterRequest("usersid");
$itemsid = filterRequest("itemsid");

$stmt = $con->prepare("
    SELECT COUNT(cart_id) 
    FROM cart 
    WHERE cart_usersid = ? 
      AND cart_itemsid = ? 
      AND cart_orders = 0
");
$stmt->execute([$usersid, $itemsid]);

$count = (int) $stmt->fetchColumn();

echo json_encode([
    "status" => "success",
    "data"   => $count
]);
