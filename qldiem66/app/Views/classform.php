<?php $edit=(bool)$current; $fixed=$edit&&(int)$current['SiSo']>0; $pickedTeacher=old('teacher',$current['MaGV']??'','class'); ?>
<details class="panel"<?=old('action','','class')==='class'?' open':''?>>
<summary><?=$edit?'Sửa thông tin lớp':'Mở lớp học phần mới'?></summary>
<form method="post" class="grid">
<?php fields('class',['edit'=>(int)$edit]) ?>
<label>Mã lớp<input required maxlength="15" name="class" value="<?=e($edit?$current['MaLHP']:old('class','','class'))?>" <?=$edit?'readonly':''?>></label>
<label>Mã môn<input required maxlength="15" name="subject" value="<?=e($fixed?$current['MaMon']:old('subject',$current['MaMon']??'','class'))?>" <?=$fixed?'readonly':''?>></label>
<label>Tên môn<input required maxlength="100" name="title" value="<?=e($fixed?$current['TenMon']:old('title',$current['TenMon']??'','class'))?>" <?=$fixed?'readonly':''?>></label>
<label>Giảng viên<select name="teacher" required><?php foreach($teachers as $t): ?>
<option value="<?=e($t['MaGV'])?>" <?=$pickedTeacher===$t['MaGV']?'selected':''?>><?=e($t['MaGV'].' / '.$t['HoTen'])?></option><?php endforeach ?></select></label>
<label>Học kỳ<input type="number" min="1" max="3" name="term" value="<?=e($fixed?$current['HocKy']:old('term',$current['HocKy']??1,'class'))?>" required <?=$fixed?'readonly':''?>></label>
<label>Năm bắt đầu<input type="number" min="2000" max="2100" name="year" value="<?=e($fixed?$current['NamBatDau']:old('year',$current['NamBatDau']??date('Y'),'class'))?>" required <?=$fixed?'readonly':''?>></label>
<label>Sĩ số tối đa<input type="number" min="1" max="500" name="max" value="<?=e(old('max',$current['SiSoToiDa']??40,'class'))?>" required></label>
<button><?=$edit?'Cập nhật lớp':'Tạo lớp'?></button>
</form></details>
