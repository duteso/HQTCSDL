<?php
declare(strict_types=1);

final class School {
    private PDO $db;
    public array $me;

    public function __construct(array $config, string $user, string $password) {
        if (!preg_match('/^q66_[a-z0-9_]{1,20}$/D', $user) || $password === '') {
            throw new DomainException('Tên đăng nhập hoặc mật khẩu không hợp lệ.');
        }
        $dsn = sprintf('mysql:host=%s;port=%d;dbname=%s;charset=utf8mb4',
            $config['host'], $config['port'], $config['name']);
        $this->db = new PDO($dsn, $user, $password, [
            PDO::ATTR_ERRMODE=>PDO::ERRMODE_EXCEPTION, PDO::ATTR_DEFAULT_FETCH_MODE=>PDO::FETCH_ASSOC,
            PDO::ATTR_EMULATE_PREPARES=>false, PDO::MYSQL_ATTR_MULTI_STATEMENTS=>false
        ]);
        $this->db->exec("SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci");
        $me = $this->rows('SELECT * FROM v_Toi')[0] ?? null;
        if (!$me || $me['TenDangNhap'] !== $user) {
            throw new DomainException('Tài khoản bị khóa hoặc chưa được gắn hồ sơ.');
        }
        $this->me = $me;
    }

    private function rows(string $sql, array $values=[]): array {
        $stmt = $this->db->prepare($sql);
        $stmt->execute($values);
        try {
            return $stmt->columnCount() ? $stmt->fetchAll() : [];
        } finally {
            $stmt->closeCursor();
        }
    }

    public function accounts(): array { return $this->rows('SELECT * FROM v_TaiKhoan ORDER BY TenDangNhap'); }
    public function classes(): array { return $this->rows('SELECT * FROM v_Lop66 ORDER BY TrangThai,MaLHP'); }
    public function grades(string $id): array { return $this->rows('SELECT * FROM v_Bang66 WHERE MaLHP=? ORDER BY MaSV',[$id]); }
    public function mine(): array { return $this->rows('SELECT * FROM v_DiemCaNhan ORDER BY NamBatDau DESC,HocKy DESC,MaLHP'); }
    public function profiles(string $type): array { return $this->rows('CALL sp_HoSo(?)',[$type]); }
    public function stats(string $id): array { return $this->rows('CALL sp_ThongKe(?)',[$id])[0] ?? []; }

    public function directory(string $type):array {
        return $this->rows('SELECT * FROM v_DanhBa66 WHERE Loai=? ORDER BY Ma',[$type]);
    }
    public function roster(string $student=''):array {
        return $this->rows('SELECT * FROM v_DangKy66'.($student!==''?' WHERE MaSV=?':'').' ORDER BY NamBatDau DESC,HocKy DESC,MaLHP',$student!==''?[$student]:[]);
    }

    public function save(string $action, array $values): void {
        $sql = [
            'account'=>'CALL sp_TaiKhoan(?,?)',
            'person'=>'CALL sp_HoSo66(?,?,?,?,?,?,?,?,?,?,?)',
            'contact'=>'CALL sp_LienHe66(?,?,?)',
            'remove'=>'CALL sp_Xoa66(?,?)',
            'user'=>'CALL sp_User66(?,?,?,?,?)',
            'class'=>'CALL sp_Lop66(?,?,?,?,?,?,?,?)',
            'enroll'=>'CALL sp_Xep66(?,?,?)',
            'transfer'=>'CALL sp_Chuyen66(?,?,?)',
            'score'=>'CALL sp_NhapDiem(?,?,?,?)',
            'review'=>'CALL sp_Duyet(?,?)'
        ];
        if (!isset($sql[$action])) throw new DomainException('Thao tác không tồn tại.');
        $this->rows($sql[$action], $values);
    }
}
