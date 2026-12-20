<?php if(isset($students)): $a=$assigned; $oldRole=old('role',$a['VaiTro']??'SV','user'); ?>
<section class="panel"><h2><?=$a?'Sửa tài khoản':'Tạo tài khoản'?></h2>
<form method="post">
<?php fields('user',['op'=>$a?'EDIT':'ADD']) ?>
<div class="formgrid"><label>Tên đăng nhập<input name="login" required minlength="2" maxlength="20" pattern="[a-z0-9_]+" value="<?=e($a?substr($a['TenDangNhap'],4):old('login','','user'))?>" <?=$a?'readonly':''?>></label>
<label>Vai trò<select name="role" data-role><?php foreach(['SV','GV','TK','GIAOVU','ADMIN'] as $r): ?><option value="<?=$r?>" <?=$oldRole===$r?'selected':''?>><?=e(roleName($r))?></option><?php endforeach ?></select></label>
<?php foreach(['SV'=>$students,'GV'=>$teachers] as $r=>$opts): $picked=old(strtolower($r),$a['Ma'.$r]??'','user'); ?>
<label data-ref="<?=$r?>">Hồ sơ <?=e(roleName($r))?><select name="<?=strtolower($r)?>"><option value="">Chọn hồ sơ</option>
<?php foreach($opts as $p): ?><option value="<?=e($p['Ma'])?>" <?=$picked===$p['Ma']?'selected':''?>><?=e($p['Ma'].' / '.$p['HoTen'])?></option><?php endforeach ?></select></label>
<?php endforeach ?>
<label>Mật khẩu <?=$a?'mới':''?><input type="password" name="newpass" autocomplete="new-password" minlength="10" maxlength="128" <?=$a?'':'required'?> placeholder="<?=$a?'Để trống nếu giữ nguyên':'Tối thiểu 10 ký tự'?>"></label>
</div>
<p>Mỗi hồ sơ chỉ liên kết với một tài khoản. Khi đổi vai trò, hãy đăng nhập lại. Mật khẩu do bạn tự đặt sẽ không cập nhật vào tệp tài khoản mẫu.</p>
<div class="row"><button>Lưu tài khoản</button><a href="?tab=accounts">Hủy</a></div></form></section>
<?php else: require_once dirname(__DIR__).'/Models/Registration.php'; $pending=Registration::pending(); $cred=$_SESSION['approved_cred']??null; ?>
<?php if(is_array($cred)): ?>
<section class="panel credbox" role="status"><h2>Thông tin tài khoản vừa duyệt</h2>
<p>Ghi lại và chuyển riêng cho đúng sinh viên đã xác minh. Thông tin này chỉ bị ẩn khi bạn bấm nút xác nhận bên dưới.</p>
<dl class="facts"><div><dt>Sinh viên</dt><dd><?=e($cred['id'].' · '.$cred['name'])?></dd></div>
<div><dt>Tên đăng nhập</dt><dd><code><?=e($cred['login'])?></code></dd></div>
<div><dt>Mật khẩu tạm</dt><dd><code><?=e($cred['password'])?></code></dd></div></dl>
<form method="post"><?php fields('dismiss_cred') ?><button class="light">Đã ghi lại, ẩn mật khẩu</button></form></section>
<?php endif ?>
<section class="panel"><h2>Đăng ký chờ duyệt (<?=count($pending)?>)</h2>
<?php if(!$pending): ?><p>Chưa có yêu cầu mới.</p><?php else: ?>
<p>Đối chiếu hồ sơ và xác minh trực tiếp trước khi duyệt. Chỉ giao mật khẩu cho đúng sinh viên.</p>
<?php foreach($pending as $key=>$row): ?>
<form method="post" class="row">
<?php fields('registration',['request'=>$key]) ?>
<strong><?=e($row['id'].' · '.$row['name'])?></strong><span><?=e($row['email'])?></span><span>Đăng nhập <?=e($row['login'])?></span>
<button name="decision" value="approve" data-confirm="Duyệt yêu cầu của <?=e($row['id'])?> và tạo tài khoản <?=e($row['login'])?>?">Duyệt</button><button class="danger" name="decision" value="reject" data-confirm="Từ chối và xóa yêu cầu đăng ký của <?=e($row['id'])?>?">Từ chối</button>
</form><?php endforeach;endif ?></section>
<div class="row toolbar"><?php search66('Tìm tên, mã hoặc vai trò…') ?><a class="primary" href="?tab=accounts&amp;new=1">+ Tạo tài khoản</a></div>
<section class="panel scroll"><table><thead><tr><th>Tài khoản</th><th>Vai trò</th><th>Hồ sơ</th><th>Trạng thái</th><th>Thao tác</th></tr></thead><tbody>
<?php foreach($accounts as $a): $on=(bool)$a['HoatDong'];$un=$a['TenDangNhap'];$short=substr($un,4); ?>
<tr data-entry><td><b><?=e($short)?></b></td><td><?=e(roleName($a['VaiTro']))?></td><td><?=e(($a['MaGV']??$a['MaSV']??'').' '.$a['HoTen'])?></td><td><?=badge($on?'ON':'OFF')?></td>
<td><?php if($un===$me['TenDangNhap']): ?>Đang sử dụng<?php else: ?>
<div class="row"><a href="?tab=accounts&amp;edit=<?=urlencode($un)?>">Sửa</a>
<form method="post" data-confirm="Đổi trạng thái <?=e($short)?>?"><?php fields('account',['account'=>$un,'active'=>(int)!$on]) ?>
<button class="light"><?=$on?'Khóa':'Mở'?></button></form>
<form method="post" data-confirm="Xóa đăng nhập <?=e($short)?> và quyền MariaDB tương ứng? Hồ sơ học tập vẫn được giữ.">
<?php fields('user',['op'=>'DELETE','login'=>$short]) ?><button class="danger">Xóa</button></form></div>
<?php endif ?></td></tr><?php endforeach ?></tbody></table><?php pager66() ?></section>
<?php endif ?>
