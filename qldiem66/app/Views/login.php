<section class="login">
 <div class="intro">
  <div class="brand"><span>66</span> Học vụ</div>
  <div><div class="eyebrow">Hệ thống học vụ</div>
  <h1>Quản lý<br>sinh viên</h1>
  <p>Hồ sơ sinh viên, giảng viên, lớp học phần và kết quả học tập.</p></div>
  <div class="lines" aria-hidden="true"></div>
 </div>
 <form method="post" class="loginform">
  <?php fields('login') ?>
  <h2>Đăng nhập</h2><p>Dùng tài khoản được cấp khi cài đặt.</p>
  <label>Tên tài khoản<input name="user" placeholder="Ví dụ: gv01" value="<?=e(old('user','','login'))?>" required maxlength="24" autocomplete="username" autofocus></label>
  <label>Mật khẩu<input name="password" required type="password" autocomplete="current-password" maxlength="150"></label>
  <button>Vào hệ thống</button>
  <a href="?register=1">Chưa có tài khoản? Đăng ký sinh viên</a>
  <small>Tài khoản mẫu</small>
  <div class="row"><?php foreach(['admin','giaovu','gv01','gv02','tk','sv01','sv02','sv03'] as $u): ?>
    <button type="button" class="tag" data-user="<?=$u?>"><?=$u?></button>
  <?php endforeach ?></div>
 </form>
</section>
