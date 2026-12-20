<?php
declare(strict_types=1);
final class Registration {
    private static function folder():string {
        $dir=privateDirectory().'/dang-ky';
        if(!is_dir($dir)&&!@mkdir($dir,0700,true)&&!is_dir($dir))throw new RuntimeException('Không mở được nơi lưu đăng ký.');
        return $dir;
    }
    public static function pending():array {
        $rows=[];
        foreach(glob(self::folder().'/*.json')?:[] as $path){
            $data=json_decode((string)@file_get_contents($path),true);
            if(is_array($data))$rows[basename($path,'.json')]=$data;
        }
        return $rows;
    }
    public static function submit():void {
        $id=code('student'); $name=input('fullname',100); $email=strtolower(input('email',150)); $login=strtolower(input('username',20));
        if(!filter_var($email,FILTER_VALIDATE_EMAIL)||!preg_match('/^[a-z0-9_]{2,20}$/D',$login)||str_starts_with($login,'q66_'))
            throw new DomainException('Kiểm tra email và tên đăng nhập. Không dùng tiền tố q66_.');
        if(time()-($_SESSION['sent66']??0)<30)throw new DomainException('Đợi 30 giây trước khi gửi lại.');
        $dir=self::folder();$rows=self::pending();
        if(count($rows)>=200)throw new DomainException('Danh sách chờ đã đầy. Hãy liên hệ quản trị viên.');
        $key=hash('sha256',$id.'|'.$email.'|'.$login);
        $file=$dir.'/'.$key.'.json';
        $json=json_encode(compact('id','name','email','login'),JSON_THROW_ON_ERROR);
        if(!is_file($file)&&file_put_contents($file,$json,LOCK_EX)!==strlen($json))throw new RuntimeException('Không thể lưu yêu cầu.');
        $_SESSION['sent66']=time();
    }
    public static function review(School $model):array {
        if($model->me['VaiTro']!=='ADMIN')throw new DomainException('Chỉ quản trị viên được duyệt.');
        $key=input('request',64);
        if(!preg_match('/^[a-f0-9]{64}$/D',$key))throw new DomainException('Mã yêu cầu sai.');
        $dir=self::folder();
        $lock=fopen($dir.'/review.lock','c');
        if(!$lock||!flock($lock,LOCK_EX))throw new RuntimeException('Không thể khóa yêu cầu.');
        try{
            $row=self::pending()[$key]??null;
            if(!$row)throw new DomainException('Yêu cầu đã được xử lý.');
            $op=input('decision',10);
            $msg='Đã từ chối yêu cầu.';
            $credential=null;
            if($op==='approve'){
                $ok=false;
                foreach($model->directory('SV') as $s){
                    if($s['Ma']===$row['id'] && strcasecmp($s['Email'],$row['email'])===0 && mb_strtolower(trim($s['HoTen']))===mb_strtolower($row['name']))$ok=true;
                }
                if(!$ok)throw new DomainException('Mã, họ tên hoặc email chưa khớp hồ sơ. Kiểm tra mục Sinh viên.');
                $pw=bin2hex(random_bytes(8)).'Aa7!';
                $model->save('user',['ADD','q66_'.$row['login'],'SV',$row['id'],$pw]);
                $msg='Đã duyệt yêu cầu của '.$row['id'].'.';
                $credential=['id'=>$row['id'],'name'=>$row['name'],'login'=>$row['login'],'password'=>$pw];
            }elseif($op!=='reject')throw new DomainException('Lựa chọn không hợp lệ.');
            if(!@unlink($dir.'/'.$key.'.json'))$msg.=' Không xóa được yêu cầu khỏi danh sách chờ.';
            return ['message'=>$msg,'credential'=>$credential];
        }finally{fclose($lock);}
    }
}
