<section class="panel"><h2>Yêu cầu đăng ký (<?=count($requests??[])?>)</h2>
<?php if(empty($requests)): ?>Chưa có yêu cầu chờ duyệt.<?php else: ?>
<p>Xác minh người gửi trước khi duyệt. Hệ thống đối chiếu mã sinh viên, họ tên và email với hồ sơ có sẵn.</p>
<?php foreach($requests as $id=>$r): ?>
<div class="row"><strong><?=e($r['id'].' · '.$r['full'])?></strong><span><?=e($r['email'].' · '.$r['name'])?></span>
<?php foreach(['approve'=>'Duyệt','reject'=>'Từ chối'] as $op=>$label): ?>
<form method="post" data-confirm><?php fields($op); ?><input type="hidden" name="requestId" value="<?=e($id)?>"><button><?=$label?></button></form>
<?php endforeach ?></div>
<?php endforeach;endif ?></section>
<details class="panel"><summary>+ Thêm tài khoản</summary>
<form method="post" class="grid"><?php fields('add'); ?>
<label>Tên đăng nhập<input name="TenDangNhap" required maxlength="40" placeholder="Ví dụ sv04"></label>
<label>Vai trò<select name="VaiTro" id="role-select"><option value="SV">Sinh viên</option><option value="GV">Giảng viên</option><option value="GIAOVU">Giáo vụ</option></select></label>
<?php foreach(['MaSV'=>'Sinh viên','MaGV'=>'Giảng viên'] as $key=>$name): ?>
<label data-link="<?=$key?>"><?=$name?><select name="<?=$key?>"><option value="">Chọn hồ sơ chưa có tài khoản</option>
<?php foreach($choices[$key]??[] as $code=>$full): ?><option value="<?=e($code)?>"><?=e("$code · $full")?></option><?php endforeach ?></select></label>
<?php endforeach; require __DIR__.'/password.php'; ?>
<button>Tạo tài khoản</button></form></details>
<?php foreach($rows as $account): if($account['TenDangNhap']===($_GET['change']??null) && ($account['VaiTro']??'')!=='ADMIN'): ?>
<section class="panel"><h2>Sửa tài khoản <?=e($account['TenDangNhap'])?></h2>
<p>Đổi mật khẩu sẽ yêu cầu người dùng đăng nhập lại. Mã hồ sơ và vai trò được giữ nguyên.</p>
<form class="grid" method="post" action="?tab=accounts"><?php fields('edit'); ?>
<input type="hidden" name="TenDangNhap" value="<?=e($account['TenDangNhap'])?>">
<?php require __DIR__.'/password.php'; ?><button>Lưu mật khẩu</button><a href="?tab=accounts">Hủy</a></form></section>
<?php endif;endforeach ?>
