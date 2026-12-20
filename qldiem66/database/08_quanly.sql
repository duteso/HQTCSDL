USE qldiem66_demo;
SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci;
ALTER TABLE SinhVien ADD COLUMN IF NOT EXISTS NgaySinh DATE NULL,
 ADD COLUMN IF NOT EXISTS GioiTinh VARCHAR(20) NULL, ADD COLUMN IF NOT EXISTS DienThoai VARCHAR(20) NULL,
 ADD COLUMN IF NOT EXISTS DiaChi VARCHAR(200) NULL, ADD COLUMN IF NOT EXISTS Nganh VARCHAR(100) NULL;
ALTER TABLE GiangVien ADD COLUMN IF NOT EXISTS DienThoai VARCHAR(20) NULL,
 ADD COLUMN IF NOT EXISTS BoMon VARCHAR(100) NULL;
DELIMITER $$

CREATE OR REPLACE SQL SECURITY DEFINER VIEW v_DanhBa66 AS
 SELECT s.MaSV AS Ma,s.HoTen,s.LopHanhChinh AS Nhom,s.Email,s.NgaySinh,s.GioiTinh,s.DienThoai,s.DiaChi,s.Nganh,'SV' AS Loai
 FROM SinhVien s JOIN v_Toi a ON 1=1
 WHERE a.VaiTro IN ('ADMIN','GIAOVU','TK') OR (a.VaiTro='SV' AND s.MaSV=a.MaSV)
 UNION ALL
 SELECT g.MaGV,g.HoTen,g.BoMon,g.Email,NULL,NULL,g.DienThoai,NULL,NULL,'GV'
 FROM GiangVien g JOIN v_Toi a ON 1=1
 WHERE a.VaiTro IN ('ADMIN','GIAOVU','TK') OR (a.VaiTro='GV' AND g.MaGV=a.MaGV)$$

CREATE OR REPLACE SQL SECURITY DEFINER VIEW v_DangKy66 AS
 SELECT k.MaSV,l.MaLHP,l.MaMon,l.TenMon,l.HocKy,l.NamBatDau,l.TrangThai,l.MaGV,g.HoTen AS GiangVien
 FROM KetQuaHocTap k JOIN LopHocPhan l ON l.MaLHP=k.MaLHP JOIN GiangVien g ON g.MaGV=l.MaGV JOIN v_Toi a ON 1=1
 WHERE a.VaiTro IN ('ADMIN','TK','GIAOVU') OR (a.VaiTro='SV' AND a.MaSV=k.MaSV)
 OR (a.VaiTro='GV' AND a.MaGV=l.MaGV)$$

CREATE OR REPLACE PROCEDURE sp_HoSo66(p_t VARCHAR(3),p_ma VARCHAR(15),p_ten VARCHAR(100),p_nhom VARCHAR(100),
 p_mail VARCHAR(150),p_dt VARCHAR(20),p_ns DATE,p_gt VARCHAR(20),p_dc VARCHAR(200),p_nganh VARCHAR(100),p_sua INT)
SQL SECURITY DEFINER
BEGIN
 IF fn_VaiTro() NOT IN ('ADMIN','GIAOVU') OR p_t NOT IN ('SV','GV')
 OR p_ma NOT REGEXP '^[A-Z0-9_]{1,15}$' OR TRIM(p_ten)='' OR p_mail NOT LIKE '%_@_%._%' OR p_ns>CURDATE() THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Không có quyền hoặc thông tin hồ sơ không hợp lệ.';
 END IF;
 IF p_t='SV' THEN
  IF p_nhom IS NULL OR CHAR_LENGTH(TRIM(p_nhom)) NOT BETWEEN 1 AND 20 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Lớp hành chính phải có từ 1 đến 20 ký tự.';
  END IF;
  IF p_sua=1 THEN
   IF NOT EXISTS(SELECT 1 FROM SinhVien WHERE MaSV=p_ma) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Không còn hồ sơ sinh viên.'; END IF;
   UPDATE SinhVien SET HoTen=p_ten,LopHanhChinh=p_nhom,Email=p_mail,DienThoai=p_dt,NgaySinh=p_ns,GioiTinh=p_gt,DiaChi=p_dc,Nganh=p_nganh WHERE MaSV=p_ma;
  ELSE
   INSERT INTO SinhVien(MaSV,HoTen,LopHanhChinh,Email,DienThoai,NgaySinh,GioiTinh,DiaChi,Nganh) VALUES(p_ma,p_ten,p_nhom,p_mail,p_dt,p_ns,p_gt,p_dc,p_nganh);
  END IF;
 ELSEIF p_t='GV' THEN
  IF p_sua=1 THEN
   IF NOT EXISTS(SELECT 1 FROM GiangVien WHERE MaGV=p_ma) THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Không còn hồ sơ giảng viên.'; END IF;
   UPDATE GiangVien SET HoTen=p_ten,BoMon=p_nhom,Email=p_mail,DienThoai=p_dt WHERE MaGV=p_ma;
  ELSE
   INSERT INTO GiangVien(MaGV,HoTen,BoMon,Email,DienThoai) VALUES(p_ma,p_ten,p_nhom,p_mail,p_dt);
  END IF;
 END IF;
END$$

CREATE OR REPLACE PROCEDURE sp_LienHe66(p_mail VARCHAR(150),p_dt VARCHAR(20),p_dc VARCHAR(200))
SQL SECURITY DEFINER
BEGIN
 IF p_mail NOT LIKE '%_@_%._%' THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Email không hợp lệ.'; END IF;
 IF fn_VaiTro()='SV' THEN
  UPDATE SinhVien s JOIN TaiKhoan a ON a.MaSV=s.MaSV SET s.Email=p_mail,s.DienThoai=p_dt,s.DiaChi=p_dc WHERE a.TenDangNhap=fn_Ten() AND a.HoatDong=1;
 ELSEIF fn_VaiTro()='GV' THEN
  UPDATE GiangVien g JOIN TaiKhoan a ON a.MaGV=g.MaGV SET g.Email=p_mail,g.DienThoai=p_dt WHERE a.TenDangNhap=fn_Ten() AND a.HoatDong=1;
 ELSE SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Không có quyền sửa liên hệ.';
 END IF;
END$$

CREATE OR REPLACE PROCEDURE sp_Xoa66(p_loai VARCHAR(5),p_ma VARCHAR(15))
SQL SECURITY DEFINER
BEGIN
 DECLARE v_deleted INT DEFAULT 0;
 IF fn_VaiTro() NOT IN ('ADMIN','GIAOVU') THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Không có quyền xóa.'; END IF;
 IF p_loai='SV' THEN
  IF EXISTS(SELECT 1 FROM KetQuaHocTap WHERE MaSV=p_ma) OR EXISTS(SELECT 1 FROM TaiKhoan WHERE MaSV=p_ma) THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Sinh viên còn tài khoản hoặc lịch sử học. Không thể xóa hồ sơ.';
  END IF;
  DELETE FROM SinhVien WHERE MaSV=p_ma;
  SET v_deleted=ROW_COUNT();
 ELSEIF p_loai='GV' THEN
  IF EXISTS(SELECT 1 FROM LopHocPhan WHERE MaGV=p_ma) OR EXISTS(SELECT 1 FROM TaiKhoan WHERE MaGV=p_ma) THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Giảng viên còn tài khoản hoặc đang phụ trách lớp.';
  END IF;
  DELETE FROM GiangVien WHERE MaGV=p_ma;
  SET v_deleted=ROW_COUNT();
 ELSEIF p_loai='LHP' THEN
  DELETE FROM LopHocPhan WHERE MaLHP=p_ma AND TrangThai='MO' AND NOT EXISTS(SELECT 1 FROM KetQuaHocTap WHERE MaLHP=p_ma);
  SET v_deleted=ROW_COUNT();
 ELSE SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Không nhận diện được loại dữ liệu.';
 END IF;
 IF v_deleted<>1 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Không tìm thấy hồ sơ hoặc lớp chưa trống, đã khóa.'; END IF;
END$$

CREATE OR REPLACE PROCEDURE sp_Lop66(p_lop VARCHAR(15),p_mon VARCHAR(15),p_ten VARCHAR(100),p_gv VARCHAR(15),p_ky INT,p_nam INT,p_max INT,p_sua INT)
SQL SECURITY DEFINER
BEGIN
 DECLARE st VARCHAR(20);
 DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
 START TRANSACTION;
 IF fn_VaiTro() NOT IN ('ADMIN','GIAOVU') OR p_mon NOT REGEXP '^[A-Z0-9_]+$' OR p_lop NOT REGEXP '^[A-Z0-9_]+$' THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Không được ghi lớp học phần.';
 END IF;
 IF EXISTS(SELECT 1 FROM LopHocPhan WHERE MaMon=p_mon AND MaLHP<>p_lop AND TenMon<>p_ten) THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Tên môn không thống nhất với các lớp cùng mã môn.';
 END IF;
 IF p_sua=1 THEN
  SELECT TrangThai INTO st FROM LopHocPhan WHERE MaLHP=p_lop FOR UPDATE;
  IF st IS NULL OR st<>'MO' THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Chỉ sửa lớp đang mở.'; END IF;
  IF EXISTS(SELECT 1 FROM KetQuaHocTap WHERE MaLHP=p_lop) AND EXISTS(SELECT 1 FROM LopHocPhan WHERE MaLHP=p_lop AND
    (MaMon<>p_mon OR TenMon<>p_ten OR HocKy<>p_ky OR NamBatDau<>p_nam)) THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Lớp đã có sinh viên. Giữ nguyên môn và học kỳ.';
  END IF;
  UPDATE LopHocPhan SET MaMon=p_mon,TenMon=p_ten,HocKy=p_ky,NamBatDau=p_nam,SiSoToiDa=p_max,MaGV=p_gv WHERE MaLHP=p_lop;
 ELSE
  INSERT INTO LopHocPhan(MaLHP,MaMon,TenMon,MaGV,HocKy,NamBatDau,SiSoToiDa) VALUES(p_lop,p_mon,p_ten,p_gv,p_ky,p_nam,p_max);
 END IF;
 COMMIT;
END$$

CREATE OR REPLACE SQL SECURITY DEFINER VIEW v_Lop66 AS
 SELECT l.*,g.HoTen AS GiangVien,l.SiSoToiDa-fn_ChoTrong(l.MaLHP) AS SiSo
 FROM LopHocPhan l JOIN GiangVien g ON l.MaGV=g.MaGV JOIN v_Toi a ON 1=1
 WHERE a.VaiTro IN ('GIAOVU','ADMIN') OR (a.VaiTro='GV' AND a.MaGV=l.MaGV)
 OR (a.VaiTro='TK' AND l.TrangThai IN ('CHO_DUYET','DA_CONG_BO'))$$

CREATE OR REPLACE SQL SECURITY DEFINER VIEW v_Bang66 AS
 SELECT k.MaLHP,k.MaSV,s.HoTen,s.LopHanhChinh,
 IF(fn_VaiTro() IN ('GIAOVU','ADMIN'),NULL,k.DiemQT) AS DiemQT,
 IF(fn_VaiTro() IN ('GIAOVU','ADMIN'),NULL,k.DiemThi) AS DiemThi,
 IF(fn_VaiTro() IN ('GIAOVU','ADMIN'),NULL,fn_DiemTongKet(k.DiemQT,k.DiemThi)) AS DiemTK
 FROM KetQuaHocTap k JOIN SinhVien s ON k.MaSV=s.MaSV
 JOIN v_Lop66 l ON k.MaLHP=l.MaLHP$$

CREATE OR REPLACE PROCEDURE sp_Xep66(p_lop VARCHAR(15), p_sv VARCHAR(15), p_lenh VARCHAR(8))
SQL SECURITY DEFINER
BEGIN
 DECLARE st VARCHAR(20) DEFAULT NULL;
 DECLARE EXIT HANDLER FOR SQLEXCEPTION
 BEGIN
  ROLLBACK;
  RESIGNAL;
 END;
 SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
 START TRANSACTION;
 IF fn_VaiTro() NOT IN ('GIAOVU','ADMIN') THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Bạn không có quyền làm việc này.';
 END IF;
 SELECT TrangThai INTO st FROM LopHocPhan WHERE MaLHP=p_lop FOR UPDATE;
 IF st IS NULL OR st<>'MO' THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Chỉ thao tác trên lớp đang mở.';
 END IF;
 IF p_lenh='THEM' THEN
  IF EXISTS(SELECT 1 FROM KetQuaHocTap WHERE MaLHP=p_lop AND MaSV=p_sv) THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Sinh viên đã có trong lớp.';
  END IF;
  INSERT INTO KetQuaHocTap(MaLHP,MaSV) VALUES(p_lop,p_sv);
 ELSEIF p_lenh='RUT' THEN
  DELETE FROM KetQuaHocTap WHERE MaLHP=p_lop AND MaSV=p_sv;
  IF ROW_COUNT()=0 THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Sinh viên không thuộc lớp.';
  END IF;
 ELSE
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Thao tác không hợp lệ.';
 END IF;
 COMMIT;
END$$

CREATE OR REPLACE PROCEDURE sp_Chuyen66(p_cu VARCHAR(15), p_moi VARCHAR(15), p_sv VARCHAR(15))
SQL SECURITY DEFINER
BEGIN
 DECLARE a VARCHAR(15) DEFAULT NULL;
 DECLARE b VARCHAR(15) DEFAULT NULL;
 DECLARE EXIT HANDLER FOR SQLEXCEPTION
 BEGIN
  ROLLBACK;
  RESIGNAL;
 END;
 SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
 START TRANSACTION;
 IF fn_VaiTro() NOT IN ('GIAOVU','ADMIN') THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Bạn không có quyền làm việc này.';
 END IF;
 IF p_cu=p_moi THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Hãy chọn lớp khác.';
 END IF;
 -- Cùng thứ tự khóa hàng khi hai người chuyển ngược chiều.
 SELECT MaLHP INTO a FROM LopHocPhan WHERE MaLHP=LEAST(p_cu,p_moi) FOR UPDATE;
 SELECT MaLHP INTO b FROM LopHocPhan WHERE MaLHP=GREATEST(p_cu,p_moi) FOR UPDATE;
 IF a IS NULL OR b IS NULL OR NOT EXISTS(
  SELECT 1 FROM LopHocPhan x JOIN LopHocPhan y
   ON x.MaMon=y.MaMon AND x.HocKy=y.HocKy AND x.NamBatDau=y.NamBatDau
  WHERE x.MaLHP=p_cu AND y.MaLHP=p_moi AND x.TrangThai='MO' AND y.TrangThai='MO') THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Hai lớp phải cùng môn, kỳ, năm học và đều mở.';
 END IF;
 IF fn_ChoTrong(p_moi)<=0 THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Lớp đích đã đầy. Sinh viên vẫn ở lớp cũ.';
 END IF;
 IF EXISTS(SELECT 1 FROM KetQuaHocTap WHERE MaLHP=p_moi AND MaSV=p_sv) THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Sinh viên đã có ở lớp đích.';
 END IF;
 DELETE FROM KetQuaHocTap WHERE MaLHP=p_cu AND MaSV=p_sv;
 IF ROW_COUNT()<>1 THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Không có sinh viên này ở lớp cũ.';
 END IF;
 INSERT INTO KetQuaHocTap(MaLHP,MaSV) VALUES(p_moi,p_sv);
 COMMIT;
END$$

CREATE OR REPLACE PROCEDURE sp_User66(p_action VARCHAR(10),p_login VARCHAR(30) CHARACTER SET ascii COLLATE ascii_bin,p_role VARCHAR(12),p_ref VARCHAR(15),p_pass VARCHAR(128))
SQL SECURITY DEFINER
BEGIN
 DECLARE v_role VARCHAR(30);
 DECLARE v_prev VARCHAR(30);
 DECLARE v_host VARCHAR(20);
 DECLARE v_account VARCHAR(100);
 DECLARE v_hash VARCHAR(100);
 DECLARE v_i INT DEFAULT 0;
 DECLARE v_locked INT DEFAULT 0;
 DECLARE v_active INT DEFAULT 1;
 DECLARE EXIT HANDLER FOR SQLEXCEPTION
 BEGIN
  IF v_locked=1 THEN DO RELEASE_LOCK('qldiem66_demo.user'); END IF;
  RESIGNAL;
 END;
 IF fn_VaiTro()<>'ADMIN' OR p_login IS NULL OR BINARY p_login NOT REGEXP '^q66_[a-z0-9_]{2,20}$'
 OR p_login REGEXP '[^a-z0-9_]' OR BINARY p_login=BINARY fn_Ten() THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Tên tài khoản không hợp lệ hoặc đang đăng nhập.';
 END IF;
 SET v_locked=GET_LOCK('qldiem66_demo.user',5);
 IF COALESCE(v_locked,0)<>1 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Đang cập nhật tài khoản. Vui lòng thử lại.'; END IF;
 SET v_prev=(SELECT VaiTro FROM TaiKhoan WHERE TenDangNhap=p_login);
 IF p_action='ADD' THEN
  IF v_prev IS NOT NULL OR EXISTS(SELECT 1 FROM mysql.user WHERE BINARY User=BINARY p_login) THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Tên đăng nhập đã tồn tại.';
  END IF;
 ELSEIF p_action IS NULL OR p_action NOT IN ('EDIT','DELETE') OR v_prev IS NULL THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Không tìm thấy tài khoản.';
 END IF;
 IF p_action<>'DELETE' THEN
  SET v_role=CASE p_role WHEN 'GV' THEN 'q66_r_gv' WHEN 'SV' THEN 'q66_r_sv' WHEN 'ADMIN' THEN 'q66_r_admin'
   WHEN 'GIAOVU' THEN 'q66_r_giaovu' WHEN 'TK' THEN 'q66_r_tk' ELSE NULL END;
  IF v_role IS NULL OR (p_role='SV' AND (NOT EXISTS(SELECT 1 FROM SinhVien WHERE MaSV=p_ref)
   OR EXISTS(SELECT 1 FROM TaiKhoan WHERE MaSV=p_ref AND TenDangNhap<>p_login)))
   OR (p_role='GV' AND (NOT EXISTS(SELECT 1 FROM GiangVien WHERE MaGV=p_ref)
   OR EXISTS(SELECT 1 FROM TaiKhoan WHERE MaGV=p_ref AND TenDangNhap<>p_login))) THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Chọn đúng hồ sơ chưa gắn tài khoản.';
  END IF;
  IF p_action='ADD' OR COALESCE(CHAR_LENGTH(p_pass),0)>0 THEN
   IF COALESCE(CHAR_LENGTH(p_pass),0)<10 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Mật khẩu cần ít nhất 10 ký tự.'; END IF;
   SET v_hash=PASSWORD(p_pass);
  END IF;
 END IF;
 IF v_prev IS NOT NULL AND (SELECT COUNT(*) FROM mysql.user WHERE BINARY User=BINARY p_login AND Host IN ('localhost','127.0.0.1'))<>2 THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Tài khoản MariaDB chưa đồng bộ. Kiểm tra trước khi sửa.';
 END IF;
 IF v_prev IS NOT NULL THEN
  SET v_active=(SELECT HoatDong FROM TaiKhoan WHERE TenDangNhap=p_login);
  UPDATE TaiKhoan SET HoatDong=0 WHERE TenDangNhap=p_login;
 END IF;
 WHILE v_i<2 DO
  SET v_host=IF(v_i=0,'localhost','127.0.0.1');
  SET v_account=CONCAT(QUOTE(p_login),'@',QUOTE(v_host));
  IF p_action='DELETE' THEN
   EXECUTE IMMEDIATE CONCAT('DROP USER IF EXISTS ',v_account);
  ELSE
   IF p_action='ADD' THEN
    EXECUTE IMMEDIATE CONCAT('CREATE USER ',v_account,' IDENTIFIED BY PASSWORD ',QUOTE(v_hash));
   ELSEIF v_hash IS NOT NULL THEN
    EXECUTE IMMEDIATE CONCAT('ALTER USER ',v_account,' IDENTIFIED BY PASSWORD ',QUOTE(v_hash));
   END IF;
   IF p_action='ADD' OR p_role<>v_prev THEN
    EXECUTE IMMEDIATE CONCAT('GRANT ',v_role,' TO ',v_account);
    EXECUTE IMMEDIATE CONCAT('SET DEFAULT ROLE ',v_role,' FOR ',v_account);
    IF p_action='EDIT' THEN
     EXECUTE IMMEDIATE CONCAT('REVOKE q66_r_',LOWER(v_prev),' FROM ',v_account);
    END IF;
   END IF;
  END IF;
  SET v_i=v_i+1;
 END WHILE;
 IF p_action='DELETE' THEN
  DELETE FROM TaiKhoan WHERE TenDangNhap=p_login;
 ELSEIF p_action='ADD' THEN
  INSERT INTO TaiKhoan(TenDangNhap,VaiTro,MaSV,MaGV) VALUES(p_login,p_role,IF(p_role='SV',p_ref,NULL),IF(p_role='GV',p_ref,NULL));
 ELSE
  UPDATE TaiKhoan SET VaiTro=p_role,MaSV=IF(p_role='SV',p_ref,NULL),MaGV=IF(p_role='GV',p_ref,NULL),HoatDong=v_active WHERE TenDangNhap=p_login;
 END IF;
 DO RELEASE_LOCK('qldiem66_demo.user');
END$$
DELIMITER ;
GRANT SELECT ON qldiem66_demo.v_DanhBa66 TO q66_r_admin;
GRANT SELECT ON qldiem66_demo.v_DangKy66 TO q66_r_admin;
GRANT SELECT ON qldiem66_demo.v_Lop66 TO q66_r_admin;
GRANT SELECT ON qldiem66_demo.v_Bang66 TO q66_r_admin;
GRANT EXECUTE ON PROCEDURE qldiem66_demo.sp_HoSo66 TO q66_r_admin;
GRANT EXECUTE ON PROCEDURE qldiem66_demo.sp_Xoa66 TO q66_r_admin;
GRANT EXECUTE ON PROCEDURE qldiem66_demo.sp_Lop66 TO q66_r_admin;
GRANT EXECUTE ON PROCEDURE qldiem66_demo.sp_Xep66 TO q66_r_admin;
GRANT EXECUTE ON PROCEDURE qldiem66_demo.sp_Chuyen66 TO q66_r_admin;
GRANT EXECUTE ON PROCEDURE qldiem66_demo.sp_User66 TO q66_r_admin;
GRANT SELECT ON qldiem66_demo.v_DanhBa66 TO q66_r_giaovu;
GRANT SELECT ON qldiem66_demo.v_DangKy66 TO q66_r_giaovu;
GRANT SELECT ON qldiem66_demo.v_Lop66 TO q66_r_giaovu;
GRANT SELECT ON qldiem66_demo.v_Bang66 TO q66_r_giaovu;
GRANT EXECUTE ON PROCEDURE qldiem66_demo.sp_HoSo66 TO q66_r_giaovu;
GRANT EXECUTE ON PROCEDURE qldiem66_demo.sp_Xoa66 TO q66_r_giaovu;
GRANT EXECUTE ON PROCEDURE qldiem66_demo.sp_Lop66 TO q66_r_giaovu;
GRANT EXECUTE ON PROCEDURE qldiem66_demo.sp_Xep66 TO q66_r_giaovu;
GRANT EXECUTE ON PROCEDURE qldiem66_demo.sp_Chuyen66 TO q66_r_giaovu;
GRANT SELECT ON qldiem66_demo.v_DanhBa66 TO q66_r_gv;
GRANT SELECT ON qldiem66_demo.v_DangKy66 TO q66_r_gv;
GRANT SELECT ON qldiem66_demo.v_Lop66 TO q66_r_gv;
GRANT SELECT ON qldiem66_demo.v_Bang66 TO q66_r_gv;
GRANT EXECUTE ON PROCEDURE qldiem66_demo.sp_LienHe66 TO q66_r_gv;
GRANT SELECT ON qldiem66_demo.v_DanhBa66 TO q66_r_tk;
GRANT SELECT ON qldiem66_demo.v_DangKy66 TO q66_r_tk;
GRANT SELECT ON qldiem66_demo.v_Lop66 TO q66_r_tk;
GRANT SELECT ON qldiem66_demo.v_Bang66 TO q66_r_tk;
GRANT SELECT ON qldiem66_demo.v_DanhBa66 TO q66_r_sv;
GRANT SELECT ON qldiem66_demo.v_DangKy66 TO q66_r_sv;
GRANT EXECUTE ON PROCEDURE qldiem66_demo.sp_LienHe66 TO q66_r_sv;
