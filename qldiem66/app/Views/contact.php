<?php $oldAction=($mine??false)?'contact':$tab; ?>
<label>Email<input name="email" type="email" maxlength="150" required value="<?=e(old('email',$item['Email']??'',$oldAction))?>"></label>
<label>Điện thoại<input type="tel" name="phone" maxlength="20" value="<?=e(old('phone',$item['DienThoai']??'',$oldAction))?>"></label>
<?php if($sv): ?><label>Địa chỉ<input name="address" maxlength="200" value="<?=e(old('address',$item['DiaChi']??'',$oldAction))?>"></label><?php endif ?>
