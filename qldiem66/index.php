<?php
declare(strict_types=1);
require_once __DIR__.'/app/paths.php';
if (!empty($_SERVER['PATH_INFO'])) { http_response_code(404); exit; }
$qs = $_SERVER['QUERY_STRING'] ?? '';
header('Location: '.projectBaseUrl().'public/index.php'.($qs !== '' ? '?'.$qs : ''), true, 307);
exit;
