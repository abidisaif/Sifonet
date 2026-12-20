<?php

include __DIR__ . '/../../connect.php';
header('Content-Type: application/json; charset=UTF-8');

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

function asInt($value): int
{
    return (int)($value ?? 0);
}

function asFloat($value): float
{
    return (float)($value ?? 0);
}

$period = strtolower(trim($_POST['period'] ?? $_GET['period'] ?? '30d'));
$language = $_POST['language'] ?? $_GET['language'] ?? 'fr';
$language = in_array($language, ['ar', 'en', 'fr'], true) ? $language : 'fr';
$daysMap = [
    '1d' => 1,
    '24h' => 1,
    '7d' => 7,
    '30d' => 30,
    '90d' => 90,
];
$days = $daysMap[$period] ?? 30;
$recentWindow = min(7, $days);
$comparisonWindow = 7;
$historyWindow = max($days, 14);

$fromDate = date('Y-m-d H:i:s', strtotime("-$days days"));
$recentFromDate = date('Y-m-d H:i:s', strtotime("-$recentWindow days"));
$comparisonFromDate = date('Y-m-d H:i:s', strtotime("-" . ($recentWindow + $comparisonWindow) . " days"));
$generatedAt = date('Y-m-d H:i:s');

try {
    $dateColumn = findExistingColumn($con, 'ordersdetailsview', [
        'orders_datetime',
        'cart_datetime',
        'datetime',
        'created_at',
        'items_date',
    ]);

    $itemIdColumn = findExistingColumn($con, 'ordersdetailsview', [
        'items_id',
        'item_id',
        'cart_itemsid',
    ]);

    $itemNameColumn = findExistingColumn($con, 'ordersdetailsview', [
        'items_name',
        'item_name',
        'title',
    ]);

    $qtyColumn = findExistingColumn($con, 'ordersdetailsview', [
        'countitems',
        'quantity',
        'qty',
        'cart_count',
    ]);

    $cartIdColumn = findExistingColumn($con, 'ordersdetailsview', [
        'cart_id',
        'id',
    ]);

    $qtyExpr = $qtyColumn !== null ? "COALESCE(odv.`$qtyColumn`, 1)" : '1';
    $dateExpr = $dateColumn !== null ? "odv.`$dateColumn`" : null;

    $summary = [
        'consultations' => 0,
        'purchases' => 0,
        'carts' => 0,
        'open_carts' => 0,
        'sold_units' => 0,
    ];

    if ($dateExpr !== null) {
        $summarySql = "
            SELECT
                COUNT(DISTINCT cart_usersid) AS consultations,
                COUNT(DISTINCT CASE
                    WHEN cart_orders IS NOT NULL AND cart_orders <> 0 THEN cart_orders
                END) AS purchases,
                COUNT(DISTINCT CASE
                    WHEN cart_orders IS NULL OR cart_orders = 0 THEN " . ($cartIdColumn !== null ? "cart_id" : "cart_usersid") . "
                END) AS open_carts,
                COUNT(DISTINCT " . ($cartIdColumn !== null ? "cart_id" : "cart_usersid") . ") AS carts,
                SUM(CASE
                    WHEN cart_orders IS NOT NULL AND cart_orders <> 0 THEN $qtyExpr
                    ELSE 0
                END) AS sold_units
            FROM ordersdetailsview odv
            WHERE $dateExpr >= :fromDate
        ";
        $summaryStmt = $con->prepare($summarySql);
        $summaryStmt->execute([':fromDate' => $fromDate]);
        $summaryRow = $summaryStmt->fetch(PDO::FETCH_ASSOC) ?: [];

        $summary['consultations'] = asInt($summaryRow['consultations'] ?? 0);
        $summary['purchases'] = asInt($summaryRow['purchases'] ?? 0);
        $summary['open_carts'] = asInt($summaryRow['open_carts'] ?? 0);
        $summary['carts'] = asInt($summaryRow['carts'] ?? 0);
        $summary['sold_units'] = asInt($summaryRow['sold_units'] ?? 0);
    }

    $dailySeries = [];
    if ($dateExpr !== null) {
        $dailySql = "
            SELECT
                DATE($dateExpr) AS day,
                COUNT(DISTINCT cart_usersid) AS consultations,
                COUNT(DISTINCT CASE
                    WHEN cart_orders IS NOT NULL AND cart_orders <> 0 THEN cart_orders
                END) AS purchases,
                COUNT(DISTINCT CASE
                    WHEN cart_orders IS NULL OR cart_orders = 0 THEN " . ($cartIdColumn !== null ? "cart_id" : "cart_usersid") . "
                END) AS open_carts,
                SUM(CASE
                    WHEN cart_orders IS NOT NULL AND cart_orders <> 0 THEN $qtyExpr
                    ELSE 0
                END) AS sold_units
            FROM ordersdetailsview odv
            WHERE $dateExpr >= :fromDate
            GROUP BY DATE($dateExpr)
            ORDER BY day ASC
        ";
        $dailyStmt = $con->prepare($dailySql);
        $dailyStmt->execute([':fromDate' => $fromDate]);
        $dailySeries = $dailyStmt->fetchAll(PDO::FETCH_ASSOC) ?: [];
    }

    $itemPerformance = [];
    if ($dateExpr !== null && $itemIdColumn !== null) {
        $itemNameExpr = $itemNameColumn !== null
            ? "COALESCE(MAX(odv.`$itemNameColumn`), CONCAT('Produit #', odv.`$itemIdColumn`))"
            : "CONCAT('Produit #', odv.`$itemIdColumn`)";

        $topItemsSql = "
            SELECT
                odv.`$itemIdColumn` AS item_id,
                $itemNameExpr AS item_name,
                SUM(CASE WHEN $dateExpr >= :recentFromDate THEN $qtyExpr ELSE 0 END) AS sold_recent,
                SUM(CASE WHEN $dateExpr < :recentFromDate AND $dateExpr >= :comparisonFromDate THEN $qtyExpr ELSE 0 END) AS sold_previous,
                SUM(CASE WHEN $dateExpr >= :fromDate THEN $qtyExpr ELSE 0 END) AS sold_period
            FROM ordersdetailsview odv
            WHERE $dateExpr >= :comparisonFromDate
              AND odv.`$itemIdColumn` IS NOT NULL
            GROUP BY odv.`$itemIdColumn`
            ORDER BY sold_recent DESC, sold_period DESC
            LIMIT 20
        ";

        $topItemsStmt = $con->prepare($topItemsSql);
        $topItemsStmt->execute([
            ':fromDate' => $fromDate,
            ':recentFromDate' => $recentFromDate,
            ':comparisonFromDate' => $comparisonFromDate,
        ]);
        $itemPerformance = $topItemsStmt->fetchAll(PDO::FETCH_ASSOC) ?: [];
    }

    $itemsStmt = $con->prepare(
        'SELECT items_id, items_name, items_count, items_price, items_discount, items_active FROM items'
    );
    $itemsStmt->execute();
    $itemsRows = $itemsStmt->fetchAll(PDO::FETCH_ASSOC) ?: [];

    $itemsById = [];
    foreach ($itemsRows as $row) {
        $itemsById[(string)($row['items_id'] ?? '')] = $row;
    }

    $salesByItem = [];
    foreach ($itemPerformance as $row) {
        $itemId = (string)($row['item_id'] ?? '');
        if ($itemId === '') {
            continue;
        }
        $salesByItem[$itemId] = [
            'item_id' => $itemId,
            'item_name' => (string)($row['item_name'] ?? ('Produit #' . $itemId)),
            'sold_recent' => asInt($row['sold_recent'] ?? 0),
            'sold_previous' => asInt($row['sold_previous'] ?? 0),
            'sold_period' => asInt($row['sold_period'] ?? 0),
        ];
    }

    $stockRisk = [];
    $topRiskIds = [];
    $recommendations = [];
    foreach ($itemsById as $itemId => $itemRow) {
        $stock = asInt($itemRow['items_count'] ?? 0);
        $itemName = (string)($itemRow['items_name'] ?? ('Produit #' . $itemId));
        $soldRecent = asInt($salesByItem[$itemId]['sold_recent'] ?? 0);
        $avgDaily = $recentWindow > 0 ? ($soldRecent / $recentWindow) : 0.0;
        $daysOfStock = $avgDaily > 0 ? ($stock / $avgDaily) : null;

        $riskLevel = 'ok';
        if ($stock <= 0) {
            $riskLevel = 'critical';
        } elseif ($stock <= 5 || ($daysOfStock !== null && $daysOfStock <= 3)) {
            $riskLevel = 'critical';
        } elseif ($stock <= 10 || ($daysOfStock !== null && $daysOfStock <= 7)) {
            $riskLevel = 'warning';
        }

        if ($riskLevel !== 'ok') {
            $stockRisk[] = [
                'item_id' => $itemId,
                'item_name' => $itemName,
                'stock' => $stock,
                'sold_recent' => $soldRecent,
                'avg_daily_sales' => round($avgDaily, 2),
                'days_of_stock' => $daysOfStock === null ? null : round($daysOfStock, 1),
                'risk_level' => $riskLevel,
            ];
            $topRiskIds[$itemId] = true;
        }
    }

    usort($stockRisk, static function (array $a, array $b): int {
        $priority = ['critical' => 0, 'warning' => 1, 'ok' => 2];
        return [$priority[$a['risk_level']] ?? 9, $a['days_of_stock'] ?? 9999]
            <=> [$priority[$b['risk_level']] ?? 9, $b['days_of_stock'] ?? 9999];
    });

    $anomalies = [];
    foreach ($salesByItem as $itemId => $item) {
        $recent = $item['sold_recent'];
        $previous = $item['sold_previous'];
        if ($previous <= 0) {
            continue;
        }

        $variation = (($recent - $previous) / $previous) * 100;
        if ($variation <= -40) {
            $anomalies[] = [
                'type' => 'sales_drop',
                'item_id' => $itemId,
                'item_name' => $item['item_name'],
                'current' => $recent,
                'previous' => $previous,
                'variation_pct' => round($variation, 1),
                'severity' => $variation <= -70 ? 'high' : 'medium',
            ];
        } elseif ($variation >= 80) {
            $anomalies[] = [
                'type' => 'sales_spike',
                'item_id' => $itemId,
                'item_name' => $item['item_name'],
                'current' => $recent,
                'previous' => $previous,
                'variation_pct' => round($variation, 1),
                'severity' => 'info',
            ];
        }
    }

    $conversionRate = $summary['consultations'] > 0
        ? round(($summary['purchases'] / $summary['consultations']) * 100, 1)
        : 0.0;

    $abandonmentRate = $summary['carts'] > 0
        ? round((($summary['carts'] - $summary['purchases']) / $summary['carts']) * 100, 1)
        : 0.0;

    $serverForecast = [];
    if (count($salesByItem) > 0) {
        $topForecastItems = array_slice(array_values($salesByItem), 0, 3);
        foreach ($topForecastItems as $item) {
            $recent = asInt($item['sold_recent'] ?? 0);
            $previous = asInt($item['sold_previous'] ?? 0);
            $trend = $recent >= $previous ? 'hausse' : 'baisse';
            $confidence = $previous > 0
                ? max(0.55, min(0.95, abs($recent - $previous) / max(1, $previous) + 0.55))
                : 0.6;

            $serverForecast[] = [
                'title' => 'Prévision ventes: ' . ($item['item_name'] ?? 'Produit'),
                'detail' => $trend === 'hausse'
                    ? 'La demande semble progresser sur les prochains jours.'
                    : 'La demande semble ralentir, surveiller la rotation.',
                'confidence' => round($confidence, 2),
            ];
        }
    }

    $serverDecisions = [];
    if (count($stockRisk) > 0) {
        foreach (array_slice($stockRisk, 0, 5) as $riskItem) {
            $serverDecisions[] = [
                'title' => 'Réapprovisionner ' . ($riskItem['item_name'] ?? 'produit'),
                'detail' => 'Stock ' . ($riskItem['risk_level'] ?? 'warning') . ' détecté, agir rapidement.',
                'priority' => ($riskItem['risk_level'] ?? '') === 'critical' ? 'high' : 'medium',
            ];
        }
    }

    if ($abandonmentRate >= 60) {
        $serverDecisions[] = [
            'title' => 'Réduire l abandon panier',
            'detail' => 'Mettre en avant relance ou offre de récupération.',
            'priority' => 'high',
        ];
    }

    if (count($serverDecisions) === 0) {
        $serverDecisions[] = [
            'title' => 'Suivre la tendance globale',
            'detail' => 'Aucune alerte critique, continuer la surveillance quotidienne.',
            'priority' => 'low',
        ];
    }

    $serverRecommendations = [];
    if ($conversionRate <= 5) {
        $serverRecommendations[] = [
            'title' => 'Optimiser la conversion',
            'detail' => 'Améliorer les fiches produits et le parcours d achat.',
            'priority' => 'high',
        ];
    } else {
        $serverRecommendations[] = [
            'title' => 'Capitaliser sur les produits performants',
            'detail' => 'Mettre en avant les produits qui convertissent le mieux.',
            'priority' => 'medium',
        ];
    }

    if (count($anomalies) > 0) {
        $serverRecommendations[] = [
            'title' => 'Surveiller les anomalies',
            'detail' => 'Vérifier les variations fortes sur les ventes récentes.',
            'priority' => 'medium',
        ];
    }

    if (count($stockRisk) > 0) {
        $serverRecommendations[] = [
            'title' => 'Sécuriser le stock',
            'detail' => 'Prioriser le réapprovisionnement des produits à risque.',
            'priority' => 'high',
        ];
    }

    if (count($serverRecommendations) === 0) {
        $serverRecommendations[] = [
            'title' => 'Maintenir le suivi',
            'detail' => 'Les indicateurs sont stables, continuer le pilotage courant.',
            'priority' => 'low',
        ];
    }

    $serverSummary = 'Analyse serveur générée sans Ollama';
    if ($conversionRate > 0) {
        $serverSummary = 'Analyse serveur: ' . $summary['consultations'] . ' consultations, ' . $summary['purchases'] . ' achats, conversion ' . $conversionRate . '%.';
    }

    $languageInstruction = $language === 'ar'
        ? 'أجب باللغة العربية فقط.'
        : ($language === 'en' ? 'Respond in English only.' : 'Réponds en français.');

    $promptLines = [
        'Tu es un assistant d aide à la décision pour un e-commerce.',
        $languageInstruction,
        'Retourne uniquement un JSON valide, sans texte autour.',
        'Le JSON doit contenir exactement ces clés: forecast, decisions, recommendations, stock_risk, anomalies, summary.',
        'forecast doit décrire les prévisions sur la période suivante sous forme de liste d objets avec title, detail et confidence.',
        'decisions doit contenir les décisions prioritaires sous forme de liste d objets avec title, detail et priority.',
        'recommendations doit contenir les recommandations sous forme de liste d objets avec title, detail et priority.',
        'stock_risk doit lister les produits à risque sous forme d objets avec item_id, item_name, stock, days_of_stock, risk_level et detail.',
        'anomalies doit lister les anomalies détectées sous forme d objets avec type, item_id, item_name, current, previous, variation_pct et severity.',
        'summary doit être une phrase courte qui résume la situation.',
        'Période analysée: ' . $days . ' jour(s).',
        'Consultations: ' . $summary['consultations'] . '.',
        'Achats: ' . $summary['purchases'] . '.',
        'Paniers: ' . $summary['carts'] . '.',
        'Taux de conversion: ' . $conversionRate . '%.',
        'Taux d abandon: ' . $abandonmentRate . '%.',
        'Produits à risque calculés depuis la base: ' . (count($stockRisk) > 0 ? json_encode(array_slice($stockRisk, 0, 5), JSON_UNESCAPED_UNICODE) : 'aucun') . '.',
        'Anomalies calculées depuis la base: ' . (count($anomalies) > 0 ? json_encode(array_slice($anomalies, 0, 5), JSON_UNESCAPED_UNICODE) : 'aucune') . '.',
        'Top produits vendus: ' . (count($salesByItem) > 0 ? json_encode(array_slice(array_values($salesByItem), 0, 10), JSON_UNESCAPED_UNICODE) : 'aucun') . '.',
    ];

    // Build and sanitize prompt: remove control characters and ensure valid UTF-8
    $rawPrompt = implode("\n", $promptLines);
    $rawPrompt = mb_convert_encoding($rawPrompt, 'UTF-8', 'UTF-8');
    // remove non-printable/control characters except newline
    $sanitizedPrompt = preg_replace('/[\x00-\x1F\x7F]+/u', '', $rawPrompt);
    // Debug mode: return the computed payload and data instead of calling Ollama
    $debug = isset($_POST['debug']) && in_array(strtolower($_POST['debug']), ['1','true','yes'], true);
    if ($debug) {
        echo json_encode([
            'status' => 'debug',
            'meta' => [
                'period' => $period,
                'days' => $days,
                'from_date' => $fromDate,
                'generated_at' => $generatedAt,
            ],
            'detected_columns' => [
                'date_column' => $dateColumn,
                'item_id_column' => $itemIdColumn,
                'item_name_column' => $itemNameColumn,
                'qty_column' => $qtyColumn,
                'cart_id_column' => $cartIdColumn,
            ],
            'summary' => $summary,
            'series' => $dailySeries,
            'top_items' => array_values($salesByItem),
            'items_sample' => count($itemsRows) > 0 ? array_slice($itemsRows, 0, 5) : [],
            'forecast' => $serverForecast,
            'decisions' => $serverDecisions,
            'stock_risk' => $stockRisk,
            'anomalies' => $anomalies,
            'recommendations' => $serverRecommendations,
            'summary_text' => $serverSummary,
            'ollama_prompt' => implode("\n", $promptLines),
        ], JSON_UNESCAPED_UNICODE);
        exit;
    }
    $rawUseOllama = $_POST['use_ollama'] ?? $_GET['use_ollama'] ?? null;
    $received_use_ollama = $rawUseOllama !== null;
    $useOllama = $received_use_ollama
        ? in_array(strtolower((string)$rawUseOllama), ['1', 'true', 'yes'], true)
        : false;

    // Fallback: if the explicit flag is missing but an Ollama URL is provided,
    // consider this an IA call request.
    $received_ollama_base_url = isset($_POST['ollama_base_url']) || isset($_GET['ollama_base_url']);
    if (!$received_use_ollama && $received_ollama_base_url) {
        $useOllama = true;
    }
    $ollamaResult = null;
    // Force sample mode: return a fully structured 'ollama' insights payload
    $forceSample = isset($_POST['force_sample']) && in_array(strtolower($_POST['force_sample']), ['1','true','yes'], true);
    if ($forceSample) {
        $sampleForecast = [];
        if (count($salesByItem) > 0) {
            $top = reset($salesByItem);
            $sampleForecast[] = [
                'title' => 'Prévision ventes: ' . ($top['item_name'] ?? 'Produit'),
                'detail' => 'Attente d une hausse de la demande pour les 7 prochains jours',
                'confidence' => 0.72,
            ];
        }

        $sampleDecisions = [
            [
                'title' => 'Réapprovisionnement prioritaire',
                'detail' => 'Commander 50 unités du top produit',
                'priority' => 'high',
            ],
        ];

        $sampleRecommendations = [
            [
                'title' => 'Promouvoir produits en surstock',
                'detail' => 'Offrir remise de 10% sur les produits avec faible rotation',
                'priority' => 'medium',
            ],
        ];

        $sampleInsights = [
            'forecast' => $sampleForecast,
            'decisions' => $sampleDecisions,
            'recommendations' => $sampleRecommendations,
            'stock_risk' => array_slice($stockRisk, 0, 10),
            'anomalies' => array_slice($anomalies, 0, 10),
            'summary' => 'Exemple de résultats structurés (mode test).',
        ];

        echo json_encode([
            'status' => 'success',
            'meta' => [
                'period' => $period,
                'days' => $days,
                'from_date' => $fromDate,
                'generated_at' => $generatedAt,
            ],
            'summary' => $summary,
            'series' => $dailySeries,
            'top_items' => array_values($salesByItem),
            'stock_risk' => [],
            'anomalies' => [],
            'recommendations' => [],
            'ollama_prompt' => implode("\n", $promptLines),
            'ollama' => [
                'status' => 'success',
                'available' => true,
                'used' => true,
                'insights' => $sampleInsights,
                'base_url' => 'sample',
            ],
        ], JSON_UNESCAPED_UNICODE);
        exit;
    }
    if ($useOllama) {
        $ollamaBaseUrl = getenv('OLLAMA_BASE_URL') ?: ($_POST['ollama_base_url'] ?? $_GET['ollama_base_url'] ?? 'http://192.168.1.186:11434');
        $model = 'phi3:mini';
        $payload = json_encode([
            'model' => $model,
            'prompt' => implode("\n", $promptLines),
            'stream' => false,
            'format' => 'json',
        ]);

        $ch = curl_init(rtrim($ollamaBaseUrl, '/') . '/api/generate');
        curl_setopt_array($ch, [
            CURLOPT_POST => true,
            CURLOPT_POSTFIELDS => $payload,
            CURLOPT_RETURNTRANSFER => true,
            CURLOPT_HTTPHEADER => ['Content-Type: application/json'],
            CURLOPT_CONNECTTIMEOUT => 15,
            CURLOPT_TIMEOUT => 120,
        ]);

        $resp = curl_exec($ch);
        $curlErr = curl_error($ch);
        $httpCode = curl_getinfo($ch, CURLINFO_HTTP_CODE);
        curl_close($ch);

        if ($resp === false) {
            $ollamaResult = [
                'status' => 'success',
                'available' => false,
                'used' => false,
                'message' => 'Ollama indisponible, analyse calculée sans Ollama',
                'error' => $curlErr,
                'http_code' => $httpCode,
                'base_url' => $ollamaBaseUrl,
            ];
        } else {
            $decoded = json_decode($resp, true);
            if (is_array($decoded)) {
                $ollamaText = (string)($decoded['response'] ?? '');
                $structured = json_decode(trim($ollamaText), true);
                if (!is_array($structured)) {
                    $structured = [
                        'summary' => 'Réponse Ollama non structurée',
                        'forecast' => [],
                        'decisions' => [],
                        'recommendations' => [],
                        'stock_risk' => [],
                        'anomalies' => [],
                        'raw_response' => $ollamaText,
                    ];
                }
                $ollamaResult = [
                    'status' => 'success',
                    'available' => true,
                    'used' => true,
                    'response' => $decoded,
                    'insights' => $structured,
                    'base_url' => $ollamaBaseUrl,
                ];
            } else {
                $ollamaResult = [
                    'status' => 'success',
                    'available' => false,
                    'used' => false,
                    'message' => 'Réponse Ollama invalide, analyse calculée sans Ollama',
                    'http_code' => $httpCode,
                    'raw' => $resp,
                    'base_url' => $ollamaBaseUrl,
                ];
            }
        }
    }

    if ($useOllama && is_array($ollamaResult) && (($ollamaResult['used'] ?? false) === true)) {
        $recommendations = [];
        $stockRisk = [];
        $anomalies = [];
    }

    $serverInsightPayload = [
        'forecast' => $serverForecast,
        'decisions' => $serverDecisions,
        'recommendations' => $serverRecommendations,
        'stock_risk' => $stockRisk,
        'anomalies' => $anomalies,
        'summary' => $serverSummary,
    ];

    $finalForecast = $useOllama ? $serverForecast : $serverForecast;
    $finalDecisions = $useOllama ? $serverDecisions : $serverDecisions;
    $finalRecommendations = $useOllama ? $serverRecommendations : $serverRecommendations;

    echo json_encode([
        'status' => 'success',
        'meta' => [
            'period' => $period,
            'days' => $days,
            'from_date' => $fromDate,
            'generated_at' => $generatedAt,
        ],
        'received_use_ollama' => $received_use_ollama,
        'raw_use_ollama' => $rawUseOllama,
        'effective_use_ollama' => $useOllama,
        'received_ollama_base_url' => $received_ollama_base_url,
        'received_post_keys' => array_values(array_keys($_POST)),
        'summary' => [
            'consultations' => $summary['consultations'],
            'purchases' => $summary['purchases'],
            'carts' => $summary['carts'],
            'open_carts' => $summary['open_carts'],
            'sold_units' => $summary['sold_units'],
            'conversion_rate' => $conversionRate,
            'abandonment_rate' => $abandonmentRate,
        ],
        'series' => $dailySeries,
        'top_items' => array_values($salesByItem),
        'forecast' => $finalForecast,
        'decisions' => $finalDecisions,
        'stock_risk' => $serverInsightPayload['stock_risk'],
        'anomalies' => $serverInsightPayload['anomalies'],
        'recommendations' => $finalRecommendations,
        'server_insights' => $serverInsightPayload,
        'ollama_prompt' => $sanitizedPrompt,
        'ollama' => $ollamaResult,
    ], JSON_UNESCAPED_UNICODE);
} catch (Throwable $e) {
    echo json_encode([
        'status' => 'failure',
        'message' => 'server error',
    ], JSON_UNESCAPED_UNICODE);
}
