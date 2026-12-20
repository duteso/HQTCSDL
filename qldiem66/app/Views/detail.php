<?php
$id=$current['MaLHP']; $state=$current['TrangThai']; $open=$state==='MO';
$roster=in_array($role,['ADMIN','GIAOVU'],true); $grading=$role==='GV' && $open;
?>
<div class="row spread"><a href="?tab=classes">← <?=e($nav['classes']??'Danh sách lớp')?></a><?=badge($state)?></div>
<p><?=e($id.' / '.$current['GiangVien'].' / HK '.$current['HocKy'].' năm '.$current['NamBatDau'])?> &nbsp; · &nbsp; <?=count($grades)?>/<?=e($current['SiSoToiDa'])?> sinh viên</p>
<?php if($roster && $open): ?>
<?php require __DIR__.'/classform.php'; if(!$grades)actionRemove('LHP',$id); ?>
<?php $chosen=array_column($grades,'MaSV'); ?>
<section class="panel"><form method="post" class="row end">
<?php fields('enroll',['class'=>$id,'op'=>'THEM']) ?>
<label>Thêm sinh viên<select name="student" required><option value="">Chọn hồ sơ</option>
<?php foreach($students as $s): if (in_array($s['MaSV'],$chosen,true)) continue; ?>
<option value="<?=e($s['MaSV'])?>"><?=e($s['MaSV'].' / '.$s['HoTen'])?></option>
<?php endforeach ?></select></label><button>Xếp lớp</button></form></section>
<?php endif ?>
<?php if(!empty($stats)): ?>
<div class="panel result"><b><?=point($stats['TyLe'])?>% đạt</b> &nbsp; <?=e($stats['Dat'].'/'.$stats['SiSo'])?> sinh viên đạt từ 5 điểm.</div>
<?php endif ?>
<?php if(!$roster): ?>
<p>Điểm trống là chưa chấm. Điểm 0 được tính bình thường. <?=$grading?'Lưu từng dòng trước khi gửi duyệt.':''?></p>
<?php endif ?>
<section class="panel scroll"><table>
<thead><tr><th>Sinh viên</th><th>Lớp</th>
<?php if(!$roster): ?><th>Quá trình</th><th>Thi</th><th>Tổng kết</th><?php if($grading): ?><th>Lưu</th><?php endif ?>
<?php elseif($open): ?><th>Chuyển lớp</th><th>Rút</th><?php endif ?></tr></thead>
<tbody>
<?php foreach($grades as $i=>$g): $sv=$g['MaSV']; $form='score'.$i; ?>
<tr><td><?php if($role!=='GV'): ?><a href="?tab=student&amp;view=<?=urlencode($sv)?>"><?=e($g['HoTen'])?></a><?php else: ?><b><?=e($g['HoTen'])?></b><?php endif ?><small><?=e($sv)?></small></td><td><?=e($g['LopHanhChinh'])?></td>
<?php if($roster && $open): ?>
<td><form method="post" class="row" data-confirm="Chuyển sinh viên sang lớp đã chọn?">
<?php fields('transfer',['student'=>$sv,'class'=>$id]) ?>
<select required name="target" aria-label="Lớp đích của <?=e($sv)?>"><option value="">Lớp đích</option>
<?php foreach($classes as $c):
 if ($c['MaLHP']===$id || $c['MaMon']!==$current['MaMon'] || $c['HocKy']!=$current['HocKy']
 || $c['NamBatDau']!=$current['NamBatDau'] || $c['TrangThai']!=='MO') continue; ?>
<option value="<?=e($c['MaLHP'])?>"><?=e($c['MaLHP'].' ('.$c['SiSo'].'/'.$c['SiSoToiDa'].')')?></option>
<?php endforeach ?></select>
<button class="light">Chuyển</button></form></td>
<td><form method="post" data-confirm="Rút sinh viên khỏi lớp?">
<?php fields('enroll',['class'=>$id,'student'=>$sv,'op'=>'RUT']) ?><button class="danger">Rút</button></form></td>
<?php elseif(!$roster): ?>
<?php foreach(['qt'=>'DiemQT','exam'=>'DiemThi'] as $name=>$col): $label=($name==='qt'?'Điểm quá trình':'Điểm thi').' của '.$sv; ?>
<td><?php if($grading): ?><input class="score" form="<?=$form?>" aria-label="<?=e($label)?>" name="<?=$name?>" type="text" inputmode="decimal" maxlength="8" placeholder="—" value="<?=e(oldScore($id,$sv,$name,$g[$col]))?>">
<?php else: ?><?=point($g[$col])?><?php endif ?></td><?php endforeach ?>
<td><b><?=point($g['DiemTK'])?></b></td>
<?php if($grading): ?><td><form id="<?=$form?>" method="post">
<?php fields('score',['class'=>$id,'student'=>$sv]) ?><button>Lưu</button></form>
<?php if($g['DiemQT']!==null||$g['DiemThi']!==null): ?><form method="post" data-confirm="Xóa cả hai điểm của <?=e($sv)?> và giữ sinh viên trong lớp?">
<?php fields('erase',['class'=>$id,'student'=>$sv]) ?><button class="danger">Xóa điểm</button></form><?php endif ?></td><?php endif ?>
<?php endif ?></tr>
<?php endforeach ?>
</tbody></table>
<?php if(!$grades): ?><p>Lớp chưa có sinh viên.</p><?php endif ?>
</section>
<?php if($grading || ($role==='TK' && $state==='CHO_DUYET')): ?>
<form method="post" class="row">
<?php fields('review',['class'=>$id]) ?>
<?php if($grading): ?><button name="op" value="GUI" data-confirm="Gửi bảng điểm lớp <?=e($id)?> lên trưởng khoa duyệt? Sau khi gửi bạn chưa thể sửa điểm cho tới khi được trả lại.">Gửi trưởng khoa duyệt</button>
<?php else: ?><button name="op" value="CONG_BO" data-confirm="Công bố điểm lớp <?=e($id)?>? Sau khi công bố không thể sửa điểm.">Công bố điểm</button><button class="light" name="op" value="TRA" data-confirm="Trả bảng điểm lớp <?=e($id)?> về cho giảng viên sửa?">Trả lại để sửa</button><?php endif ?>
</form><?php endif ?>
