<p>Thống kê theo từng lớp đã công bố. Mức đạt từ 5,0 điểm.</p>
<section class="panel scroll"><table><thead><tr><th>Lớp học phần</th><th>Giảng viên</th><th>Sĩ số</th><th>Đạt</th><th>Chưa đạt</th><th>Tỷ lệ đạt</th></tr></thead><tbody>
<?php foreach($reports as $row): ?><tr><td><a href="?tab=classes&amp;id=<?=urlencode($row['MaLHP'])?>"><?=e($row['MaLHP'].' / '.$row['TenMon'])?></a></td><td><?=e($row['GiangVien'])?></td>
<td><?=e($row['SiSo'])?></td><td><?=e($row['Dat'])?></td><td><?=$row['SiSo']-$row['Dat']?></td><td><b><?=point($row['TyLe'])?>%</b></td></tr><?php endforeach ?></tbody></table>
<?php if(!$reports): ?><p>Chưa có bảng điểm công bố.</p><?php endif ?></section>
