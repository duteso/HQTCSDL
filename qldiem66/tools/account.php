<?php
if(PHP_SAPI!=='cli') exit;
require __DIR__.'/../app/Models/School.php';
try {
    $user=$argv[2]??'';
    if(!preg_match('/^q66_[a-z0-9_]{1,36}$/D',$user)) throw new Exception('Tên phải bắt đầu bằng q66_ và dài tối đa 40 ký tự.');
    $pass=bin2hex(random_bytes(8));
    $hash=password_hash($pass,PASSWORD_DEFAULT);
    if($argv[1]==='create'){
        $role=$argv[3]??'';
        $id=$argv[4]??null;
        if(!in_array($role,['SV','GV','GIAOVU','ADMIN'],true)) throw new Exception('Vai trò không hợp lệ.');
        if(in_array($role,['SV','GV']) && (!$id || strlen($id)>15)) throw new Exception('Thiếu hoặc sai mã hồ sơ.');
        query66('EXEC dbo.sp_TaoTaiKhoan @p0,@p1,@p2,@p3,@p4',[$user,$hash,$role,$role==='SV'?$id:null,$role==='GV'?$id:null]);
    }elseif($argv[1]==='reset'){
        $rows=query66('UPDATE dbo.TaiKhoan SET MatKhauHash=@p0 OUTPUT inserted.TenDangNhap WHERE TenDangNhap=@p1',[$hash,$user]);
        if(!$rows) throw new Exception('Không tìm thấy tài khoản.');
    }else throw new Exception('Dùng create hoặc reset.');
    echo "$user  $pass\n";
}catch(Throwable $e){
    fwrite(STDERR,$e->getMessage().PHP_EOL);exit(1);
}
