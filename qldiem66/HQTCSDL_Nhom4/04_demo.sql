USE [HocVu66_Nhom4];
GO
IF DB_NAME()<>N'HocVu66_Nhom4'
BEGIN
 RAISERROR(N'Sai cơ sở dữ liệu. Đóng cửa sổ này và kiểm tra lại bản cài.',16,1);
 SET NOEXEC ON;
END;
GO
SET ANSI_NULLS ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET QUOTED_IDENTIFIER ON;
SET NUMERIC_ROUNDABORT OFF;
SET NOCOUNT ON;
SET XACT_ABORT ON;
GO
BEGIN TRANSACTION;
INSERT dbo.ChuyenNganh VALUES ('HTTT',N'Hệ thống thông tin'),('ATTT',N'An toàn thông tin'),('KTPM',N'Kỹ thuật phần mềm'),('TTNT',N'Trí tuệ nhân tạo');
INSERT dbo.LopHanhChinh VALUES ('66HTTT1',N'66HTTT1','HTTT',N'66'),('66HTTT2',N'66HTTT2','HTTT',N'66');
INSERT dbo.MonHoc VALUES ('CSDL',N'Hệ quản trị cơ sở dữ liệu',3),('PTW',N'Nền tảng phát triển web',3);

INSERT INTO dbo.GiangVien (MaGV, HoTen, Email)
VALUES
(N'GV01', N'Nguyễn Minh Anh', N'gv01@example.org'),
(N'GV02', N'Trần Hải Nam', N'gv02@example.org');
INSERT INTO dbo.SinhVien (MaSV, HoTen, MaLopHC, Email)
VALUES
(N'SV01', N'Dương Thế Sơn', N'66HTTT1', N'sv01@example.org'),
(N'SV02', N'Lê Phương Linh', N'66HTTT1', N'sv02@example.org'),
(N'SV03', N'Phạm Đức Huy', N'66HTTT2', N'sv03@example.org');
INSERT INTO dbo.TaiKhoan (TenDangNhap, MatKhauHash, VaiTro, MaSV, MaGV)
VALUES
(N'q66_admin', 'DEMO_ONLY', N'ADMIN', NULL, NULL),
(N'q66_giaovu', 'DEMO_ONLY', N'GIAOVU', NULL, NULL),
(N'q66_gv01', 'DEMO_ONLY', N'GV', NULL, N'GV01'),
(N'q66_gv02', 'DEMO_ONLY', N'GV', NULL, N'GV02'),
(N'q66_sv01', 'DEMO_ONLY', N'SV', N'SV01', NULL),
(N'q66_sv02', 'DEMO_ONLY', N'SV', N'SV02', NULL),
(N'q66_sv03', 'DEMO_ONLY', N'SV', N'SV03', NULL);
INSERT INTO dbo.LopHocPhan (MaLHP, MaMon, MaGV, HocKy, NamHoc, SiSoToiDa)
VALUES
(N'HP01', N'CSDL', N'GV01', 1, 2026, 40),
(N'HP02', N'CSDL', N'GV02', 1, 2026, 1),
(N'HP03', N'CSDL', N'GV02', 1, 2026, 30),
(N'HP04', N'PTW', N'GV01', 2, 2025, 30);
INSERT INTO dbo.KetQuaHocTap (MaLHP, MaSV, DiemQT, DiemThi)
VALUES
(N'HP01', N'SV01', 8, 7.5),
(N'HP01', N'SV02', NULL, NULL),
(N'HP02', N'SV03', NULL, NULL),
(N'HP04', N'SV01', 9, 8),
(N'HP04', N'SV02', 6, 7);
COMMIT;
GO
