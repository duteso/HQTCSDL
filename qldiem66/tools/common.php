<?php
declare(strict_types=1);
if (PHP_SAPI!=='cli') { http_response_code(403); exit; }
if (PHP_VERSION_ID<80000) {fwrite(STDERR,"Cần PHP 8.0 trở lên.\n");exit(1);}
foreach (['pdo_mysql','openssl','mbstring'] as $mod) {
    if (!extension_loaded($mod)) { fwrite(STDERR,"Cần mở extension $mod trong php.ini\n"); exit(1); }
}
$root=dirname(__DIR__);
$config=require $root.'/config.php';
require_once $root.'/app/paths.php';
$private=privateDirectory();
$passfile=$private.'/tai-khoan.json';
$roles=['ADMIN'=>'q66_r_admin','GIAOVU'=>'q66_r_giaovu','TK'=>'q66_r_tk','GV'=>'q66_r_gv','SV'=>'q66_r_sv'];
function adminDB(bool $select=true): PDO {
    global $config;
    $dsn='mysql:host='.$config['host'].';port='.$config['port'].';charset=utf8mb4';
    if ($select) $dsn.=';dbname='.$config['name'];
    $admin=getenv('QL66_DB_ADMIN')?:'root';
    $pw=getenv('QL66_DB_PASSWORD');
    try {
        return new PDO($dsn,$admin,$pw===false?'':$pw,[PDO::ATTR_ERRMODE=>PDO::ERRMODE_EXCEPTION,PDO::ATTR_EMULATE_PREPARES=>false]);
    } catch (PDOException $e) {
        if (($e->errorInfo[1]??0)==1045) throw new RuntimeException('Sai mật khẩu quản trị. Đặt QL66_DB_PASSWORD cho phiên terminal này.');
        throw $e;
    }
}
function statements(string $path): Generator {
    $delim=';'; $buf='';
    foreach (file($path,FILE_IGNORE_NEW_LINES) as $line) {
        $s=trim($line);
        if ($s==='' || str_starts_with($s,'--')) continue;
        if (preg_match('/^DELIMITER\s+(\S+)$/i',$s,$m)) {
            if ($buf!=='') throw new RuntimeException("Câu SQL chưa kết thúc tại $path");
            $delim=$m[1];continue;
        }
        $buf.=rtrim($line)."\n";
        if (str_ends_with($s,$delim)) {
            yield substr(rtrim($buf),0,-strlen($delim));
            $buf='';
        }
    }
    if (trim($buf)!=='') throw new RuntimeException("Thiếu dấu kết thúc SQL tại $path");
}
function storePrivate(string $file,array $data):void {
    $json=json_encode($data,JSON_THROW_ON_ERROR|JSON_PRETTY_PRINT|JSON_UNESCAPED_UNICODE);
    if(file_put_contents($file,$json,LOCK_EX)!==strlen($json)) throw new RuntimeException("Không ghi được $file");
}
function loadPrivate(string $file): array {
    return json_decode(file_get_contents($file),true,512,JSON_THROW_ON_ERROR);
}
function ensure(bool $ok,string $name):void {
    if (!$ok) throw new RuntimeException("Chưa đạt: $name");
    echo "[OK] $name\n";
}
function freshPassword():string {return bin2hex(random_bytes(6)).'Aa7!';}
function reportError(Throwable $e):void {
    $msg=preg_replace("/'[^']{10,}'/","'[ẩn]'",$e->getMessage());
    fwrite(STDERR,"LỖI: ".$msg.PHP_EOL);
    exit(1);
}
