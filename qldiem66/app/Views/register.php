<section class="panel">
<h1>Đăng ký tài khoản sinh viên</h1>
<p>Dùng thông tin trên hồ sơ đã được giáo vụ tạo. Quản trị viên sẽ đối chiếu trước khi cấp quyền.</p>
<form method="post" class="formgrid">
<?php fields('register'); foreach(['MaSV'=>'Mã sinh viên','HoTen'=>'Họ và tên','Email'=>'Email trong hồ sơ','TenDangNhap'=>'Tên đăng nhập'] as $k=>$label): ?>
<label><?=$label?><input name="<?=$k?>" type="<?=$k==='Email'?'email':'text'?>" value="<?=e(old($k))?>" required></label>
<?php endforeach; require __DIR__.'/password.php'; ?>
<button>Gửi yêu cầu</button></form>
<a href="index.php">Về đăng nhập</a></section>
