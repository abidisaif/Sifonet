<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json; charset=utf-8");

$dsn = "mysql:host=127.0.0.1;port=3307;dbname=cgqrzvyracines;charset=utf8mb4";
$user = "root";
$pass = "";

$options = [
    PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
    PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC
];

try {
    $con = new PDO($dsn, $user, $pass, $options);
    include_once __DIR__.'/functions.php';

} catch (PDOException $e) {
    echo json_encode([
        "status"  => "failure",
        "message" => "Database Connection Error",
        "error"   => $e->getMessage()
    ]);
    exit;
}
