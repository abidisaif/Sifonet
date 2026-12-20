<?php

include __DIR__ . '/../connect.php';

$categoryid = filterRequest("id");
$userid     = filterRequest("usersid");

if (empty($categoryid) || $categoryid === "all") {
    $sql = "
    SELECT 
        items1view.*,
        IF(favorite.favorite_id IS NULL, 0, 1) AS favorite,
        (items_price - (items_price * items_discount / 100)) AS itemspricedisount
    FROM items1view
    LEFT JOIN favorite 
    ON favorite.favorite_itemsid = items1view.items_id
    AND favorite.favorite_usersid = ?
    ";

    $stmt = $con->prepare($sql);
    $stmt->execute([$userid]);
} else {
    $sql = "
    SELECT 
        items1view.*,
        IF(favorite.favorite_id IS NULL, 0, 1) AS favorite,
        (items_price - (items_price * items_discount / 100)) AS itemspricedisount
    FROM items1view
    LEFT JOIN favorite 
    ON favorite.favorite_itemsid = items1view.items_id
    AND favorite.favorite_usersid = ?
    WHERE categories_id = ?
    ";

    $stmt = $con->prepare($sql);
    $stmt->execute([$userid, $categoryid]);
}

$data  = $stmt->fetchAll(PDO::FETCH_ASSOC);
$count = count($data);

if ($count > 0) {
    echo json_encode([
        "status" => "success",
        "data"   => $data
    ]);
} else {
    echo json_encode([
        "status" => "failure"
    ]);
}


