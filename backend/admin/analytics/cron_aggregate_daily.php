<?php
// Run from CLI or via cron (php cron_aggregate_daily.php)
include __DIR__ . '/../../connect.php';
include __DIR__ . '/../../functions.php';

$targetDay = $argv[1] ?? null; // optional YYYY-MM-DD
if ($targetDay === null) {
    $day = date('Y-m-d', strtotime('-1 day'));
} else {
    $day = $targetDay;
}

$from = $day . ' 00:00:00';
$to = $day . ' 23:59:59';

try {
    // Compute consultations, purchases, carts, open_carts, sold_units
    $sql = "
        SELECT
            COUNT(DISTINCT cart_usersid) AS consultations,
            COUNT(DISTINCT CASE WHEN cart_orders IS NOT NULL AND cart_orders <> 0 THEN cart_orders END) AS purchases,
            COUNT(DISTINCT cart_id) AS carts,
            COUNT(DISTINCT CASE WHEN cart_orders IS NULL OR cart_orders = 0 THEN cart_id END) AS open_carts,
            SUM(COALESCE(od.quantity,1)) AS sold_units
        FROM ordersdetailsview od
        WHERE od.orders_datetime BETWEEN :from AND :to
    ";

    $stmt = $con->prepare($sql);
    $stmt->execute([':from' => $from, ':to' => $to]);
    $row = $stmt->fetch(PDO::FETCH_ASSOC) ?: [];

    $consultations = (int)($row['consultations'] ?? 0);
    $purchases = (int)($row['purchases'] ?? 0);
    $carts = (int)($row['carts'] ?? 0);
    $open_carts = (int)($row['open_carts'] ?? 0);
    $sold_units = (int)($row['sold_units'] ?? 0);

    $conversion = $consultations > 0 ? round(($purchases / $consultations) * 100, 2) : 0.0;
    $abandonment = $carts > 0 ? round((($carts - $purchases) / $carts) * 100, 2) : 0.0;

    // Insert or update
    $upsert = $con->prepare("INSERT INTO ai_kpi_daily (day, consultations, purchases, carts, open_carts, sold_units, conversion_rate, abandonment_rate)
        VALUES (:day, :consultations, :purchases, :carts, :open_carts, :sold_units, :conversion, :abandonment)
        ON DUPLICATE KEY UPDATE
            consultations = VALUES(consultations),
            purchases = VALUES(purchases),
            carts = VALUES(carts),
            open_carts = VALUES(open_carts),
            sold_units = VALUES(sold_units),
            conversion_rate = VALUES(conversion_rate),
            abandonment_rate = VALUES(abandonment_rate)
    ");

    $upsert->execute([
        ':day' => $day,
        ':consultations' => $consultations,
        ':purchases' => $purchases,
        ':carts' => $carts,
        ':open_carts' => $open_carts,
        ':sold_units' => $sold_units,
        ':conversion' => $conversion,
        ':abandonment' => $abandonment,
    ]);

    echo json_encode([
        'status' => 'success',
        'day' => $day,
        'consultations' => $consultations,
        'purchases' => $purchases,
        'carts' => $carts,
        'sold_units' => $sold_units,
        'conversion' => $conversion,
        'abandonment' => $abandonment,
    ]);
} catch (Throwable $e) {
    echo json_encode(['status' => 'fail', 'message' => $e->getMessage()]);
}
