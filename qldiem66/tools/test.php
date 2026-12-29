<?php
if(PHP_SAPI!=='cli') exit;
require __DIR__.'/../app/helpers.php';
require __DIR__.'/../app/Controllers/SchoolController.php';
define('PUBLIC_URL','./');
set_error_handler(function($n,$s){throw new Exception($s);});
function check66($ok,$msg){if(!$ok) throw new Exception($msg);}
function school($sql,$args=[]){
    global $lastCall;
    $lastCall=[$sql,$args];
    return [];
}
$_SESSION=['csrf'=>'test'];
$flash=null;
$page=['file'=>'dashboard'];
$choices=[];
$count=0;
$permissions=file_get_contents(__DIR__.'/../database/05_roles.sql');
foreach(['ADMIN','GIAOVU','GV','SV'] as $role){
    $nav=menus($role);
    $me=['TenDangNhap'=>'q66_test','VaiTro'=>$role];
    foreach($nav as $tab=>$title){
        $rows=[];
        if($tab!=='home'){
            getRows($role,$tab);
            preg_match('/dbo\.(\w+)/',$lastCall[0],$m);
            check66(preg_match('/GRANT (SELECT|EXECUTE) ON dbo\.'.$m[1].' TO [^;]*q66_r_'.strtolower($role).'\b/',$permissions),"Quyền $role $tab");
            $rows=[['MaSV'=>'SV01','MaGV'=>'GV01','MaMon'=>'CSDL','MaLHP'=>'HP01','HoTen'=>'Sơn <test>','HoatDong'=>true,'TenDangNhap'=>'q66_sv01','DiemQT'=>8,'DiemThi'=>7.5]];
        }
        ob_start();
        require __DIR__.'/../app/Views/layout.php';
        $html=ob_get_clean();
        check66(str_contains($html,$title)&& !str_contains($html,'<test>'),"HTML $role $tab");
        $count++;
    }
}
echo "$count trang mô phỏng cho 4 vai trò.\n";
$_POST=['MaSV'=>'SV01','MaLHP'=>'HP01','MaDen'=>'HP03','DiemQT'=>'8','DiemThi'=>'7,5','MaMon'=>'CSDL','TenMon'=>'Cơ sở dữ liệu','SoTinChi'=>'3','TenDangNhap'=>'q66_sv02','HoatDong'=>'0','Email'=>'test@example.org','MaGV'=>'GV01','HoTen'=>'Thế Sơn','MaLopHC'=>'66HTTT1','HocKy'=>'1','NamHoc'=>'2026','SiSoToiDa'=>'40'];
foreach(EDITORS as $tab=>[$proc,$cols]){
    foreach(['THEM','SUA','XOA'] as $op){
        save66('ADMIN',$tab,$op);
        check66(str_contains($lastCall[0],$proc)&&count($lastCall[1])===($op==='XOA'?2:count(explode(' ',$cols))+1),$tab);
    }
}
foreach([['GV','grades','grade'],['GIAOVU','enroll','move'],['GIAOVU','enroll','add'],['GIAOVU','enroll','remove'],['ADMIN','accounts','toggle'],['SV','profile','contact']] as $case){
    save66(...$case);
    if($case[1]==='grades') check66($lastCall[1]===['SV01','HP01','8','7.5'],'Điểm');
}
$_POST['DiemThi']='10.01';
foreach([['GV','grades','grade'],['SV','grades','grade'],['GV','classes','XOA'],['ADMIN','enroll','add'],['GIAOVU','accounts','toggle']] as $case){
    try{save66(...$case);}catch(RuntimeException $e){continue;}
    throw new Exception('Phải từ chối '.implode(' ',$case));
}
echo "Đạt 18 ca ánh xạ thao tác và 5 ca từ chối.\n";
require __DIR__.'/../app/Models/Registration.php';
$dir=sys_get_temp_dir().'/test66_'.bin2hex(random_bytes(6));
putenv('HOCVU_QUEUE='.$dir);
$_SESSION['user']='q66_admin';
$_POST+=['newPassword'=>'test-password','repeatPassword'=>'test-password','VaiTro'=>'SV'];
registerStudent();
$request=pending();
check66(count($request)===1 && password_verify('test-password',current($request)['hash']),'Đăng ký');
try{registerStudent();throw new Exception('Trùng hồ sơ');}catch(RuntimeException $e){}
$_POST['requestId']=array_key_first($request);
try{save66('SV','accounts','approve');throw new Exception('Sai quyền');}catch(RuntimeException $e){}
save66('ADMIN','accounts','approve');
check66(!pending() && $lastCall[1][3]==='SV' && $lastCall[1][4]==='SV01','Duyệt');
registerStudent();
$_POST['requestId']=array_key_first(pending());
save66('ADMIN','accounts','reject');
check66(!pending(),'Từ chối');
foreach(['add','edit','delete'] as $op){
 save66('ADMIN','accounts',$op);
 check66($lastCall[1][0]===$op && $lastCall[1][1]==='q66_sv02',$op);
}
unlink($dir.'/queue.lock');
rmdir($dir);
echo "Đạt kiểm thử đăng ký, chống trùng, phân quyền, duyệt, từ chối, thêm, sửa và xóa tài khoản (SQL mô phỏng).\n";
