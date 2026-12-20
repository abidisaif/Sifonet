<?php

include __DIR__ . '/../connect.php';

$userid = filterRequest("id");

getAllData(
    "ordersview",
    "orders_usersid = ? AND orders_status != 4",
    [$userid]
);

?>