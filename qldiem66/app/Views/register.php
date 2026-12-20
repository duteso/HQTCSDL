<section class="login">
<div class="intro"><div class="brand"><span>66</span> Học vụ</div><div><div class="eyebrow">Hệ thống học vụ</div><h1>Đăng ký<br>sinh viên</h1>
<p>Dùng thông tin đúng với hồ sơ do giáo vụ lập. Quản trị viên sẽ xác minh và cấp mật khẩu riêng sau khi duyệt.</p></div><div class="lines" aria-hidden="true"></div></div>
<form class="loginform" method="post" action="?register=1">
<?php fields('register') ?>
<h2>Đăng ký tài khoản</h2>
<label>Mã sinh viên<input name="student" maxlength="15" pattern="[a-zA-Z0-9_]+" value="<?=e(old('student','','register'))?>" required autofocus></label>
<label>Họ và tên<input name="fullname" maxlength="100" autocomplete="name" value="<?=e(old('fullname','','register'))?>" required></label>
<label>Email trong hồ sơ<input name="email" type="email" maxlength="150" autocomplete="email" value="<?=e(old('email','','register'))?>" required></label>
<label>Tên đăng nhập<input name="username" pattern="[a-z0-9_]{2,20}" placeholder="2–20 chữ thường không dấu, số hoặc _" autocomplete="username" value="<?=e(old('username','','register'))?>" required></label>
<button>Gửi yêu cầu đăng ký</button><a href="index.php">Quay lại đăng nhập</a>
</form></section>
