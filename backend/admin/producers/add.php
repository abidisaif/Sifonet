<?php

include __DIR__ . '/../../connect.php';

$msgError = array();

$table = "producers";

$name = filterRequest("name");
$namear = filterRequest("namear");
$description = filterRequest("description");
$descar = filterRequest("descar");
$datenow = filterRequest("datenow");

if (trim($name) === '' || trim($namear) === '') {
    printFailure("MISSING_DATA");
    exit;
}

$imagename = imageUpload("../../upload/producers", "files");

$data = array(
    "producers_name" => $name,
    "producers_name_ar" => $namear,
    "producers_description" => $description,
    "producers_description_ar" => $descar,
    "producers_image" => $imagename,
    "producers_datetime" => $datenow
);

insertData($table, $data);

?>