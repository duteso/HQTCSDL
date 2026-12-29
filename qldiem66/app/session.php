<?php
declare(strict_types=1);

function startProjectSession(): void {
    // Dedicated file storage avoids invalid/shared XAMPP session.save_path.
    $id = substr(hash('sha256', BASE_URL), 0, 24);
    $dir = sys_get_temp_dir().'/hocvu66-sql'.'/sessions/'.$id;
    if ((!is_dir($dir) && !@mkdir($dir, 0700, true) && !is_dir($dir)) || !is_writable($dir)) {
        error_log('QLD66: session directory unavailable');
        http_response_code(503);
        exit('Không thể lưu phiên. Kiểm tra quyền ghi thư mục tạm của Windows.');
    }
    ini_set('session.save_handler', 'files');
    session_save_path($dir);
    ini_set('session.use_strict_mode', '1');
    ini_set('session.use_only_cookies', '1');
    ini_set('session.use_cookies', '1');
    ini_set('session.use_trans_sid', '0');
    ini_set('session.gc_maxlifetime', '1800');
    ini_set('session.gc_probability', '1');
    ini_set('session.gc_divisor', '100');
    session_name('HVSQL'.$id);
    session_set_cookie_params([
        'lifetime'=>0, 'path'=>BASE_URL, 'domain'=>'', 'httponly'=>true,
        'samesite'=>'Lax', 'secure'=>!empty($_SERVER['HTTPS']) && strtolower((string)$_SERVER['HTTPS'])!=='off'
    ]);
    if (!session_start()) {
        error_log('QLD66: session_start failed');
        http_response_code(503);
        exit('Không thể mở phiên làm việc. Kiểm tra cấu hình PHP và quyền ghi thư mục phiên.');
    }
}

