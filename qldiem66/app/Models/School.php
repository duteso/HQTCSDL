<?php
require_once __DIR__.'/../../config.php';

function query66(string $sql, array $args=[], ?string $user=null, string $database=DATABASE, bool $script=false): array {
    $exe=__DIR__.'/../../tools/SqlBridge.exe';
    if (!is_file($exe)) throw new RuntimeException('Hãy chạy ChayWeb.cmd để khởi tạo kết nối.');
    $proc=proc_open([$exe], [['pipe','r'],['pipe','w'],['pipe','w']], $pipes);
    if (!$proc) throw new RuntimeException('Không khởi động được kết nối.');
    $server=SERVER66;
    $web=PHP_SAPI!=='cli' || $user!==null;
    $payload=json_encode(compact('web','server','database','sql','user','args','script'),JSON_THROW_ON_ERROR|JSON_UNESCAPED_UNICODE);
    for($offset=0;$offset<strlen($payload);$offset+=$written){
        $written=fwrite($pipes[0],substr($payload,$offset));
        if(!$written) throw new RuntimeException('Không gửi được truy vấn.');
    }
    fclose($pipes[0]);
    $result=stream_get_contents($pipes[1]);
    fclose($pipes[1]);
    fclose($pipes[2]);
    proc_close($proc);
    $out=json_decode($result,true);
    if(isset($out['rows'])) return $out['rows'];
    $n=$out['number']??-1;
    $error=$out['error']??'Không nhận được dữ liệu từ SQL Server.';
    if(PHP_SAPI==='cli'||($n>=50000 && $n<50200)) throw new RuntimeException($error,$n);
    throw new RuntimeException(match($n){
        2627,2601=>'Mã hoặc email đã tồn tại.',
        547=>'Kiểm tra dữ liệu liên kết và các ràng buộc trước khi lưu.',
        229,15517=>'Tài khoản chưa được cấp quyền.',
        245,8114,8115,2628,8152=>'Kiểm tra định dạng và độ dài dữ liệu.',
        default=>'Không truy cập được SQL Server. Kiểm tra cửa sổ ChayWeb.cmd.'
    },$n);
}

function school(string $sql, array $args=[]): array {
    $user=$_SESSION['user']??'';
    if(!preg_match('/^q66_[a-z0-9_]{1,36}$/D',$user)) throw new RuntimeException('Phiên không hợp lệ.');
    return query66($sql,$args,$user);
}
