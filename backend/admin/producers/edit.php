<?php

include __DIR__ . '/../../connect.php';

$table = "producers";

$id = filterRequest("id");
$name = filterRequest("name");
$namear = filterRequest("namear");
$description = filterRequest("description");
$descar = filterRequest("descar");
$imageold = filterRequest("imageold");

$res = imageUpload("../../upload/producers", "files");

if ($res == "empty") {

    $data = array(
        "producers_name" => $name,
        "producers_name_ar" => $namear,
        "producers_description" => $description,
        "producers_description_ar" => $descar,
    );

} else {

    deleteFile("../../upload/producers", $imageold);

    $data = array(
        "producers_name" => $name,
        "producers_name_ar" => $namear,
        "producers_description" => $description,
        "producers_description_ar" => $descar,
        "producers_image" => $res,
    );

}

updateData($table, $data, "producers_id = $id");

?>