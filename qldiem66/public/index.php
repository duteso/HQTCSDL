<?php
declare(strict_types=1);
if (!in_array($_SERVER['REMOTE_ADDR']??'', ['127.0.0.1','::1','::ffff:127.0.0.1'],true)) {
    http_response_code(403); exit('Chỉ mở trên máy cài đặt.');
}
ini_set('display_errors','0');
require_once dirname(__DIR__).'/app/paths.php';
define('BASE_URL', projectBaseUrl());
define('PUBLIC_URL', BASE_URL.'public/');
if (!empty($_SERVER['PATH_INFO'])) { http_response_code(404); exit; }
require_once dirname(__DIR__).'/app/session.php';
startProjectSession();
header('Content-Type: text/html; charset=utf-8');
header('Cache-Control: no-store');
header("Content-Security-Policy: default-src 'self'; frame-ancestors 'none'; form-action 'self'; base-uri 'none'");
header('X-Content-Type-Options: nosniff');
define('BASE',dirname(__DIR__));
require BASE.'/app/helpers.php';
require BASE.'/app/Models/Registration.php';
require BASE.'/app/Models/School.php';
require BASE.'/app/Controllers/AuthController.php';
require BASE.'/app/Controllers/SchoolController.php';
require BASE.'/app/startup.php';
$auth=new AuthController($cfg);
$flash=$_SESSION['flash']??null;
unset($_SESSION['flash']);
$oldInput=$_SESSION['old']??[];
unset($_SESSION['old']);
$GLOBALS['oldInput']=is_array($oldInput)?$oldInput:[];
$me=null;
$page=['file'=>'login','title'=>'Đăng nhập'];
if(isset($_GET['register']))$page=['file'=>'register','title'=>'Đăng ký'];
$post=$_SERVER['REQUEST_METHOD']==='POST';
$who=null;
try {
    if ($post) {
        $sent=$_POST['csrf']??null;
        if (!is_string($sent) || !is_string($_SESSION['csrf']??null) || !hash_equals($_SESSION['csrf'],$sent)) {
            $_SESSION['flash']=['bad','Biểu mẫu hết hạn hoặc phiên đã thay đổi. Vui lòng nhập lại và gửi biểu mẫu mới.'];
            go(isset($_GET['register']) ? ['register'=>1] : array_intersect_key($_GET,array_flip(['tab','id','edit','view','new'])));
        }
        $action=input('action',20);
        if ($action==='logout') { $auth->logout(); go(); }
        if ($action==='register' && !isset($_SESSION['user'])) {
            Registration::submit();
            $_SESSION['flash']=['ok','Đã gửi yêu cầu. Liên hệ quản trị viên để nhận mật khẩu sau khi duyệt.'];
            go();
        }
        if ($action==='login') $auth->login();
    }
    $who=$auth->resume();
    if ($who) {
        $me=$who->me;
        $controller=new SchoolController($who);
        if ($post && $action==='dismiss_cred'){
            unset($_SESSION['approved_cred']);
            go(['tab'=>'accounts']);
        }
        if ($post && $action==='registration'){
            $reviewed=Registration::review($who);
            $_SESSION['flash']=['ok',$reviewed['message']];
            if ($reviewed['credential']) $_SESSION['approved_cred']=$reviewed['credential'];
            go(['tab'=>'accounts']);
        }
        if ($post) $controller->post($action);
        $page=$controller->page();
    } elseif ($post) {
        throw new DomainException('Bạn cần đăng nhập lại.');
    }
} catch (Throwable $e) {
    $msg=friendly($e);
    $keep=[];
    if ($post && is_array($_POST)) {
        foreach ($_POST as $k=>$v) {
            if (!is_string($v) || in_array($k,['password','newpass','csrf'],true)) continue;
            $keep[$k]=mb_substr($v,0,300,'UTF-8');
        }
    }
    if ($who && $post) {
        $_SESSION['flash']=['bad',$msg];
        $_SESSION['old']=$keep;
        $back=[];
        foreach (['tab','id','edit','view','new'] as $key) if (isset($_GET[$key]) && is_string($_GET[$key])) $back[$key]=$_GET[$key];
        go($back);
    }
    if($who && !$post && !empty($_GET)){
        $_SESSION['flash']=['bad',$msg]; go();
    }
    $auth->logout();
    $me=null;
    $GLOBALS['oldInput']=$keep;
    $flash=['bad',$msg];
}
$_SESSION['csrf']??=bin2hex(random_bytes(32));
if (!session_write_close()) {
    http_response_code(503); exit('Không thể lưu phiên làm việc.');
}
renderPage($page,$me,$flash);
