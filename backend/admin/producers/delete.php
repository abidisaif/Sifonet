<?php

include __DIR__ . '/../../connect.php';

$id = filterRequest("id");
$imagename = filterRequest("imagename");

deleteFile("../../upload/producers", $imagename);

deleteData("producers", "producers_id = $id");

?>