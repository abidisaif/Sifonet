<?php 

include __DIR__ . '/../connect.php'; 

$usersid = filterRequest("usersid"); 
$itemsid = filterRequest("itemsid"); 

$data = array(
    "favorite_usersid" => $usersid, 
    "favorite_itemsid" => $itemsid
);

insertData("favorite", $data);
