<?php 

include __DIR__ . '/../connect.php';

$usersid = filterRequest("usersid"); 

$stmt = $con->prepare("SELECT * FROM address WHERE address_usersid = ?");
$stmt->execute(array($usersid));

$data = $stmt->fetchAll(PDO::FETCH_ASSOC);

echo json_encode(array(
    "status" => "success",
    "data"   => $data
));