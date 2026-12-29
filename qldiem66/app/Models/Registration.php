<?php
function accountName(): string {
    $name=strtolower(value66('TenDangNhap',false,40));
    if(!str_starts_with($name,'q66_')) $name='q66_'.$name;
    if(!preg_match('/^q66_[a-z0-9_]{1,36}$/D',$name)) throw new RuntimeException('Tên chỉ gồm chữ thường không dấu, số và dấu gạch dưới.');
    return $name;
}
function newHash():string {
    $pass=old('newPassword');
    if(strlen($pass)<8 || strlen($pass)>72 || $pass!==old('repeatPassword'))
        throw new RuntimeException('Nhập mật khẩu từ 8 đến 72 byte và xác nhận trùng khớp.');
    return password_hash($pass,PASSWORD_DEFAULT);
}
function requestDir():string {
    $dir=getenv('HOCVU_QUEUE') ?: dirname(__DIR__,2).'/app/private/requests';
    if(!is_dir($dir)&& !@mkdir($dir,0700,true)&& !is_dir($dir)) throw new RuntimeException('Không tạo được thư mục chờ duyệt.');
    return $dir;
}
function pending(): array {
    $result=[];
    foreach(glob(requestDir().'/*.json')?:[] as $path){
        $data=json_decode(file_get_contents($path),true);
        if(is_array($data)) $result[basename($path,'.json')]=$data;
    }
    return $result;
}
function registerStudent():void {
    $data=['name'=>accountName(),'id'=>value66('MaSV'),'full'=>value66('HoTen',false,100),
           'email'=>value66('Email',false,100),'hash'=>newHash()];
    $dir=requestDir();
    $lock=fopen($dir.'/queue.lock','c');
    if(!$lock || !flock($lock,LOCK_EX)) throw new RuntimeException('Không thể mở hàng chờ.');
    try{
        $list=pending();
        if(count($list)>=200) throw new RuntimeException('Hàng chờ đã đầy.');
        foreach($list as $r) if(!strcasecmp($data['id'],$r['id']) || $data['name']===$r['name'])
            throw new RuntimeException('Mã sinh viên hoặc tên tài khoản đã có yêu cầu.');
        $file=$dir.'/'.bin2hex(random_bytes(16));
        $json=json_encode($data,JSON_THROW_ON_ERROR);
        if(file_put_contents($file.'.tmp',$json)!==strlen($json)||!rename($file.'.tmp',$file.'.json'))
            throw new RuntimeException('Chưa lưu được yêu cầu.');
    }finally{fclose($lock);}
}
function manageAccount($role,$op):void {
    if($role!=='ADMIN') throw new RuntimeException('Không có quyền.');
    if(in_array($op,['approve','reject'],true)){
        $key=old('requestId');
        if(!preg_match('/^[a-f0-9]{32}$/D',$key)) throw new RuntimeException('Yêu cầu không hợp lệ.');
        $lock=fopen(requestDir().'/queue.lock','c');
        if(!$lock || !flock($lock,LOCK_EX)) throw new RuntimeException('Không mở được hàng chờ.');
        try {
            $r=pending()[$key]??throw new RuntimeException('Yêu cầu đã xử lý.');
            if($op==='approve') school('EXEC dbo.sp_WebAccount @p0,@p1,@p2,@p3,@p4,@p5,@p6',
                 [$op,$r['name'],$r['hash'],'SV',$r['id'],$r['email'],$r['full']]);
            if(!unlink(requestDir().'/'.$key.'.json')) throw new RuntimeException('Đã xử lý nhưng chưa dọn được hàng chờ.');
        }finally{fclose($lock);}
        return;
    }
    $name=accountName();
    if($name===($_SESSION['user']??'')) throw new RuntimeException('Không được thao tác trên chính mình.');
    if($op==='add'){
        $type=value66('VaiTro');
        $id=match($type){'SV'=>value66('MaSV'),'GV'=>value66('MaGV'),'GIAOVU'=>null,default=>throw new RuntimeException('Sai vai trò.')};
        school('EXEC dbo.sp_WebAccount @p0,@p1,@p2,@p3,@p4',[$op,$name,newHash(),$type,$id]);
    }elseif($op==='edit') school('EXEC dbo.sp_WebAccount @p0,@p1,@p2',[$op,$name,newHash()]);
    elseif($op==='delete') school('EXEC dbo.sp_WebAccount @p0,@p1',[$op,$name]);
    else throw new RuntimeException('Thao tác tài khoản không hợp lệ.');
}
