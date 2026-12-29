<!doctype html><html lang="vi"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title><?=e($title)?> · Quản lý sinh viên</title><link rel="stylesheet" href="<?=e(PUBLIC_URL)?>style.css?v=3"><script src="<?=e(PUBLIC_URL)?>app.js?v=3" defer></script></head>
<body class="<?=$me?'portal':'signin'?>">
<?php if($me): $tab=$tab??'home';$nav=$nav??menus($role); ?>
<aside><a class="brand" href="<?=e(PUBLIC_URL)?>index.php"><span>66</span> Học vụ</a>
<div class="caption">Quản lý sinh viên</div>
<nav><?php foreach($nav as $key=>$label): ?><a class="<?=$key===$tab?'active':''?>" href="?tab=<?=$key?>"<?=$key===$tab?' aria-current="page"':''?>><?=e($label)?></a><?php endforeach ?></nav>
<div class="identity"><small><?=e(roleName($role))?></small><strong><?=e($me['HoTen']??$me['TenDangNhap'])?></strong>
<form method="post"><?php fields('logout') ?><button class="ghost">Đăng xuất</button></form></div></aside>
<?php endif ?>
<main class="wrap">
<?php if($flash): ?><div class="notice <?=e($flash[0])?>" role="alert"><?=e($flash[1])?></div><?php endif ?>
<?php if($me): ?><div class="heading"><div class="eyebrow">66HTTT1 &nbsp; / &nbsp; <?=e(roleName($role))?></div><h1><?=e($title)?></h1></div><?php endif ?>
<?php require __DIR__.'/'.$page['file'].'.php'; ?>
<footer>66HTTT1 &nbsp; / &nbsp; Hệ quản trị cơ sở dữ liệu</footer></main></body></html>
