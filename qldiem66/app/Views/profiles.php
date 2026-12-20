<?php
$key=$sv?'MaSV':'MaGV'; $editing=null;
foreach($profiles as $p) if ($p[$key]===($_GET['edit']??'')) $editing=$p;
?>
<section class="panel">
<h2><?=$editing?'Cập nhật hồ sơ':'Thêm hồ sơ'?></h2>
<form method="post" class="grid">
<?php fields($tab,['edit'=>(int)(bool)$editing]) ?>
<label>Mã <?=$sv?'sinh viên':'giảng viên'?><input name="id" maxlength="15" pattern="[a-zA-Z0-9_]+" required value="<?=e($editing[$key]??'')?>" <?=$editing?'readonly':''?>></label>
<label>Họ và tên<input name="name" maxlength="100" required value="<?=e($editing['HoTen']??'')?>"></label>
<?php if($sv): ?><label>Lớp hành chính<input name="group" required maxlength="20" value="<?=e($editing['LopHanhChinh']??'')?>"></label><?php endif ?>
<label>Email<input name="email" type="email" maxlength="150" required value="<?=e($editing['Email']??'')?>"></label>
<div class="row"><button>Lưu hồ sơ</button><?php if($editing): ?><a href="?tab=<?=$tab?>">Hủy</a><?php endif ?></div>
</form>
</section>
<section class="panel scroll"><table><thead><tr><th>Mã</th><th>Họ tên</th><?php if($sv): ?><th>Lớp</th><?php endif ?><th>Email</th><th>Sửa</th></tr></thead>
<tbody><?php foreach($profiles as $p): ?><tr><td><?=e($p[$key])?></td><td><?=e($p['HoTen'])?></td>
<?php if($sv): ?><td><?=e($p['LopHanhChinh'])?></td><?php endif ?><td><?=e($p['Email'])?></td>
<td><a href="?tab=<?=$tab?>&amp;edit=<?=urlencode($p[$key])?>">Chỉnh sửa</a></td></tr><?php endforeach ?></tbody></table></section>
