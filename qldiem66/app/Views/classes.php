<?php if(in_array($role,['ADMIN','GIAOVU'],true)) require __DIR__.'/classform.php'; ?>
<div class="row spread">
<p><?=count($classes)?> lớp <?=$role==='TK'?'đang chờ duyệt hoặc đã công bố':'trong danh sách'?></p>
<label class="search"><input type="search" placeholder="Tìm lớp, môn, giảng viên…" data-search aria-label="Tìm lớp"></label></div>
<div class="cards">
<?php foreach($classes as $c): ?>
<a class="panel course" href="?tab=classes&amp;id=<?=urlencode($c['MaLHP'])?>" data-course>
 <div class="row spread"><b><?=e($c['MaLHP'])?></b><?=badge($c['TrangThai'])?></div>
 <h2><?=e($c['TenMon'])?></h2>
 <p><?=e($c['MaGV'].' / '.$c['GiangVien'])?></p>
 <div class="row spread foot"><span>HK <?=e($c['HocKy'].' · '.$c['NamBatDau'])?></span><b><?=e($c['SiSo'].'/'.$c['SiSoToiDa'])?> SV</b></div>
</a><?php endforeach ?>
</div>
<p data-empty <?=$classes?'hidden':''?>>Không tìm thấy lớp phù hợp.</p>
