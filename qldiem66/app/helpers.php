<?php
declare(strict_types=1);
function e($s): string {return htmlspecialchars((string)$s,ENT_QUOTES|ENT_SUBSTITUTE,'UTF-8');}
function go(array $args=[]): void {
    if (session_status() === PHP_SESSION_ACTIVE && !session_write_close()) {
        http_response_code(503); exit('Không thể lưu phiên làm việc.');
    }
    header('Location: '.PUBLIC_URL.'index.php'.($args?'?'.http_build_query($args):''),true,303); exit;
}
function input(string $key,int $max,bool $optional=false):string {
    $v=$_POST[$key]??null;
    if (!is_string($v) || (!$optional && trim($v)==='') || mb_strlen(trim($v),'UTF-8')>$max)
        throw new DomainException('Kiểm tra trường còn trống hoặc vượt độ dài cho phép.');
    return trim($v);
}
function code(string $key):string {
    $v=strtoupper(input($key,15));
    if (!preg_match('/^[A-Z0-9_]+$/D',$v)) throw new DomainException('Mã chỉ gồm chữ không dấu, số và dấu gạch dưới.');
    return $v;
}
function integer(string $key,int $min,int $max):int {
    $v=filter_var(input($key,8),FILTER_VALIDATE_INT);
    if ($v===false || $v<$min || $v>$max) throw new DomainException('Giá trị số không hợp lệ.');
    return $v;
}
function friendly(Throwable $e): string {
    if ($e instanceof DomainException) return $e->getMessage();
    if ($e instanceof PDOException) {
        if ($e->getCode()==='45000') return $e->errorInfo[2]??'Vi phạm quy tắc nghiệp vụ.';
        $out=match((int)($e->errorInfo[1]??0)) {
            1045=>'Sai tài khoản hoặc mật khẩu.',
            2002,2003=>'Không kết nối được MariaDB. Kiểm tra MySQL và cổng trong XAMPP.',
            1049=>'Không tìm thấy qldiem66_demo. Kiểm tra máy chủ và cổng MariaDB.',
            1044,1142,1370=>'Tài khoản không có quyền thực hiện thao tác này.',
            1062=>'Trùng mã, email hoặc sinh viên trong lớp.',
            1451,1452=>'Hồ sơ đang được dùng hoặc mã tham chiếu không tồn tại.',
            4025,3819=>'Dữ liệu vi phạm ràng buộc của bảng.',
            1205,1213=>'Dữ liệu đang được cập nhật. Vui lòng thử lại.',
            default=>null
        };
        if ($out) return $out;
    }
    error_log('QLD66 '.get_class($e).' '.$e->getCode().' '.$e->getFile().':'.$e->getLine());
    return 'Có lỗi xử lý. Kiểm tra nhật ký Apache và cấu hình PHP.';
}
function hidden(string $key,$value):void {
    echo '<input type="hidden" name="'.e($key).'" value="'.e($value).'">';
}
function fields(string $action,array $data=[]):void {
    foreach (['action'=>$action,'csrf'=>$_SESSION['csrf']]+$data as $k=>$v) hidden($k,$v);
}
function old(string $key, $default='', ?string $action=null): string {
    $data = $GLOBALS['oldInput'] ?? [];
    if (!is_array($data) || ($action !== null && ($data['action'] ?? '') !== $action)) {
        return (string)$default;
    }
    $val = $data[$key] ?? null;
    return is_string($val) ? $val : (string)$default;
}
function oldScore(string $classId, string $studentId, string $field, $default): string {
    $data = $GLOBALS['oldInput'] ?? [];
    if (!is_array($data) || ($data['action'] ?? '') !== 'score'
        || strtoupper(trim((string)($data['class'] ?? ''))) !== strtoupper($classId)
        || strtoupper(trim((string)($data['student'] ?? ''))) !== strtoupper($studentId)) {
        return (string)$default;
    }
    $val = $data[$field] ?? null;
    return is_string($val) ? $val : (string)$default;
}
function point($n):string { return $n===null?'—':str_replace('.',',',rtrim(rtrim(number_format((float)$n,2,'.',''),'0'),'.')); }
function badge(string $s):string {
    $labels=['MO'=>'Đang mở','CHO_DUYET'=>'Chờ duyệt','DA_CONG_BO'=>'Đã công bố','ON'=>'Hoạt động','OFF'=>'Đã khóa'];
    return '<span class="badge '.e($s).'">'.e($labels[$s]??$s).'</span>';
}
function roleName(string $r):string {
    return ['GV'=>'Giảng viên','SV'=>'Sinh viên','ADMIN'=>'Quản trị viên','GIAOVU'=>'Giáo vụ khoa','TK'=>'Trưởng khoa'][$r]??'';
}
function renderPage(array $page,?array $me,?array $flash): void {
    $role=$me['VaiTro']??'';
    extract($page,EXTR_SKIP);
    require __DIR__.'/Views/layout.php';
}

function menus66(string $role):array {
    $base=['home'=>'Tổng quan'];
    $staff=['student'=>'Sinh viên','teacher'=>'Giảng viên','classes'=>'Lớp học phần'];
    return $base+match($role){
        'ADMIN'=>$staff+['accounts'=>'Tài khoản'],
        'GIAOVU'=>$staff,
        'TK'=>['classes'=>'Duyệt bảng điểm','student'=>'Sinh viên','teacher'=>'Giảng viên','report'=>'Thống kê'],
        'GV'=>['classes'=>'Lớp giảng dạy','mine'=>'Hồ sơ cá nhân'],
        'SV'=>['mine'=>'Hồ sơ cá nhân','roster'=>'Lớp của tôi','personal'=>'Kết quả học tập'],
        default=>[]
    };
}
function actionRemove(string $kind,string $id):void { ?>
<form method="post" data-confirm="Xóa <?=e($id)?>? Thao tác này không thể hoàn tác."><?php fields('remove',compact('kind','id')) ?><button class="danger">Xóa</button></form>
<?php }
function search66(string $label):void { ?><label class="search"><input type="search" data-filter placeholder="<?=e($label)?>" aria-label="<?=e($label)?>"></label><?php }
function pager66():void { ?><div class="row spread pagination"><span data-range></span><div class="row"><button type="button" data-prev class="light">Trước</button><button type="button" data-next class="light">Sau</button></div></div><?php }
