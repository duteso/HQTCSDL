<?php
// The order of fields matches the parameters of each stored procedure.
const EDITORS=[
    'students'=>['sp_LuuSinhVien','MaSV HoTen NgaySinh GioiTinh Email DienThoai DiaChi MaLopHC'],
    'teachers'=>['sp_LuuGiangVien','MaGV HoTen Email DienThoai BoMon'],
    'subjects'=>['sp_LuuMonHoc','MaMon TenMon SoTinChi'],
    'classes'=>['sp_LuuLopHocPhan','MaLHP MaMon MaGV HocKy NamHoc SiSoToiDa']
];
const SOURCES=[
    'accounts'=>'v_TaiKhoanChiTiet','students'=>'v_SinhVienChiTiet','teachers'=>'v_GiangVienChiTiet',
    'subjects'=>'MonHoc','classes'=>'v_LopHocPhanChiTiet','majors'=>'ChuyenNganh','groups'=>'LopHanhChinh',
    'grades'=>'v_BangDiem','results'=>'v_DiemCaNhan','profile'=>'v_HoSoCaNhan'
];
function editor($role,$tab){
    return in_array($role,['ADMIN','GIAOVU'],true) ? (EDITORS[$tab]??null) : null;
}
function getRows($role,$tab){
    if(!isset(menus($role)[$tab])) throw new RuntimeException('Không có quyền.');
    if($tab==='report'||$tab==='enroll') return school('EXEC dbo.sp_ThongKe');
    $source=$tab==='classes' && $role!=='ADMIN' ? 'v_LopHocPhan' : SOURCES[$tab];
    return school("SELECT * FROM dbo.$source ORDER BY 1");
}
function value66($key,$optional=false,$max=15){
    $v=trim(old($key));
    if($v==='' && $optional) return null;
    if($v==='' || mb_strlen($v)>$max) throw new RuntimeException("Kiểm tra trường $key (tối đa $max ký tự).");
    if(in_array($key,['HocKy','SoTinChi','NamHoc','SiSoToiDa'],true) && !filter_var($v,FILTER_VALIDATE_INT,['options'=>['min_range'=>1,'max_range'=>2147483647]]))
        throw new RuntimeException('Cần nhập số nguyên dương.');
    if(str_starts_with($key,'Ma') && !preg_match('/^[a-zA-Z0-9_.-]+$/D',$v)) throw new RuntimeException('Mã không hợp lệ.');
    if($key==='Email' && !filter_var($v,FILTER_VALIDATE_EMAIL)) throw new RuntimeException('Email không hợp lệ.');
    if($key==='DienThoai' && !preg_match('/^[+0-9 ().-]+$/D',$v)) throw new RuntimeException('Số điện thoại không hợp lệ.');
    if($key==='NgaySinh' && ((DateTime::createFromFormat('!Y-m-d',$v) ?: null)?->format('Y-m-d')!==$v)) throw new RuntimeException('Ngày sinh không hợp lệ.');
    if(in_array($key,['DiemQT','DiemThi'])){
        $v=str_replace(',','.',$v);
        if(!preg_match('/^\d{1,2}(\.\d{1,2})?$/D',$v)||$v>10) throw new RuntimeException('Điểm từ 0 đến 10, tối đa 2 chữ số thập phân.');
    }
    return $v;
}
function save66($role,$tab,$action){
    if(!isset(menus($role)[$tab])) throw new RuntimeException('Không có quyền.');
    if($tab==='accounts' && $action!=='toggle'){
        manageAccount($role,$action);
        return;
    }
    $edit=editor($role,$tab);
    if($edit && in_array($action,['THEM','SUA','XOA'],true)){
        [$proc,$columns]=$edit;
        $args=[$action];
        $length=['HoTen'=>100,'DiaChi'=>255,'GioiTinh'=>10,'Email'=>$tab==='teachers'?150:100,
            'DienThoai'=>$tab==='teachers'?20:15,'BoMon'=>100,'TenMon'=>100];
        foreach(explode(' ',$columns) as $key){
            $args[]=value66($key,in_array($key,['NgaySinh','GioiTinh','DiaChi','BoMon','DienThoai']),$length[$key]??15);
            if($action==='XOA') break;
        }
        $params=implode(',',array_map(fn($i)=>'@p'.$i,array_keys($args)));
        return school("EXEC dbo.$proc $params",$args);
    }
    $sv=fn()=>value66('MaSV');
    $hp=fn()=>value66('MaLHP');
    return match("$tab/$action"){
        'accounts/toggle'=>school('EXEC dbo.sp_User66 @p0,@p1',[value66('TenDangNhap',false,40),value66('HoatDong',false,1)==='1'?1:0]),
        'grades/grade'=>school('EXEC dbo.sp_CapNhatDiem @p0,@p1,@p2,@p3',[$sv(),$hp(),value66('DiemQT',true),value66('DiemThi',true)]),
        'profile/contact'=>school('EXEC dbo.sp_LienHe66 @p0,@p1',[value66('Email',false,$role==='GV'?150:100),value66('DienThoai',true,$role==='GV'?20:15)]),
        'enroll/add'=>school('EXEC dbo.sp_XepSinhVien @p0,@p1',[$sv(),$hp()]),
        'enroll/move'=>school('EXEC dbo.sp_ChuyenLop @p0,@p1,@p2',[$sv(),$hp(),value66('MaDen')]),
        'enroll/remove'=>school('EXEC dbo.sp_ChuyenLop @p0,@p1,NULL',[$sv(),$hp()]),
        default=>throw new RuntimeException('Thao tác không được phép.')
    };
}

