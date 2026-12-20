<?php
include __DIR__ . '/../../connect.php';

function countTableRows($table, $where = null, $params = [])
{
    global $con;

    $sql = "SELECT COUNT(*) AS count FROM $table";
    if ($where !== null) {
        $sql .= " WHERE $where";
    }

    $stmt = $con->prepare($sql);
    $stmt->execute($params);
    $row = $stmt->fetch(PDO::FETCH_ASSOC);

    return isset($row['count']) ? (int) $row['count'] : 0;
}

$stats = [
    'admin_total' => countTableRows('admin'),
    'items_total' => countTableRows('items'),
    'orders_total' => countTableRows('orders'),
    'orders_pending' => countTableRows('orders', 'orders_status = ?', ['0']),
    'orders_preparing' => countTableRows('orders', 'orders_status = ?', ['1']),
    'orders_archive' => countTableRows('orders', 'orders_status = ?', ['4']),
    'users_total' => countTableRows('users'),
    'users_approved' => countTableRows('users', 'users_approve = ?', ['1']),
    'users_pending' => countTableRows('users', 'users_approve = ?', ['0']),
    'delivery_total' => countTableRows('delivery'),
    'delivery_approved' => countTableRows('delivery', 'delivery_approve = ?', ['1']),
    'delivery_pending' => countTableRows('delivery', 'delivery_approve = ?', ['0']),
];

printSuccess('Dashboard stats loaded successfully', [
    'data' => $stats,
    'stats' => $stats,
]);
?>