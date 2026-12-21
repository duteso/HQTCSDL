<?php
declare(strict_types=1);
if (!defined('BASE')) { http_response_code(403); exit; }

function startLocalDatabase(): array {
    $dir = privateDirectory();
    $lock = fopen($dir.'/startup.lock', 'c');
    if (!$lock || !flock($lock, LOCK_EX)) throw new RuntimeException();
    try {
        define('QL66_LOCAL_START', true);
        $config = require BASE.'/config.php';
        $state = $dir.'/install.json';
        if (is_file($state)) {
            $data = json_decode(file_get_contents($state), true, 512, JSON_THROW_ON_ERROR);
            if (empty($data['done'])) throw new RuntimeException('Incomplete installation');
            return $config;
        }
        if (is_file($dir.'/tai-khoan.json')) return $config;

        // A database imported independently must never be seeded again.
        $dsn = 'mysql:host=127.0.0.1;port='.(int)$config['port'].';charset=utf8mb4';
        $password = getenv('QL66_DB_PASSWORD');
        $db = new PDO($dsn, getenv('QL66_DB_ADMIN') ?: 'root', $password === false ? '' : $password);
        if ($db->query("SELECT COUNT(*) FROM information_schema.SCHEMATA WHERE SCHEMA_NAME='qldiem66_demo'")->fetchColumn()) {
            return $config;
        }
        unset($db);

        $php = PHP_BINDIR.'/php.exe';
        if (!is_file($php)) $php = dirname(documentRoot()).'/php/php.exe';
        if (PHP_SAPI === 'cli-server') $php = PHP_BINARY;
        if (!is_file($php)) throw new RuntimeException('PHP CLI unavailable');
        // Discard CLI output because it contains generated passwords.
        $null = DIRECTORY_SEPARATOR === '/' ? '/dev/null' : 'NUL';
        $process = proc_open([$php, BASE.'/tools/install.php'], [
            0 => ['file',$null,'r'], 1 => ['file',$null,'w'], 2 => ['file',$null,'w']
        ], $pipes, BASE, null, ['bypass_shell'=>true]);
        if (!$process || proc_close($process) !== 0) throw new RuntimeException('Installation failed');
        return $config;
    } finally {
        fclose($lock);
    }
}

try {
    $cfg = startLocalDatabase();
} catch (Throwable $error) {
    error_log('QL66 startup: '.get_class($error).' code '.$error->getCode());
    http_response_code(503);
    exit('Chưa thể khởi động. Kiểm tra MySQL, cấu hình kết nối, quyền ghi và trạng thái cài đặt trong qldiem66-private. Xem README.md để xử lý.');
}
