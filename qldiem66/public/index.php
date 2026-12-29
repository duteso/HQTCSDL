<?php
declare(strict_types=1);
if(!in_array($_SERVER['REMOTE_ADDR'],['::1','127.0.0.1'],true)){http_response_code(403);exit;}
header('Cache-Control: no-store');
header("Content-Security-Policy: default-src 'self'; frame-ancestors 'none'; form-action 'self'");
require __DIR__.'/../app/Models/School.php';
require __DIR__.'/../app/helpers.php';
require __DIR__.'/../app/Models/Registration.php';
require __DIR__.'/../app/Controllers/AuthController.php';
require __DIR__.'/../app/Controllers/SchoolController.php';
define('PUBLIC_URL','./');
define('BASE_URL',rtrim(str_replace('\\','/',dirname($_SERVER['SCRIPT_NAME'])),'/').'/');
require __DIR__.'/../app/session.php';
startProjectSession();
if(time()-($_SESSION['last']??time())>1800) $_SESSION=[];
$_SESSION['last']=time();
$_SESSION['csrf']??=bin2hex(random_bytes(24));
$flash=$_SESSION['flash']??null;
unset($_SESSION['flash']);
$me=null;
$title='Đăng nhập';
$page=['file'=>isset($_GET['register'])?'register':'login'];
if(isset($_GET['register'])) $title='Đăng ký';
$tab=is_string($_GET['tab']??null)?$_GET['tab']:'home';
$post=$_SERVER['REQUEST_METHOD']==='POST';
try{
    if($post){
        if(!hash_equals($_SESSION['csrf'],old('csrf'))) throw new RuntimeException('Phiên đã hết hạn. Vui lòng thử lại.');
        $action=old('action');
        if($action==='logout'){
            $_SESSION=[];
            session_destroy();
            header('Location: index.php',true,303);exit;
        }
        if(!isset($_SESSION['user'])){
            if($action==='login') login();
            if($action==='register'){
                registerStudent();
                $_SESSION['flash']=['success','Đã gửi yêu cầu. Đăng nhập sau khi quản trị viên duyệt.'];
            }
            header('Location: index.php',true,303);exit;
        }
    }
    if(isset($_SESSION['user'])){
        $hash=query66('EXEC dbo.sp_WebLogin @p0',[$_SESSION['user']])[0]['MatKhauHash']??null;
        if(!$hash || !hash_equals($_SESSION['stamp']??'',hash('sha256',$hash))) throw new RuntimeException('Vui lòng đăng nhập lại.',50100);
        $me=school('SELECT * FROM dbo.v_Toi')[0]??null;
        if(!$me) throw new RuntimeException('Tài khoản không hoạt động.');
        $role=$me['VaiTro'];
        $nav=menus($role);
        if(!isset($nav[$tab])){http_response_code(403);exit('Bạn không có quyền mở trang này.');}
        $title=$nav[$tab];
        if($post){
            save66($role,$tab,$action);
            $_SESSION['flash']=['success','Đã lưu thay đổi.'];
            header('Location: ?tab='.$tab,true,303);exit;
        }
        $rows=$tab==='home'?[]:getRows($role,$tab);
        $choices=[];
        if($tab==='accounts'){
            $requests=pending();
            foreach(['students'=>'MaSV','teachers'=>'MaGV'] as $source=>$key){
                $choices[$key]=array_diff_key(array_column(getRows($role,$source),'HoTen',$key),
                    array_flip(array_filter(array_column($rows,$key),'is_string')));
            }
        }
        if($tab==='students') $choices['MaLopHC']=array_column(getRows($role,'groups'),'TenLopHC','MaLopHC');
        if(editor($role,$tab) && $tab==='classes'){
            $choices['MaMon']=array_column(getRows($role,'subjects'),'TenMon','MaMon');
            $choices['MaGV']=array_column(getRows($role,'teachers'),'HoTen','MaGV');
        }
        if($tab==='enroll'){
            $choices['MaSV']=array_column(getRows($role,'students'),'HoTen','MaSV');
            $choices['MaLHP']=$choices['MaDen']=array_column($rows,'TenMon','MaLHP');
        }
        $page=['file'=>'dashboard'];
    }
}catch(Throwable $ex){
    $flash=['error',$ex instanceof RuntimeException?$ex->getMessage():'Dữ liệu không hợp lệ.'];
    if(!$me || $ex->getCode()===50100){unset($_SESSION['user']);$me=null;}
    else {
        $page=['file'=>'error'];
        if($post){$_SESSION['flash']=$flash;header('Location: ?tab='.$tab,true,303);exit;}
    }
}
require __DIR__.'/../app/Views/layout.php';

