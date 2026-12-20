<?php

include __DIR__ . '/connect.php';

$id      = filterRequest("id");
$rating  = filterRequest("rating");
$comment = filterRequest("comment");

if($id == "" || $rating == ""){
    echo json_encode(array("status" => "fail", "message" => "Missing Data"));
    exit;
}

$data = array(
    "orders_noterating" => $comment,
    "orders_rating"     => $rating
);

updateData("orders", $data, "orders_id = $id");