<?php
include __DIR__ . '/../connect.php';
include __DIR__ . '/../functions.php';

$userid = filterRequest("usersid");

/*
|--------------------------------------------------------------------------
| جلب عناصر السلة
|--------------------------------------------------------------------------
*/
$datacart = getAllData(
    "cartview",
    "cart_usersid = ?",
    [$userid],
    false
);

/*
|--------------------------------------------------------------------------
| حساب العدد والمجموع
|--------------------------------------------------------------------------
*/
$stmt = $con->prepare("
    SELECT 
        COALESCE(SUM(itemsprice), 0) AS totalprice,
        COUNT(cart_id) AS totalcount
    FROM cartview
    WHERE cart_usersid = ?
");
$stmt->execute([$userid]);

$countprice = $stmt->fetch(PDO::FETCH_ASSOC);

/*
|--------------------------------------------------------------------------
| إخراج النتيجة (متوافقة مع Flutter)
|--------------------------------------------------------------------------
*/
echo json_encode([
    "status" => "success",
    "datacart" => [
        "status" => "success",
        "data"   => $datacart
    ],
    "countprice" => [
        "totalprice" => (string)($countprice['totalprice'] ?? 0),
        "totalcount" => (string)($countprice['totalcount'] ?? 0),
    ]
]);

