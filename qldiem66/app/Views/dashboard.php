<?php
$labels=[
 'MaSV'=>'Mã SV','HoTen'=>'Họ tên','MaGV'=>'Mã GV','MaLHP'=>'Mã lớp HP','MaMon'=>'Mã môn','TenMon'=>'Tên môn',
 'HocKy'=>'Học kỳ','NamHoc'=>'Năm học','SiSoToiDa'=>'Sĩ số tối đa','SiSo'=>'Sĩ số','ChoTrong'=>'Chỗ trống',
 'NgaySinh'=>'Ngày sinh','GioiTinh'=>'Giới tính','DiaChi'=>'Địa chỉ','MaLopHC'=>'Mã lớp HC','TenLopHC'=>'Lớp hành chính',
 'KhoaHoc'=>'Khóa học','MaCN'=>'Mã ngành','TenCN'=>'Chuyên ngành','BoMon'=>'Bộ môn','SoLop'=>'Số lớp',
 'SoTinChi'=>'Tín chỉ','TenGiangVien'=>'Giảng viên','DienThoai'=>'Điện thoại','TenDangNhap'=>'Tài khoản','VaiTro'=>'Vai trò',
 'HoatDong'=>'Trạng thái','DiemQT'=>'Điểm QT','DiemThi'=>'Điểm thi','DiemTK'=>'Tổng kết','KetQua'=>'Kết quả',
 'DuDiem'=>'Đủ điểm','SoDat'=>'Đạt','ChuaDat'=>'Chưa đạt','TyLeDat'=>'Tỷ lệ đạt (%)','TrungBinh'=>'Trung bình','MaDen'=>'Lớp đích'
];
$input=function($key,$row=[],$locked=false) use($labels,$choices){
    $v=$row[$key]??'';
    $required=in_array($key,['NgaySinh','GioiTinh','DienThoai','DiaChi','BoMon','DiemQT','DiemThi'])?'':'required';
    echo '<label>'.e($labels[$key]??$key);
    if(isset($choices[$key])){
        echo '<select name="'.$key.'" required><option value="">Chọn…</option>';
        foreach($choices[$key] as $id=>$name) echo '<option value="'.e($id).'" '.((string)$id===(string)$v?'selected':'').'>'.e("$id · $name").'</option>';
        echo '</select>';
    }else{
        $type=match($key){
            'Email'=>'email','NgaySinh'=>'date','HocKy','NamHoc','SoTinChi','SiSoToiDa','DiemQT','DiemThi'=>'number',default=>'text'
        };
        $extra=$type==='number'?(str_starts_with($key,'Diem')?'min="0" max="10" step="0.01"':'min="1"'):'';
        echo '<input name="'.$key.'" type="'.$type.'" value="'.e($v).'" '.$extra.' '.$required.($locked?' readonly':'').'>';
    }
    echo '</label>';
};
if($tab==='home'): ?>
<section class="panel"><h2>Xin chào, <?=e($me['HoTen']??$me['TenDangNhap'])?></h2>
<p><?=e(match($role){
 'ADMIN'=>'Quản lý tài khoản, hồ sơ và danh mục đào tạo.',
 'GIAOVU'=>'Cập nhật hồ sơ, tổ chức lớp học phần và theo dõi sĩ số.',
 'GV'=>'Xem lớp phụ trách, cập nhật điểm và thống kê kết quả.',
 'SV'=>'Tra cứu lớp đã đăng ký, điểm từng môn và thông tin cá nhân.'
})?></p></section>
<div class="cards"><?php foreach(array_slice($nav,1) as $key=>$name): ?>
<a class="panel row spread" href="?tab=<?=$key?>"><strong><?=e($name)?></strong><span>→</span></a>
<?php endforeach ?></div>
<?php return; endif;
$edit=editor($role,$tab);
if($tab==='accounts') require __DIR__.'/accounts.php';
if($edit):
    $keys=explode(' ',$edit[1]);
    $pk=$keys[0];
    $record=[];
    foreach($rows as $row) if($row[$pk]===($_GET['edit']??null)) $record=$row;
?>
<details class="panel" <?=$record?'open':''?>><summary><?=$record?'Chỉnh sửa · '.e($record[$pk]):'+ Thêm mới'?></summary>
<form method="post" class="grid"><?php fields($record?'SUA':'THEM');
foreach($keys as $key) $input($key,$record,$record && $key===$pk); ?>
<button>Lưu</button><?php if($record): ?><a href="?tab=<?=$tab?>">Hủy sửa</a><?php endif ?></form></details>
<?php elseif($tab==='enroll'): ?>
<section class="panel"><p>Chỉ chuyển hoặc rút khi chưa có điểm. Lớp đích phải cùng môn, học kỳ và năm học.</p>
<?php foreach(['add'=>'Xếp vào lớp','move'=>'Chuyển lớp','remove'=>'Rút khỏi lớp'] as $op=>$label): ?>
<form class="grid" method="post" <?=$op==='remove'?'data-confirm':''?>><?php fields($op);$input('MaSV');$input('MaLHP');if($op==='move') $input('MaDen'); ?>
<button><?=$label?></button></form><?php endforeach ?></section>
<?php elseif($tab==='profile' && $rows): ?>
<form method="post" class="panel grid"><?php fields('contact');$input('Email',$rows[0]);$input('DienThoai',$rows[0]);?><button>Lưu liên hệ</button></form>
<?php elseif($tab==='grades'): ?><p>Để trống cột chưa có điểm. Mỗi lần lưu áp dụng cho một sinh viên trong một lớp.</p>
<?php endif; ?>
<section class="panel">
<?php if(!$rows): ?>Chưa có dữ liệu.
<?php else:
$cols=array_keys($rows[0]);
if($tab==='grades') $cols=array_diff($cols,['DiemQT','DiemThi']);
$actions=$edit||in_array($tab,['accounts','grades']);
?>
<div class="row spread"><strong id="count"><?=count($rows)?> bản ghi</strong><input type="search" placeholder="Tìm trong bảng…" aria-label="Tìm trong bảng" id="search"></div>
<div class="scroll"><table><thead><tr><?php if($actions): ?><th>Thao tác</th><?php endif ?>
<?php foreach($cols as $key): ?><th><?=e($labels[$key]??$key)?></th><?php endforeach ?></tr></thead>
<tbody><?php foreach($rows as $row): ?><tr>
<?php if($actions): ?><td>
<?php if($edit): ?>
<a href="?tab=<?=$tab?>&amp;edit=<?=rawurlencode($row[$pk])?>">Sửa</a>
<form method="post" data-confirm><?php fields('XOA');?><input type="hidden" name="<?=$pk?>" value="<?=e($row[$pk])?>"><button class="light">Xóa</button></form>
<?php elseif($tab==='accounts' && $row['TenDangNhap']!==$me['TenDangNhap']): ?>
<form method="post" data-confirm><?php fields('toggle');?><input type="hidden" name="TenDangNhap" value="<?=e($row['TenDangNhap'])?>">
<input type="hidden" name="HoatDong" value="<?=$row['HoatDong']?0:1?>"><button><?=$row['HoatDong']?'Khóa':'Mở khóa'?></button></form>
<?php if(($row['VaiTro']??'')!=='ADMIN'): ?>
<a href="?tab=accounts&amp;change=<?=rawurlencode($row['TenDangNhap'])?>">Sửa</a>
<form method="post" data-confirm><?php fields('delete');?><input type="hidden" name="TenDangNhap" value="<?=e($row['TenDangNhap'])?>"><button class="light">Xóa tài khoản</button></form>
<?php endif ?>
<?php elseif($tab==='grades'): ?>
<form method="post"><?php fields('grade');foreach(['MaSV','MaLHP'] as $key): ?><input type="hidden" name="<?=$key?>" value="<?=e($row[$key])?>"><?php endforeach ?>
<div class="row end"><?php $input('DiemQT',$row);$input('DiemThi',$row);?><button>Lưu</button><button type="submit" class="light" data-clear>Xóa điểm</button></div></form>
<?php endif ?></td><?php endif ?>
<?php foreach($cols as $key): ?><td><?=e(match($key){
    'HoatDong'=>$row[$key]?'Hoạt động':'Đã khóa','VaiTro'=>roleName($row[$key]),default=>$row[$key]??'—'
})?></td><?php endforeach ?></tr><?php endforeach ?></tbody></table></div>
<?php endif ?></section>
