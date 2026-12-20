<?php
declare(strict_types=1);

final class AuthController {
    private array $cfg;
    public function __construct(array $cfg) { $this->cfg=$cfg; }

    public function login(): void {
        $user = strtolower(input('user',24));
        if (!str_starts_with($user,'q66_')) $user = 'q66_'.$user;
        $pw = $_POST['password'] ?? '';
        if (!is_string($pw) || strlen($pw)>150) throw new DomainException('Mật khẩu không hợp lệ.');
        new School($this->cfg,$user,$pw);
        session_regenerate_id(true);
        $iv = random_bytes(12);
        $enc = openssl_encrypt($pw,'aes-256-gcm',hex2bin($this->cfg['session_key']),OPENSSL_RAW_DATA,$iv,$tag,$user);
        if ($enc===false) throw new RuntimeException('Không thể tạo phiên.');
        $_SESSION = ['user'=>$user,'cipher'=>$enc,'iv'=>$iv,'tag'=>$tag,'seen'=>time()];
        go();
    }

    public function resume(): ?School {
        if (!isset($_SESSION['user'])) return null;
        if (time() - ($_SESSION['seen'] ?? 0) > 1800) throw new DomainException('Phiên hết hạn. Hãy đăng nhập lại.');
        $user = $_SESSION['user'];
        $pw = openssl_decrypt($_SESSION['cipher'],'aes-256-gcm',hex2bin($this->cfg['session_key']),
            OPENSSL_RAW_DATA,$_SESSION['iv'],$_SESSION['tag'],$user);
        if ($pw===false) throw new DomainException('Phiên không còn hợp lệ.');
        $_SESSION['seen']=time();
        return new School($this->cfg,$user,$pw);
    }

    public function logout(): void {
        $_SESSION=[];
        session_regenerate_id(true);
    }
}
