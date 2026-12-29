<?php
function e($s){return htmlspecialchars((string)$s,ENT_QUOTES|ENT_SUBSTITUTE,'UTF-8');}
function old($key){return is_string($_POST[$key]??null)?$_POST[$key]:'';}
function fields($action){
    echo '<input type="hidden" name="csrf" value="'.e($_SESSION['csrf']).'"><input type="hidden" name="action" value="'.e($action).'">';
}
function roleName($role){
    return ['ADMIN'=>'Quản trị viên','GIAOVU'=>'Giáo vụ','SV'=>'Sinh viên','GV'=>'Giảng viên'][$role];
}
function menus($role){
    $catalog=['students'=>'Sinh viên','teachers'=>'Giảng viên','subjects'=>'Môn học','groups'=>'Lớp hành chính','majors'=>'Chuyên ngành','classes'=>'Lớp học phần'];
    return ['home'=>'Tổng quan']+match($role){
        'ADMIN'=>['accounts'=>'Tài khoản']+$catalog,
        'GIAOVU'=>$catalog+['enroll'=>'Xếp và chuyển lớp','report'=>'Thống kê'],
        'GV'=>['classes'=>'Lớp phụ trách','grades'=>'Nhập điểm','report'=>'Thống kê','profile'=>'Hồ sơ cá nhân'],
        'SV'=>['classes'=>'Lớp của tôi','results'=>'Kết quả học tập','profile'=>'Hồ sơ cá nhân']
    };
}
