<?php 

include __DIR__ . '/../connect.php';

$id = filterRequest("id") ;  

deleteData("favorite" , "favorite_id = $id"); 
