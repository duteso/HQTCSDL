<?php
declare(strict_types=1);
// Resolve from physical project root, not request URI or a fixed folder name.
function projectRoot(): string { return dirname(__DIR__); }
function documentRoot(): string {
    $root = projectRoot();
    if (PHP_SAPI !== 'cli') {
        $doc = realpath($_SERVER['DOCUMENT_ROOT'] ?? '');
        if ($doc !== false) return $doc;
    } else {
        for ($dir = $root; dirname($dir) !== $dir; $dir = dirname($dir)) {
            if (strcasecmp(basename($dir), 'htdocs') === 0) return $dir;
        }
    }
    throw new RuntimeException('Không xác định được thư mục htdocs.');
}
function projectBaseUrl(): string {
    $root = str_replace('\\', '/', realpath(projectRoot()));
    $doc = rtrim(str_replace('\\', '/', documentRoot()), '/');
    $prefix = $doc.'/';
    $inside = DIRECTORY_SEPARATOR === '\\' ? strncasecmp($root, $prefix, strlen($prefix)) === 0 : str_starts_with($root, $prefix);
    if (!$inside) throw new RuntimeException('Dự án phải nằm trong htdocs.');
    return '/'.implode('/', array_map('rawurlencode', explode('/', substr($root, strlen($prefix))))).'/';
}
function privateDirectory(): string {
    // Keep the existing application data directory outside the web root.
    return dirname(documentRoot()).'/qldiem66-private';
}
