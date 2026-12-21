<?php
declare(strict_types=1);
$configPath=__DIR__.'/local.php';
if (!is_file($configPath)) {
    if (PHP_SAPI!=='cli' && !defined('QL66_LOCAL_START')) {
        http_response_code(503);
        exit('Mở ứng dụng từ trang chủ.');
    }
    $port=(int)(getenv('QL66_DB_PORT')?:3306);
    if ($port<1 || $port>65535) throw new RuntimeException('Sai cổng MariaDB.');
    $settings=['port'=>$port,'session_key'=>bin2hex(random_bytes(32))];
    $fp=fopen($configPath,'x');
    if (!$fp) throw new RuntimeException('Không tạo được local.php.');
    fwrite($fp,"<?php\nreturn ".var_export($settings,true).";\n");
    fclose($fp);
}
return (require $configPath)+['host'=>'127.0.0.1','name'=>'qldiem66_demo'];
