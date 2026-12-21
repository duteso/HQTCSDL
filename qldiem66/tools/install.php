<?php
declare(strict_types=1);
require __DIR__.'/common.php';
try {
    $pdo=adminDB(false);
    $pdo->exec("SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci");
    $version=$pdo->query('SELECT VERSION()')->fetchColumn();
    if (stripos($version,'MariaDB')===false || version_compare($version,'10.4','<')) {
        throw new RuntimeException("Cần MariaDB từ 10.4. Phiên bản đang kết nối: $version");
    }
    echo "MariaDB $version\n";
    $statefile=$private.'/install.json';
    $names=['admin','giaovu','tk','gv01','gv02','sv01','sv02','sv03'];
    $identity=hash('sha256',$config['session_key'].'|'.$config['port']);
    if (file_exists($statefile)) {
        $state=loadPrivate($statefile);
        // Accept legacy identities only when the original path is supplied explicitly.
        $oldRoot=getenv('QL66_PREVIOUS_ROOT') ?: $root;
        $legacyIdentity=hash('sha256',$config['session_key'].'|'.$config['port'].'|'.$oldRoot);
        if (!in_array($state['identity'],[$identity,$legacyIdentity],true) || !is_file($passfile))
            throw new RuntimeException('Đã có một bản cài khác. Dừng để bảo vệ dữ liệu.');
        $passes=loadPrivate($passfile);
        if ($state['identity']!==$identity) { $state['identity']=$identity; storePrivate($statefile,$state); }
        if (!empty($state['done'])) {echo "Đã cài. Tài khoản ở $passfile\n";exit(0);}
        if (!in_array('--resume',$argv,true))
            throw new RuntimeException('Cài chưa hoàn tất. Sau khi sửa lỗi chạy tools/install.php --resume');

    } else {
        if ($pdo->query("SELECT COUNT(*) FROM information_schema.SCHEMATA WHERE SCHEMA_NAME='qldiem66_demo'")->fetchColumn()
          || $pdo->query("SELECT COUNT(*) FROM mysql.user WHERE LEFT(User,4)='q66_'")->fetchColumn()
          || file_exists($passfile)) {
            throw new RuntimeException('Tên CSDL, tài khoản q66_ hoặc tệp tài khoản đã tồn tại. Không ghi đè.');
        }
        if (!is_dir($private) && !mkdir($private,0700)) throw new RuntimeException('Không tạo được thư mục riêng.');
        $passes=[];
        foreach ($names as $name) $passes[$name]=freshPassword();
        $state=['next'=>0,'identity'=>$identity,'done'=>false];
        storePrivate($passfile,$passes);
        storePrivate($statefile,$state);
    }
    $pdo->exec("SET sql_mode='STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION'");
    $idx=0;
    if (!empty($state['next'])) {
        $pdo->exec('USE qldiem66_demo');
    }
    foreach (['01_schema','02_logic','03_procedures','04_demo','05_roles','06_users','08_quanly'] as $file) {
        $n=0;
        foreach (statements($root.'/database/'.$file.'.sql') as $query) {
            ++$n;
            if ($idx++<$state['next']) continue;
            if ($file==='06_users' && str_starts_with($query,'CREATE USER')) {
                if (!preg_match("/'q66_([a-z0-9]+)'@/",$query,$m) || !isset($passes[$m[1]]))
                    throw new RuntimeException('Tên tài khoản trong SQL chưa khớp.');
                $query=str_replace('?',$pdo->quote($passes[$m[1]]),$query);
            }
            $pdo->exec($query);
            if ($file==='04_demo' ? ($query==='COMMIT') : !$pdo->inTransaction()) {
                $state['next']=$idx;
                storePrivate($statefile,$state);
            }
        }
        echo "[OK] $file.sql\n";
    }
    unset($file,$n);
    echo "Kiểm tra quyền, giao diện và nghiệp vụ...\n";
    require __DIR__.'/checks.php';
    runChecks($pdo,$config,$passes,true);
    $state['done']=true;
    storePrivate($statefile,$state);
    echo "\nĐã cài cơ sở dữ liệu và vượt qua các kiểm thử.\nTài khoản đăng nhập (chỉ cho máy demo):\n";
    foreach ($passes as $name=>$pw) echo str_pad($name,12).$pw."\n";
    echo "Bản riêng: $passfile\nKhông gửi tệp mật khẩu cho người khác.\n";
} catch(Throwable $error) {
    if (isset($pdo) && $pdo->inTransaction()) $pdo->rollBack();
    if (isset($file,$n)) fwrite(STDERR,"Bước đang xử lý: $file.sql, câu $n\n");
    reportError($error);
}
