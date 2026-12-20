<?php 


include __DIR__ . '/../../connect.php';

$id = filterRequest("id"); 
  
getAllData("ordersview", "orders_status = 3 AND orders_delivery = $id");

?>