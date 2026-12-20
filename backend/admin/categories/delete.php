<?php

include __DIR__ . '/../../connect.php';

$id = filterRequest("id") ; 

$imagename = filterRequest("imagename") ; 

deleteFile( "../../upload/categories", $imagename) ; 

deleteData("categories" , "categories_id = $id ") ; 