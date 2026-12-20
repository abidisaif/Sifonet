<?php

include __DIR__ . '/../../connect.php';
header("Content-Type: application/json; charset=UTF-8");

function findExistingColumn(PDO $con, string $table, array $candidates): ?string
{
    $stmt = $con->prepare("SHOW COLUMNS FROM `$table`");
    $stmt->execute();
    $columns = $stmt->fetchAll(PDO::FETCH_COLUMN, 0);

    if (!is_array($columns)) {
        return null;
    }

    $lookup = array_flip($columns);
    foreach ($candidates as $column) {
        if (isset($lookup[$column])) {
            return $column;
        }
    }

    return null;
}

$period = isset($_POST["period"]) ? trim($_POST["period"]) : "30d";
$days = 30;
if ($period === "7d") $days = 7;
if ($period === "1d" || $period === "24h") $days = 1;
if ($period === "90d") $days = 90;

$fromDate = date("Y-m-d H:i:s", strtotime("-$days days"));

try {
    $ordersDateColumn = findExistingColumn($con, 'ordersdetailsview', [
        'orders_datetime',
        'cart_datetime',
        'datetime',
        'items_date'
    ]);

    $dateWhere = "";
    $params = [];
    if ($ordersDateColumn !== null) {
        $dateWhere = " WHERE `$ordersDateColumn` >= :fromDate ";
        $params[":fromDate"] = $fromDate;
    }

    $sql = "SELECT
              COUNT(DISTINCT cart_usersid) AS consultations,
              COUNT(DISTINCT CASE
                  WHEN cart_orders IS NOT NULL AND cart_orders <> 0 THEN cart_orders
              END) AS achats,
              COUNT(DISTINCT cart_id) AS paniers
            FROM ordersdetailsview
            $dateWhere";

    $stmt = $con->prepare($sql);
    $stmt->execute($params);
    $row = $stmt->fetch(PDO::FETCH_ASSOC);

    $consultations = (int)($row["consultations"] ?? 0);
    $achats = (int)($row["achats"] ?? 0);
    $paniers = (int)($row["paniers"] ?? 0);

    // abandoned after 24h:
    // نحسب فقط السلات المفتوحة (cart_orders = 0) الأقدم من 24 ساعة
    // وإذا يوجد عمود تاريخ في cart نطبّق عليه فلترة الفترة المختارة
    $cartDateColumn = findExistingColumn($con, 'cart', [
        'cart_datetime',
        'cart_created_at',
        'created_at',
        'datetime'
    ]);

    if ($cartDateColumn !== null) {
        $abandonedSql = "
            SELECT COUNT(DISTINCT cart_id) AS abandoned_older_24h
            FROM cart
            WHERE cart_orders = 0
              AND `$cartDateColumn` <= DATE_SUB(NOW(), INTERVAL 24 HOUR)
              AND `$cartDateColumn` >= :fromDate
        ";

        $abandonedStmt = $con->prepare($abandonedSql);
        $abandonedStmt->execute([":fromDate" => $fromDate]);
        $abandonedRow = $abandonedStmt->fetch(PDO::FETCH_ASSOC);
        $abandonedOlder24h = (int)($abandonedRow['abandoned_older_24h'] ?? 0);

        // نجعل paniers = achats + abandoned_older_24h
        // لكي يصبح (paniers - achats) = abandoned_older_24h فعلياً
        $paniers = $achats + $abandonedOlder24h;
    }

    // top selling (للـ insights)
    $topStmt = $con->prepare("
        SELECT items_id, items_name, countitems
        FROM itemstopselling
        ORDER BY countitems DESC
        LIMIT 5
    ");
    $topStmt->execute();
    $top = $topStmt->fetchAll(PDO::FETCH_ASSOC);

    // top active orders
    $detailsDateWhere = "";
    if ($ordersDateColumn !== null) {
        $detailsDateWhere = " AND odv.`$ordersDateColumn` >= :fromDate ";
    }

    $topOrdersSql = "
        SELECT
            odv.cart_orders AS orders_id,
            COUNT(*) AS activity,
            COUNT(*) AS count
        FROM ordersdetailsview odv
        WHERE odv.cart_orders IS NOT NULL
          AND odv.cart_orders <> 0
          $detailsDateWhere
        GROUP BY odv.cart_orders
        ORDER BY activity DESC
        LIMIT 5
    ";
    $topOrdersStmt = $con->prepare($topOrdersSql);
    $topOrdersStmt->execute($ordersDateColumn !== null ? [":fromDate" => $fromDate] : []);
    $topOrders = $topOrdersStmt->fetchAll(PDO::FETCH_ASSOC);

    // top active users
    $topUsersSql = "
        SELECT
            odv.cart_usersid AS users_id,
            COALESCE(u.users_name, CONCAT('User #', odv.cart_usersid)) AS users_name,
            COALESCE(u.users_email, '') AS users_email,
            COUNT(DISTINCT CASE
                WHEN odv.cart_orders IS NOT NULL AND odv.cart_orders <> 0 THEN odv.cart_orders
            END) AS orders_count,
            COUNT(*) AS activity
        FROM ordersdetailsview odv
        LEFT JOIN users u ON u.users_id = odv.cart_usersid
        WHERE odv.cart_usersid IS NOT NULL
          $detailsDateWhere
        GROUP BY odv.cart_usersid, u.users_name, u.users_email
        ORDER BY orders_count DESC, activity DESC
        LIMIT 5
    ";
    $topUsersStmt = $con->prepare($topUsersSql);
    $topUsersStmt->execute($ordersDateColumn !== null ? [":fromDate" => $fromDate] : []);
    $topUsers = $topUsersStmt->fetchAll(PDO::FETCH_ASSOC);

    // top active delivery agents
    $ordersTableDateColumn = findExistingColumn($con, 'orders', [
        'orders_datetime',
        'orders_date',
        'created_at',
        'datetime'
    ]);

    $ordersDateWhere = "";
    if ($ordersTableDateColumn !== null) {
        $ordersDateWhere = " AND o.`$ordersTableDateColumn` >= :fromDate ";
    }

    $topDeliverySql = "
        SELECT
            o.orders_delivery AS delivery_id,
            COALESCE(d.delivery_name, CONCAT('Delivery #', o.orders_delivery)) AS delivery_name,
            COALESCE(d.delivery_email, '') AS delivery_email,
            COUNT(*) AS deliveries_count,
            COUNT(*) AS activity
        FROM orders o
        LEFT JOIN delivery d ON d.delivery_id = o.orders_delivery
        WHERE o.orders_delivery IS NOT NULL
          AND o.orders_delivery <> 0
          AND o.orders_status IN (3, 4)
          $ordersDateWhere
        GROUP BY o.orders_delivery, d.delivery_name, d.delivery_email
        ORDER BY deliveries_count DESC, activity DESC
        LIMIT 5
    ";
    $topDeliveryStmt = $con->prepare($topDeliverySql);
    $topDeliveryStmt->execute($ordersTableDateColumn !== null ? [":fromDate" => $fromDate] : []);
    $topDelivery = $topDeliveryStmt->fetchAll(PDO::FETCH_ASSOC);

    // top active local producers
    $producerIdColumn = findExistingColumn($con, 'ordersdetailsview', [
        'producers_id',
        'producer_id',
        'items_producerid',
        'items_producersid',
        'items_producer',
        'items_producers'
    ]);

    $producerNameColumn = findExistingColumn($con, 'ordersdetailsview', [
        'producers_name',
        'producer_name',
        'items_producer_name',
        'items_producers_name'
    ]);

    $topProducers = [];
    if ($producerIdColumn !== null || $producerNameColumn !== null) {
        $producerIdExpr = $producerIdColumn !== null
            ? "odv.`$producerIdColumn`"
            : "odv.`$producerNameColumn`";

        $producerNameExpr = $producerNameColumn !== null
            ? "odv.`$producerNameColumn`"
            : "CONCAT('Producer #', odv.`$producerIdColumn`)";

        $topProducersSql = "
            SELECT
                $producerIdExpr AS producers_id,
                $producerNameExpr AS producers_name,
                COUNT(DISTINCT CASE
                    WHEN odv.cart_orders IS NOT NULL AND odv.cart_orders <> 0 THEN odv.cart_orders
                END) AS orders_count,
                COUNT(*) AS activity,
                COUNT(*) AS count
            FROM ordersdetailsview odv
            WHERE ($producerIdExpr IS NOT NULL AND $producerIdExpr <> 0 AND $producerIdExpr <> '')
               OR ($producerNameExpr IS NOT NULL AND $producerNameExpr <> '')
              $detailsDateWhere
            GROUP BY $producerIdExpr, $producerNameExpr
            ORDER BY orders_count DESC, activity DESC
            LIMIT 5
        ";

        $topProducersStmt = $con->prepare($topProducersSql);
        $topProducersStmt->execute($ordersDateColumn !== null ? [":fromDate" => $fromDate] : []);
        $topProducers = $topProducersStmt->fetchAll(PDO::FETCH_ASSOC);
    }

    echo json_encode([
        "status" => "success",
        "data" => [
            "consultations" => $consultations,
            "achats" => $achats,
            "paniers" => $paniers
        ],
        "insights" => [
            "top_selling" => $top,
            "top_orders" => $topOrders,
            "top_users" => $topUsers,
            "top_delivery" => $topDelivery,
            "top_producers" => $topProducers
        ]
    ]);
} catch (Throwable $e) {
    echo json_encode([
        "status" => "failure",
        "message" => "server error"
    ]);
}