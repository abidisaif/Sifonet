<?php 

include __DIR__ . '/connect.php';

$userid = filterRequest("id") ; 

getAllData(
"notification",
"notification_userid = ?",
array ($userid)

); 

?>