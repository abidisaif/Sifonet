<?php
include __DIR__ . '/../../connect.php';
header('Content-Type: application/json; charset=UTF-8');

try {
    $sql = "CREATE TABLE IF NOT EXISTS ai_kpi_daily (
        id INT AUTO_INCREMENT PRIMARY KEY,
        day DATE NOT NULL,
        consultations INT DEFAULT 0,
        purchases INT DEFAULT 0,
        carts INT DEFAULT 0,
        open_carts INT DEFAULT 0,
        sold_units INT DEFAULT 0,
        conversion_rate FLOAT DEFAULT 0,
        abandonment_rate FLOAT DEFAULT 0,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        UNIQUE KEY uk_day (day)
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;";

    $con->exec($sql);
    echo json_encode(["status" => "success", "message" => "ai_kpi_daily table ready"]);
} catch (PDOException $e) {
    echo json_encode(["status" => "fail", "message" => $e->getMessage()]);
}
