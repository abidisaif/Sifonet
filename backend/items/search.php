<?php

include __DIR__ . '/../connect.php';
include __DIR__ . '/../functions.php';

$search = filterRequest("search");

// في حال البحث فارغ
if (empty($search)) {
    echo json_encode([
        "status" => "fail",
        "message" => "EMPTY_SEARCH"
    ]);
    exit;
}

// 🔎 بحث غير حساس لحالة الأحرف
getAllData(
    "items1view",
    "LOWER(items_name) LIKE LOWER(?) 
     OR LOWER(items_name_ar) LIKE LOWER(?)",
    ["%$search%", "%$search%"]
);
