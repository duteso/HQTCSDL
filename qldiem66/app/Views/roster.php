<section class="panel scroll"><table><thead><tr><th>Mã lớp</th><th>Môn học</th><th>Giảng viên</th><th>Học kỳ</th><th>Trạng thái</th></tr></thead>
<tbody><?php foreach($registrations as $l): ?><tr><td>
<?php if($role==='SV'||($role==='TK'&&$l['TrangThai']==='MO')): ?><?=e($l['MaLHP'])?><?php else: ?><a href="?tab=classes&amp;id=<?=urlencode($l['MaLHP'])?>"><?=e($l['MaLHP'])?></a><?php endif ?>
</td><td><?=e($l['TenMon'])?></td><td><?=e($l['GiangVien'])?></td><td><?=e($l['HocKy'].' / '.$l['NamBatDau'])?></td><td><?=badge($l['TrangThai'])?></td></tr><?php endforeach ?></tbody></table>
<?php if(!$registrations): ?><p>Chưa có lớp học phần.</p><?php endif ?></section>
