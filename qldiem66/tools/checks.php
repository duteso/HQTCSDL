<?php
declare(strict_types=1);
if (PHP_SAPI!=='cli') exit;
require_once dirname(__DIR__).'/app/Models/School.php';
require_once dirname(__DIR__).'/app/helpers.php';
require_once dirname(__DIR__).'/app/Controllers/SchoolController.php';
function blocked(callable $fn,string $label,array $codes=[1644]):void {
    try { $fn(); }
    catch(PDOException $ex) {
        if (!in_array((int)($ex->errorInfo[1]??0),$codes,true)) throw $ex;
        echo "[OK] Chặn $label\n";return;
    }
    throw new RuntimeException("Lẽ ra phải chặn $label");
}
function runChecks(PDO $db,array $cfg,array $pw,bool $initial=false):void {
    $counts=[
        "TABLES WHERE TABLE_TYPE='BASE TABLE' AND TABLE_SCHEMA"=>5,
        "TABLES WHERE TABLE_TYPE='VIEW' AND TABLE_SCHEMA"=>9,
        "ROUTINES WHERE ROUTINE_TYPE='FUNCTION' AND ROUTINE_SCHEMA"=>5,
        "ROUTINES WHERE ROUTINE_TYPE='PROCEDURE' AND ROUTINE_SCHEMA"=>17,
        "TRIGGERS WHERE TRIGGER_SCHEMA"=>5
    ];
    foreach ($counts as $filter=>$n) {
        $actual=$db->query("SELECT COUNT(*) FROM information_schema.$filter=DATABASE()")->fetchColumn();
        ensure((int)$actual===$n,"$n / $filter");
    }
    ensure((bool)$db->query("SELECT fn_DiemTongKet(8,7)=7.4 AND fn_DiemTongKet(6,3)=4.2
      AND fn_DiemTongKet(6,0)=2.4 AND fn_DiemTongKet(6,NULL) IS NULL")->fetchColumn(),'Công thức, điểm 0 và NULL');
    $people=[];
    foreach (['admin','giaovu','gv01','gv02','tk','sv01','sv02','sv03'] as $u) {
        $people[$u]=new School($cfg,'q66_'.$u,$pw[$u]);
    }
    $sv=$people['sv01'];$gv=$people['gv01'];$other=$people['gv02'];$vu=$people['giaovu'];$tk=$people['tk'];
    ensure(count($people['admin']->accounts())>=8 && count($vu->profiles('SV'))>=3 && count($vu->profiles('GV'))>=2,'Đăng nhập và đọc hồ sơ');
    $dsn='mysql:host='.$cfg['host'].';port='.$cfg['port'].';dbname='.$cfg['name'].';charset=utf8mb4';
    $direct=new PDO($dsn,'q66_sv01',$pw['sv01'],[PDO::ATTR_ERRMODE=>PDO::ERRMODE_EXCEPTION]);
    blocked(fn()=>$direct->query('SELECT * FROM KetQuaHocTap'),'đọc bảng gốc bằng SV01',[1142,1143]);
    blocked(fn()=>$sv->save('score',['HP01','SV01',9,9]),'SV gọi thủ tục nhập điểm',[1370,1142]);
    ensure(!array_filter($sv->mine(),fn($r)=>$r['MaSV']!=='SV01'),'SV01 không thấy bạn cùng lớp');
    ensure(!array_filter($other->classes(),fn($r)=>$r['MaGV']!=='GV02'),'GV02 chỉ thấy lớp mình dạy');
    ensure(!$other->grades('HP04'),'GV02 không thấy danh sách HP04 của GV01');
    $records=array_column($sv->mine(),'DiemTK','MaLHP');
    ensure((float)($records['HP04']??-1)===8.4,'Điểm đã công bố của SV01 trong HP04');
    ensure((int)($tk->stats('HP04')['SiSo']??0)===2,'Thống kê lớp đã công bố');
    blocked(fn()=>$gv->save('score',['HP04','SV01',9,8]),'ghi vào lớp đã công bố');
    if (!$initial) return;
    if (!defined("BASE_URL")) define("BASE_URL", projectBaseUrl());
    if (!defined("PUBLIC_URL")) define("PUBLIC_URL", BASE_URL."public/");
    // Chạy thật các controller và view trên CLI trước khi bàn giao.
    $_SESSION=['csrf'=>'kiem-tra-noi-bo'];
    ob_start();
    renderPage(['file'=>'login','title'=>'Đăng nhập'],null,null);
    $html=ob_get_clean();
    ensure(str_contains($html,'name="password"'),'Trang đăng nhập');
    foreach ([['admin',[]],['giaovu',[]],['giaovu',['tab'=>'student']],['giaovu',['tab'=>'teacher']],
        ['giaovu',['id'=>'HP01']],['gv01',[]],['gv01',['id'=>'HP01']],['tk',['id'=>'HP04']],['sv01',[]]] as [$login,$route]) {
        $_GET=$route;
        $m=$people[$login];
        $page=(new SchoolController($m))->page();
        ob_start();
        renderPage($page,$m->me,null);
        $html=ob_get_clean();
        ensure(str_contains($html,'</html>') && str_contains($html,'Đăng xuất') &&
          (!isset($route['id']) || $page['file']==='detail'),'Giao diện '.$login.' / '.$page['file']);
    }
    $_GET=[];
    ensure(!isset($records['HP01']),'HP01 chưa công bố');
    $stage=array_column($gv->classes(),'TrangThai','MaLHP')['HP01']??'';
    if ($stage==='CHO_DUYET') $tk->save('review',['HP01','TRA']);
    if (in_array('SV01',array_column($vu->grades('HP03'),'MaSV'),true)) $vu->save('transfer',['HP03','HP01','SV01']);
    foreach (['SV01','SV02'] as $id) $gv->save('score',['HP01',$id,null,null]);
    blocked(fn()=>$other->save('score',['HP01','SV01',8,7]),'GV02 chấm sai lớp');
    blocked(fn()=>$gv->save('score',['HP01','SV01',11,7]),'điểm 11');
    blocked(fn()=>$vu->save('enroll',['HP01','SV01','THEM']),'xếp trùng');
    blocked(fn()=>$vu->save('transfer',['HP01','HP02','SV01']),'chuyển vào lớp đầy');
    $db->beginTransaction();
    try {
        $count=$db->exec("DELETE FROM KetQuaHocTap WHERE MaLHP='HP01' AND MaSV='SV01'");
        ensure($count===1,'Xóa thử một dòng trong giao dịch');
        blocked(fn()=>$db->exec("INSERT INTO KetQuaHocTap(MaLHP,MaSV) VALUES('HP02','SV01')"),'trigger chặn lớp đầy sau bước xóa');
    } finally { if ($db->inTransaction()) $db->rollBack(); }
    ensure(in_array('SV01',array_column($vu->grades('HP01'),'MaSV'),true),'ROLLBACK khôi phục SV01');
    $vu->save('transfer',['HP01','HP03','SV01']);
    ensure(count($vu->grades('HP03'))===1,'Chuyển lớp hợp lệ');
    $vu->save('transfer',['HP03','HP01','SV01']);
    $gv->save('score',['HP01','SV01',8,7]);
    $gv->save('score',['HP01','SV02',6,null]);
    blocked(fn()=>$gv->save('review',['HP01','GUI']),'gửi khi thiếu điểm');
    $gv->save('score',['HP01','SV02',6,3]);
    $gv->save('review',['HP01','GUI']);
    blocked(fn()=>$gv->save('score',['HP01','SV01',10,10]),'sửa khi chờ duyệt');
    ensure(count($tk->grades('HP01'))===2,'Trưởng khoa nhận bảng điểm');
    $tk->save('review',['HP01','TRA']);
    foreach (['SV01','SV02'] as $id) $gv->save('score',['HP01',$id,null,null]);
    ensure(count($gv->grades('HP01'))===2,'Trả lớp về trạng thái ban đầu');
}
