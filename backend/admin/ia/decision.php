<?php
header('Content-Type: application/json');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: POST, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type');

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit;
}

$ollamaBaseUrl = getenv('OLLAMA_BASE_URL') ?: ($_POST['ollama_base_url'] ?? $_GET['ollama_base_url'] ?? 'http://192.168.1.186:11434');
$model = 'phi3:mini';
$connectTimeout = 5;
$timeout = 30;

$raw = file_get_contents('php://input');
$data = [];
if ($raw) {
    $decoded = json_decode($raw, true);
    if (is_array($decoded)) {
        $data = $decoded;
    } elseif (strpos($_SERVER['CONTENT_TYPE'] ?? '', 'application/x-www-form-urlencoded') !== false) {
        parse_str($raw, $data);
    }
}

$input = $_POST['input'] ?? $data['input'] ?? ($_GET['input'] ?? '');
$language = $_POST['language'] ?? $data['language'] ?? ($_GET['language'] ?? 'fr');
$language = in_array($language, ['ar', 'en', 'fr'], true) ? $language : 'fr';

if (empty($input)) {
    echo json_encode([
        'status' => 'error',
        'message' => 'No input provided',
        'content_type' => $_SERVER['CONTENT_TYPE'] ?? '',
    ]);
    exit;
}

$languageInstruction = $language === 'ar'
    ? 'أجب باللغة العربية فقط.'
    : ($language === 'en' ? 'Respond in English only.' : 'Réponds uniquement en français.');

$prompt = implode("\n", [
    'Tu es un assistant de décision.',
    $languageInstruction,
    'Réponds en une phrase courte, sans salutation, sans explication longue.',
    'Si une décision est demandée, donne directement la décision finale.',
    'Contexte: ' . $input,
]);

$payload = json_encode([
    'model' => $model,
    'prompt' => $prompt,
    'stream' => false,
]);

$ch = curl_init($ollamaBaseUrl . '/api/generate');
curl_setopt_array($ch, [
    CURLOPT_POST => true,
    CURLOPT_POSTFIELDS => $payload,
    CURLOPT_RETURNTRANSFER => true,
    CURLOPT_HTTPHEADER => ['Content-Type: application/json'],
    CURLOPT_CONNECTTIMEOUT => $connectTimeout,
    CURLOPT_TIMEOUT => $timeout,
]);

$response = curl_exec($ch);
$curlError = curl_error($ch);
$httpCode = curl_getinfo($ch, CURLINFO_HTTP_CODE);
curl_close($ch);

if ($response === false) {
    echo json_encode([
        'status' => 'error',
        'message' => 'Failed to call Ollama HTTP API',
        'error' => $curlError,
        'ollama_base_url' => $ollamaBaseUrl,
    ]);
    exit;
}

$decoded = json_decode($response, true);
if (!is_array($decoded)) {
    echo json_encode([
        'status' => 'error',
        'message' => 'Invalid response from Ollama',
        'http_code' => $httpCode,
        'raw' => $response,
        'ollama_base_url' => $ollamaBaseUrl,
    ]);
    exit;
}

if ($httpCode >= 400) {
    echo json_encode([
        'status' => 'error',
        'message' => 'Ollama returned an error',
        'http_code' => $httpCode,
        'response' => $decoded,
        'ollama_base_url' => $ollamaBaseUrl,
    ]);
    exit;
}

echo json_encode([
    'status' => 'success',
    'result' => $decoded['response'] ?? '',
    'model' => $decoded['model'] ?? $model,
    'ollama_base_url' => $ollamaBaseUrl,
]);

?>
