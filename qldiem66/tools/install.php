<?php
if(PHP_SAPI!=='cli') exit;
require __DIR__.'/../app/Models/School.php';
try {
    $db=query66('SELECT DB_ID(@p0) AS id',[DATABASE],null,'master');
    if($db[0]['id']===null){
        echo "Cài CSDL mới trên ".SERVER66.PHP_EOL;
        $script=file_get_contents(__DIR__.'/../database/00_CaiDat.sql');
        $rows=query66(ltrim($script,"\xEF\xBB\xBF"),[],null,'master',true);
        $summary=array_values(array_filter($rows,fn($r)=>isset($r["TongSo"],$r["Dat"])))[0]??[];
        if(($summary['Dat']??0)!==24 || $summary['TongSo']!==24) throw new Exception('Hãy kiểm tra lại 08_quanly.sql.');
        echo "Đạt 24/24 kiểm thử SQL.\n";
    }
    query66(file_get_contents(__DIR__.'/../database/09_web.sql'),[],null,DATABASE,true);
    $names=['admin','giaovu','gv01','gv02','sv01','sv02','sv03'];
    foreach($names as $name){
        $user='q66_'.$name;
        $password=bin2hex(random_bytes(8));
        $result=query66("UPDATE dbo.TaiKhoan SET MatKhauHash=@p0 OUTPUT inserted.TenDangNhap WHERE TenDangNhap=@p1 AND MatKhauHash='DEMO_ONLY'",
            [password_hash($password,PASSWORD_DEFAULT),$user]);
        if($result) echo "$user  $password\n";
    }
    echo "Lưu riêng các mật khẩu vừa cấp. Lần sau không hiển thị lại.\n";
    if(!query66('SELECT 1 AS ok FROM dbo.v_Toi',[],'q66_admin')) throw new Exception('Kiểm tra q66_admin.');
} catch(Throwable $e) {
    fwrite(STDERR,SERVER66.' / '.$e->getMessage().PHP_EOL);
    exit(1);
}

