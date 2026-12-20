<?php


include __DIR__ . '/../connect.php';


$id = filterRequest("id");


getAllData("myfavorite", "favorite_usersid = ?  ", array($id));
