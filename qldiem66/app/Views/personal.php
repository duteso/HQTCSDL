<p><?=e($me['MaSV'])?> / <?=e($me['HoTen'])?>. Chỉ hiển thị kết quả đã công bố.</p>
<?php if(!$grades): ?><section class="panel">Bạn chưa có điểm đã công bố.</section><?php else: ?>
<section class="panel scroll"><table><thead><tr><th>Học phần</th><th>Học kỳ</th><th>Quá trình</th><th>Thi</th><th>Tổng kết</th><th>Kết quả</th></tr></thead><tbody>
<?php foreach($grades as $g): ?><tr>
<td><b><?=e($g['TenMon'])?></b><small><?=e($g['MaLHP'].' / '.$g['GiangVien'])?></small></td>
<td><?=e($g['HocKy'].' / '.$g['NamBatDau'])?></td>
<td><?=point($g['DiemQT'])?></td><td><?=point($g['DiemThi'])?></td><td><b><?=point($g['DiemTK'])?></b></td>
<td><span class="badge <?=$g['DiemTK']>=5?'ON':'OFF'?>"><?=e($g['KetQua'])?></span></td>
</tr><?php endforeach ?></tbody></table></section>
<?php endif ?>
