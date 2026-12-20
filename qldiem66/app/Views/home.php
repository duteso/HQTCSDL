<?php
if($role==='SV'){
 $cards=['roster'=>count($registrations),'personal'=>count($grades),'mine'=>$me['MaSV']];
}else{
 $waiting=count(array_filter($classes,fn($l)=>$l['TrangThai']==='CHO_DUYET'));
 $cards=isset($studentCount)?['student'=>$studentCount,'teacher'=>$teacherCount]:[];
 $cards['classes']=$role==='TK'?$waiting:count($classes);
 if(isset($accountCount))$cards['accounts']=$accountCount;
 if($role==='TK')$cards['report']=count($classes)-$waiting;
}
?>
<div class="row spread"><p>Xin chào, <b><?=e($me['HoTen'])?></b></p>
<?php if(in_array($role,['ADMIN','GIAOVU'],true)): ?><a class="primary" href="?tab=student&amp;new=1">+ Thêm sinh viên</a><?php endif ?></div>
<div class="numbers"><?php foreach($cards as $key=>$val): ?><a class="panel" href="?tab=<?=$key?>"><span><?=e($key==='report'?'Đã công bố':($key==='classes'&&$role==='TK'?'Chờ duyệt':$nav[$key]))?></span><strong><?=e($val)?></strong></a><?php endforeach ?></div>
<?php if($role==='SV'): ?><h2>Kết quả đã công bố</h2><?php require __DIR__.'/personal.php';else: ?>
<div class="row spread"><h2><?=$role==='TK'?'Bảng điểm chờ duyệt':'Danh sách lớp học phần'?></h2><a href="?tab=classes">Xem tất cả →</a></div>
<?php $list=array_slice(array_filter($classes,fn($c)=>$role!=='TK'||$c['TrangThai']==='CHO_DUYET'),0,6); ?>
<section class="panel scroll"><table><thead><tr><th>Mã lớp</th><th>Học phần</th><th>Giảng viên</th><th>Sĩ số</th><th>Trạng thái</th></tr></thead><tbody>
<?php foreach($list as $l): ?><tr><td><a href="?tab=classes&amp;id=<?=urlencode($l['MaLHP'])?>"><?=e($l['MaLHP'])?></a></td><td><?=e($l['TenMon'])?></td><td><?=e($l['GiangVien'])?></td><td><?=e($l['SiSo'].'/'.$l['SiSoToiDa'])?></td><td><?=badge($l['TrangThai'])?></td></tr><?php endforeach ?></tbody></table>
<?php if(!$list): ?><p>Chưa có lớp cần xử lý.</p><?php endif ?></section><?php endif ?>
