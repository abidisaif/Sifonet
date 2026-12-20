<?php 

include __DIR__ . '/../connect.php';

$addressid = filterRequest("addressid"); 

deleteData("address" , "address_id  = $addressid"); 
