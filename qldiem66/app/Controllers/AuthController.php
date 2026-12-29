<?php
function login(): void {
    $user=strtolower(trim($_POST['user']??''));
    if(!str_starts_with($user,'q66_')) $user='q66_'.$user;
    if(!preg_match('/^q66_[a-z0-9_]{1,36}$/D',$user)) throw new RuntimeException('Tên tài khoản không hợp lệ.');
    $row=query66('EXEC dbo.sp_WebLogin @p0',[$user])[0]??[];
    if(!password_verify($_POST['password']??'', $row['MatKhauHash']??'')) throw new RuntimeException('Sai thông tin đăng nhập hoặc tài khoản đã khóa.');
    $stamp=hash('sha256',$row['MatKhauHash']);
    if(!query66('SELECT * FROM dbo.v_Toi',[],$user)) throw new RuntimeException('Chưa cấp quyền SQL.');
    session_regenerate_id(true);
    $_SESSION=['user'=>$user,'stamp'=>$stamp,'last'=>time()];
}
