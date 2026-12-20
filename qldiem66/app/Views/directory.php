<?php $type=$sv?'sinh viên':'giảng viên';$group=$sv?'Lớp hành chính':'Bộ môn';$key=$sv?'SV':'GV';$mine=$tab==='mine'; ?>
<?php if($mode==='list'): ?>
<div class="row toolbar">
<?php search66('Tìm theo mã, tên, email…') ?>
<select data-group aria-label="<?=e($group)?>"><option value="">Tất cả <?=e(mb_strtolower($group))?></option>
<?php $groups=array_unique(array_filter(array_column($people,'Nhom'))); sort($groups); foreach($groups as $gr): ?><option><?=e($gr)?></option><?php endforeach ?></select>
<?php if($staff): ?><a class="primary" href="?tab=<?=$tab?>&amp;new=1">+ Thêm <?=$type?></a><?php endif ?></div>
<section class="panel scroll"><table><thead><tr><th>Mã <?=$key?></th><th>Họ tên</th><th><?=e($group)?></th><th>Liên hệ</th><th>Thao tác</th></tr></thead><tbody>
<?php foreach($people as $p): $u='?tab='.$tab.'&amp;';$id=urlencode($p['Ma']); ?>
<tr data-entry data-group-name="<?=e($p['Nhom'])?>"><td><?=e($p['Ma'])?></td><td><a href="<?=$u?>view=<?=$id?>"><?=e($p['HoTen'])?></a><?php if($p['Nganh']): ?><small><?=e($p['Nganh'])?></small><?php endif ?></td><td><?=e($p['Nhom']?:'—')?></td>
<td><?=e($p['Email'])?><small><?=e($p['DienThoai'])?></small></td><td><div class="row"><a href="<?=$u?>view=<?=$id?>">Xem</a>
<?php if($staff): ?><a href="<?=$u?>edit=<?=$id?>">Sửa</a><?php actionRemove($key,$p['Ma']);endif ?></div></td></tr>
<?php endforeach ?></tbody></table><?php pager66() ?></section>
<?php elseif($mode==='new'||$mode==='edit'): ?>
<section class="panel"><h2><?=$item?'Chỉnh sửa':'Thêm'?> <?=$type?></h2>
<form method="post"><?php fields($tab,['edit'=>(int)(bool)$item]) ?>
<div class="formgrid">
<label>Mã <?=$key?><input name="id" maxlength="15" required pattern="[A-Za-z0-9_]+" value="<?=e($item?$item['Ma']:old('id','',$tab))?>" <?=$item?'readonly':''?>></label>
<label>Họ và tên<input name="name" required maxlength="100" value="<?=e(old('name',$item['HoTen']??'',$tab))?>"></label>
<label><?=e($group)?><input name="group" required maxlength="<?=$sv?20:100?>" value="<?=e(old('group',$item['Nhom']??'',$tab))?>"></label>
<?php if($sv): $oldGender=old('gender',$item['GioiTinh']??'',$tab); ?>
<label>Ngành học<input name="major" maxlength="100" value="<?=e(old('major',$item['Nganh']??'',$tab))?>"></label>
<label>Ngày sinh<input type="date" name="birthday" max="<?=date('Y-m-d')?>" value="<?=e(old('birthday',$item['NgaySinh']??'',$tab))?>"></label>
<label>Giới tính<select name="gender"><?php foreach(['','Nam','Nữ','Khác'] as $opt): ?><option value="<?=e($opt)?>" <?=$oldGender===$opt?'selected':''?>><?=e($opt?:'Chưa chọn')?></option><?php endforeach ?></select></label>
<?php endif ?>
<?php require __DIR__.'/contact.php'; ?></div>
<div class="row"><button>Lưu hồ sơ</button><a href="?tab=<?=$tab?>">Hủy</a></div>
</form></section>
<?php elseif($item): ?>
<section class="panel"><div class="row spread"><h2><?=e($item['HoTen'])?></h2>
<?php if(!$mine): ?><div class="row"><a href="?tab=<?=$tab?>">Danh sách</a>
<?php if($staff): ?><a class="primary" href="?tab=<?=$tab?>&amp;edit=<?=urlencode($item['Ma'])?>">Chỉnh sửa</a><?php endif ?></div><?php endif ?></div>
<dl class="facts"><?php $labels=['Ma'=>'Mã '.$key,'Nhom'=>$group,'Email'=>'Email','DienThoai'=>'Điện thoại'];
if($sv) $labels+=['Nganh'=>'Ngành học','NgaySinh'=>'Ngày sinh','GioiTinh'=>'Giới tính','DiaChi'=>'Địa chỉ'];
foreach($labels as $field=>$label): ?><div><dt><?=e($label)?></dt><dd><?=e($item[$field]?:'Chưa cập nhật')?></dd></div><?php endforeach ?></dl></section>
<?php if($mine): ?><details class="panel"><summary>Cập nhật thông tin liên hệ</summary>
<form method="post"><?php fields('contact') ?><div class="formgrid"><?php require __DIR__.'/contact.php'; ?></div><button>Lưu liên hệ</button></form></details><?php endif ?>
<h2><?=$sv?'Các lớp đang học và đã học':'Lớp phụ trách'?></h2>
<?php $registrations=$links;require __DIR__.'/roster.php'; ?>
<?php else: ?><p>Chưa có hồ sơ liên kết.</p><?php endif ?>
