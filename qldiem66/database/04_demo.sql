USE qldiem66_demo;
START TRANSACTION;
INSERT INTO GiangVien(MaGV,HoTen,Email) VALUES
 ('GV01','Nguyễn Minh Anh','gv01@example.org'),('GV02','Trần Hải Nam','gv02@example.org');
INSERT INTO SinhVien(MaSV,HoTen,LopHanhChinh,Email) VALUES
 ('SV01','Dương Thế Sơn','66HTTT1','sv01@example.org'),
 ('SV02','Lê Phương Linh','66HTTT1','sv02@example.org'),
 ('SV03','Phạm Đức Huy','66HTTT2','sv03@example.org');
INSERT INTO TaiKhoan(TenDangNhap,VaiTro,MaSV,MaGV) VALUES
 ('q66_admin','ADMIN',NULL,NULL),
 ('q66_giaovu','GIAOVU',NULL,NULL),
 ('q66_tk','TK',NULL,NULL),
 ('q66_gv01','GV',NULL,'GV01'),
 ('q66_gv02','GV',NULL,'GV02'),
 ('q66_sv01','SV','SV01',NULL),
 ('q66_sv02','SV','SV02',NULL),
 ('q66_sv03','SV','SV03',NULL);
INSERT INTO LopHocPhan(MaLHP,MaMon,TenMon,MaGV,HocKy,NamBatDau,SiSoToiDa) VALUES
 ('HP01','CSDL','Hệ quản trị cơ sở dữ liệu','GV01',1,2026,40),
 ('HP02','CSDL','Hệ quản trị cơ sở dữ liệu','GV02',1,2026,1),
 ('HP03','CSDL','Hệ quản trị cơ sở dữ liệu','GV02',1,2026,30),
 ('HP04','PTW','Nền tảng phát triển web','GV01',2,2025,30);
INSERT INTO KetQuaHocTap VALUES ('HP01','SV01',NULL,NULL),('HP01','SV02',NULL,NULL),
 ('HP02','SV03',NULL,NULL),('HP04','SV01',9,8),('HP04','SV02',6,7);
UPDATE LopHocPhan SET TrangThai='CHO_DUYET' WHERE MaLHP='HP04';
UPDATE LopHocPhan SET TrangThai='DA_CONG_BO' WHERE MaLHP='HP04';
COMMIT;
