<?php
declare(strict_types=1);
require __DIR__.'/common.php';
try {
    $alias=strtolower($argv[1]??'');
    $role=strtoupper($argv[2]??'');
    $ref=strtoupper($argv[3]??'');
    if (!preg_match('/^[a-z][a-z0-9_]{1,19}$/D',$alias) || !isset($roles[$role]) ||
        (in_array($role,['SV','GV'],true) && !preg_match('/^[A-Z0-9_]{1,15}$/D',$ref))) {
        throw new RuntimeException('Ví dụ: php tools/provision.php sv04 SV SV04 hoặc php tools/provision.php gvuk GIAOVU');
    }
    $pdo=adminDB(); $login='q66_'.$alias;
    $check=$pdo->prepare('SELECT COUNT(*) FROM mysql.user WHERE User=?');
    $check->execute([$login]);
    if ($check->fetchColumn()) throw new RuntimeException('Tên đã tồn tại.');
    if ($role==='SV'||$role==='GV') {
        $table=$role==='SV'?'SinhVien':'GiangVien';
        $check=$pdo->prepare("SELECT COUNT(*) FROM $table x LEFT JOIN TaiKhoan a ON x.Ma$role=a.Ma$role
            WHERE x.Ma$role=? AND a.TenDangNhap IS NULL");
        $check->execute([$ref]);
        if ((int)$check->fetchColumn()!==1) throw new RuntimeException('Hồ sơ thiếu hoặc đã được cấp tài khoản.');
    }
    $pass=freshPassword();
    $created=[];
    try {
        foreach (['localhost','127.0.0.1'] as $host) {
            $u=$pdo->quote($login).'@'.$pdo->quote($host);
            $pdo->exec("CREATE USER $u IDENTIFIED BY ".$pdo->quote($pass));
            $created[]=$u;
            $pdo->exec("GRANT ".$roles[$role]." TO $u");
            $pdo->exec("SET DEFAULT ROLE ".$roles[$role]." FOR $u");
        }
        $pdo->prepare('INSERT INTO TaiKhoan(TenDangNhap,VaiTro,MaSV,MaGV) VALUES(?,?,?,?)')
            ->execute([$login,$role,$role==='SV'?$ref:null,$role==='GV'?$ref:null]);
    } catch(Throwable $e) {
        // Chỉ hoàn tác các tài khoản mới do chính lần chạy này tạo.
        foreach ($created as $u) $pdo->exec("DROP USER $u");
        throw $e;
    }
    echo "Đăng nhập web: $alias\nMật khẩu mới (lưu riêng): $pass\n";
} catch (Throwable $e) {reportError($e);}
