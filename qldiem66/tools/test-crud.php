<?php
declare(strict_types=1);
if(PHP_SAPI!=='cli') exit;
require_once __DIR__.'/common.php';
require_once $root.'/app/helpers.php';
require_once $root.'/app/Models/School.php';
require_once $root.'/app/Controllers/SchoolController.php';

function checkPortal66(array $cfg,string $passwordFile):void {
    $pw=loadPrivate($passwordFile);
    $cases=['admin'=>'ADMIN','giaovu'=>'GIAOVU','tk'=>'TK','gv01'=>'GV','sv01'=>'SV'];
    $_SESSION=['csrf'=>'cli'];
    $checked=0;$attempts=0;
    foreach($cases as $name=>$r){
        if(empty($pw[$name]))continue;
        try{$model=new School($cfg,'q66_'.$name,$pw[$name]);}
        catch(Throwable $e){
            if($e instanceof DomainException || ($e instanceof PDOException && in_array((int)($e->errorInfo[1]??0),[1044,1045],true))){
                echo "Bỏ qua tài khoản mẫu đã khóa/đổi thông tin: $name\n"; continue;
            }
            throw $e;
        }
        if($model->me['VaiTro']!==$r)continue;
        $checked++;
        $controller=new SchoolController($model);
        $routes=[];
        foreach(menus66($r) as $tab=>$label) $routes[]=['tab'=>$tab];
        if(in_array($r,['GIAOVU','ADMIN'],true)){
            $routes[]=['tab'=>'student','new'=>'1']; $routes[]=['tab'=>'teacher','new'=>'1'];
            foreach(['student'=>'SV','teacher'=>'GV'] as $tab=>$kind){
                $first=$model->directory($kind)[0]['Ma']??null;
                if($first){$routes[]=['tab'=>$tab,'view'=>$first];$routes[]=['tab'=>$tab,'edit'=>$first];}
            }
        }
        if($r==='ADMIN')$routes[]=['tab'=>'accounts','new'=>'1'];
        if($r!=='SV'){
            $first=$model->classes()[0]['MaLHP']??null;
            if($first)$routes[]=['tab'=>'classes','id'=>$first];
        }
        foreach($routes as $args){
            $_GET=$args;
            $view=$controller->page();
            ob_start();
            try {renderPage($view,$model->me,null);$html=ob_get_contents();}
            finally {ob_end_clean();}
            if(!str_contains($html,'</html>')||!str_contains($html,'Đăng xuất')||$view['tab']!==$args['tab'])
                throw new RuntimeException("Lỗi màn hình $name / ".$args['tab']);
            $attempts++;
        }
        echo "[OK] Giao diện $r\n";
    }
    echo "Đã kiểm tra $attempts lượt mở trang cho $checked vai trò.\n";
    if(empty($pw['giaovu'])){echo "Chưa chạy thử CRUD do thiếu đăng nhập mẫu.\n";return;}
    $dsn='mysql:host='.$cfg['host'].';port='.$cfg['port'].';dbname='.$cfg['name'].';charset=utf8mb4';
    try{$test=new PDO($dsn,'q66_giaovu',$pw['giaovu'],[PDO::ATTR_ERRMODE=>PDO::ERRMODE_EXCEPTION]);}
    catch(PDOException $e){if(($e->errorInfo[1]??0)==1045){echo "Mật khẩu mẫu thay đổi. Bỏ qua kiểm thử ghi.\n";return;}throw $e;}
    $test->exec('SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci');
    $test->setAttribute(PDO::ATTR_EMULATE_PREPARES,false);
    echo "[OK] Đối chiếu CRUD: ".$test->query("SELECT @@collation_connection")->fetchColumn()."\n";
    if($test->query('SELECT VaiTro FROM v_Toi')->fetchColumn()!=='GIAOVU'){echo "Bỏ qua thử ghi vì tài khoản giáo vụ đã thay đổi.\n";return;}
    $id='TEST'.strtoupper(bin2hex(random_bytes(5)));
    $test->beginTransaction();
    try{
        $save=$test->prepare('CALL sp_HoSo66(?,?,?,?,?,?,?,?,?,?,?)');
        $read=$test->prepare('SELECT HoTen FROM v_DanhBa66 WHERE Loai COLLATE utf8mb4_unicode_ci=? AND Ma=?');
        $del=$test->prepare('CALL sp_Xoa66(?,?)');
        foreach(['SV','GV'] as $kind){
            foreach([0,1] as $edit){
                $label=$edit?'Sau khi sửa':'Mới tạo';
                echo "Thử $kind ".($edit?'sửa':'thêm')." và đọc lại\n";
                $save->execute([$kind,$id,$label,'DEMO',$id.'@example.org',null,null,null,null,null,$edit]);
                $save->closeCursor();$read->execute([$kind,$id]);
                if($read->fetchColumn()!==$label)throw new RuntimeException("Kiểm tra lưu $kind thất bại.");
                $read->closeCursor();
            }
            $del->execute([$kind,$id]);$del->closeCursor();
            $read->execute([$kind,$id]);
            if($read->fetchColumn()!==false)throw new RuntimeException("Kiểm tra xóa $kind thất bại.");
            $read->closeCursor();
            echo "[OK] Thêm, xem, sửa, xóa $kind\n";
        }
    }finally{if($test->inTransaction())$test->rollBack();}
}
if(realpath($_SERVER['SCRIPT_FILENAME']??'')===__FILE__)checkPortal66($config,$passfile);
